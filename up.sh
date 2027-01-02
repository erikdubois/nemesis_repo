#!/bin/bash
set -euo pipefail
#####################################################################
# Author    : Erik Dubois
# Website   : https://kiroproject.be
#####################################################################
#
#   DO NOT JUST RUN THIS. EXAMINE AND JUDGE. RUN AT YOUR OWN RISK.
#
#   Purpose:
#   - Publish nemesis_repo: ensures the git remote is SSH (runs setup.sh if
#     not), cleans __pycache__, runs chaotic.sh / cachyos.sh /
#     repo.sh, then commits and pushes. Once per Saturday it replaces the whole git history with
#     ONE commit of the current tree, force-pushes it and garbage-collects
#     .git, so old package files never pile up for more than a week.
#
#   Why: a package repo needs no history of its packages; every publish
#   used to add the binaries again (3.4G .git). This machine
#   is the only writer, so the local tree is always the truth: no pull.
#
#####################################################################

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

#####################################################################
# Colors
#####################################################################
if command -v tput >/dev/null 2>&1 && [[ -t 1 ]]; then
    RED="$(tput setaf 1)"
    GREEN="$(tput setaf 2)"
    YELLOW="$(tput setaf 3)"
    BLUE="$(tput setaf 4)"
    CYAN="$(tput setaf 6)"
    RESET="$(tput sgr0)"
else
    RED="" GREEN="" YELLOW="" BLUE="" CYAN="" RESET=""
fi

#####################################################################
# Logging
#####################################################################
log_section() {
    echo
    echo "${GREEN}############################################################################${RESET}"
    echo "$1"
    echo "${GREEN}############################################################################${RESET}"
    echo
}

log_info() {
    echo
    echo "${BLUE}############################################################################${RESET}"
    echo "$1"
    echo "${BLUE}############################################################################${RESET}"
    echo
}

log_warn() {
    echo
    echo "${YELLOW}############################################################################${RESET}"
    echo "$1"
    echo "${YELLOW}############################################################################${RESET}"
    echo
}

log_error() {
    echo
    echo "${RED}############################################################################${RESET}"
    echo "$1"
    echo "${RED}############################################################################${RESET}"
    echo
}

log_success() {
    echo
    echo "${GREEN}############################################################################${RESET}"
    echo "$1"
    echo "${GREEN}############################################################################${RESET}"
    echo
}

#####################################################################
# Error handling
#####################################################################
on_error() {
    local lineno="$1"
    local cmd="$2"
    echo
    echo "${RED}ERROR on line ${lineno}: ${cmd}${RESET}"
    echo
    sleep 10
}

trap 'on_error "$LINENO" "$BASH_COMMAND"' ERR

#####################################################################
# Functions
#####################################################################
clean_pycache() {
    local found
    found=$(find "${SCRIPT_DIR}" -type d -name "__pycache__" 2>/dev/null)

    if [[ -n "${found}" ]]; then
        log_section "Cleaning __pycache__"
        find "${SCRIPT_DIR}" -type d -name "__pycache__" -exec rm -rf {} + 2>/dev/null || true
        log_success "__pycache__ removed"
    fi
}

ensure_git_remote_configured() {
    local remote_url
    if ! git -C "${SCRIPT_DIR}" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        log_error "${SCRIPT_DIR} is not a git repository — up.sh must be run from inside a project repo"
        exit 1
    fi
    remote_url="$(git -C "${SCRIPT_DIR}" remote get-url origin 2>/dev/null || true)"
    if [[ "${remote_url}" != git@* ]]; then
        log_warn "Git remote is not SSH (${remote_url:-unset}) — running setup.sh to fix"
        bash "${SCRIPT_DIR}/setup.sh"
    fi
}

git_commit_and_push() {
    local branch

    log_section "Git add / commit / push"
    git -C "${SCRIPT_DIR}" add --all .
    # GUARD: keybindings.html/pdf are generated on demand by the kiro-keybindings app —
    # they must NEVER be committed. Abort loudly if any are tracked/staged.
    local kb_artifacts
    kb_artifacts="$(git -C "${SCRIPT_DIR}" ls-files -- '*keybindings.html' '*keybindings.pdf')"
    if [[ -n "${kb_artifacts}" ]]; then
        log_error "BLOCKED: keybindings.html/pdf must never be committed — kiro-keybindings generates them on demand:"
        echo "${kb_artifacts}"
        echo "Fix: git -C \"${SCRIPT_DIR}\" rm --cached <file> ; add to .gitignore ; re-run up.sh"
        exit 1
    fi

    branch="$(git -C "${SCRIPT_DIR}" rev-parse --abbrev-ref HEAD)"
    if [[ -n "$(git -C "${SCRIPT_DIR}" status --porcelain)" ]]; then
        git -C "${SCRIPT_DIR}" commit -q -m "${COMMIT_MSG:-update}"
    fi

    # Weekly squash. A commit with a parent pushes only the changed packages; an orphan
    # commit has no parent, so git uploads the whole tree again (737M in nemesis_repo, ~2 min).
    # Once per Saturday: a root commit dated today means this Saturday's squash is already done.
    if [[ "$(date +%u)" -eq 6 ]] \
        && [[ "$(git -C "${SCRIPT_DIR}" log -1 --max-parents=0 --format=%cs HEAD)" != "$(date +%F)" ]]; then
        log_section "Saturday: squash to one commit, force-push, gc"
        # An orphan branch holds the current tree as the only commit; it then takes the branch's name.
        git -C "${SCRIPT_DIR}" checkout -q --orphan __snapshot
        git -C "${SCRIPT_DIR}" commit -q -m "${COMMIT_MSG:-update}"
        git -C "${SCRIPT_DIR}" branch -M "${branch}"
        git -C "${SCRIPT_DIR}" push --force -u origin "${branch}"
        git -C "${SCRIPT_DIR}" reflog expire --expire=now --all
        git -C "${SCRIPT_DIR}" gc --prune=now --quiet
    elif [[ "$(git -C "${SCRIPT_DIR}" rev-parse HEAD)" != "$(git -C "${SCRIPT_DIR}" rev-parse "origin/${branch}" 2>/dev/null)" ]]; then
        git -C "${SCRIPT_DIR}" push -u origin "${branch}"
    else
        log_info "Nothing to publish — already on GitHub"
        return 0
    fi

    log_info ".git size now: $(du -sh "${SCRIPT_DIR}/.git" | cut -f1)"
}

#####################################################################
# Main
#####################################################################
# Builds run side by side and put packages in x86_64/ under a shared lock (kiro-chroot-build.sh). Publishing takes it
# alone: no half copied package gets signed, and two sessions publish one after the other.
lock_repo() {
    local state="${HOME}/.cache/kiro-build"
    mkdir -p "${state}"
    exec {REPO_LOCK}>"${state}/repo-$(basename "${SCRIPT_DIR}").lock"
    flock -n "${REPO_LOCK}" || { log_info "Waiting: packages are being copied in, or another publish is running"; flock "${REPO_LOCK}"; }
}

main() {
    ensure_git_remote_configured
    lock_repo
    clean_pycache

    if [[ -f "${SCRIPT_DIR}/chaotic.sh" ]]; then
        log_section "Running chaotic.sh"
        bash "${SCRIPT_DIR}/chaotic.sh"
    fi

    if [[ -f "${SCRIPT_DIR}/cachyos.sh" ]]; then
        log_section "Running cachyos.sh"
        bash "${SCRIPT_DIR}/cachyos.sh"
    fi

    if [[ -f "${SCRIPT_DIR}/repo.sh" ]]; then
        log_section "Running repo.sh"
        bash "${SCRIPT_DIR}/repo.sh"
    fi

    # Optional per-repo hook: if a block ships build/sync-videos.py (currently
    # only kiro-assistant), regenerate its generated content before committing.
    # Inert in every other repo. Non-fatal so a missing creds/deps never blocks
    # the push.
    if [[ -f "${SCRIPT_DIR}/build/sync-videos.py" ]]; then
        log_section "Running build/sync-videos.py"
        python "${SCRIPT_DIR}/build/sync-videos.py" || log_warn "Video sync skipped (missing creds or deps) — keeping current files"
    fi

    git_commit_and_push
    touch "${HOME}/.cache/kiro-build/published"
    flock -u "${REPO_LOCK}"

    log_success "$(basename "$0") done"
}

main "$@"
