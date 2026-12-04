#!/usr/bin/env bash
# Linux + Git practice. Creates a fresh directory; does not push to GitHub.
set -Eeuo pipefail
command -v git >/dev/null || { echo 'Git is required. Install Git first.'; exit 1; }
LAB_DIR=$(mktemp -d "$HOME/linux_git_lab.XXXXXX")
LOG_FILE="$LAB_DIR/execution.log"
exec > >(tee -a "$LOG_FILE") 2>&1
trap 'echo "Stopped at line $LINENO. Files and log: $LAB_DIR"' ERR
export GIT_PAGER=cat
export GIT_TERMINAL_PROMPT=0

run() {
    printf '\n$'; printf ' %q' "$@"; printf '\n'
    "$@"
}
write_line() {
    printf "\n\$ printf '%%s\\\\n' %q > %q\n" "$2" "$1"
    printf '%s\n' "$2" > "$1"
}
pause_capture() {
    printf '\n========== CAPTURE %s / 4 ==========\n' "$1"
    printf '%s\n' "$2"
    if [[ "${1:-}" != '' && "${LAB_TEST_MODE:-0}" != 1 ]]; then
        read -r -p 'Take a screenshot, then press Enter to continue. ' </dev/tty
    fi
}

echo "Practice folder: $LAB_DIR"
echo 'Commands below are executed by this script; output is saved in execution.log.'
cd "$LAB_DIR"
run git init -b main project
cd project
run git config user.name 'Linux Lab Student'
run git config user.email 'student@example.com'
run git config commit.gpgsign false
run git config tag.gpgsign false
write_line README.md '# Linux Study Project'
if [[ -f "$HOME/my_linux_lab/notes/study.txt" ]]; then
    run cp "$HOME/my_linux_lab/notes/study.txt" study.txt
else
    write_line study.txt 'Linux study note'
fi
write_line plan.txt 'Study mode: basic'
run git add README.md study.txt plan.txt
run git commit -m 'Create Linux study project'
run git status
pause_capture 1 'Initial commit saved. Working tree should be clean.'

run git switch -c review
write_line plan.txt 'Study mode: practice'
run git add plan.txt
run git commit -m 'Plan practice review'
run git switch main
write_line plan.txt 'Study mode: exam'
run git add plan.txt
run git commit -m 'Plan exam review'
run git --no-pager log --oneline --graph --all
pause_capture 2 'Two branches changed the same line differently.'

printf '\n$ git merge review\n'
if git merge review; then
    echo 'Expected a conflict, but merge succeeded. Please send this screen.'
    exit 1
fi
[[ "$(git diff --name-only --diff-filter=U)" == 'plan.txt' ]] || {
    echo 'Unexpected merge failure. Please send this screen.'; exit 1;
}
run cat plan.txt
run git status --short
pause_capture 3 'CONFLICT and UU plan.txt are EXPECTED. Next step resolves this conflict.'

write_line plan.txt 'Study mode: practice and exam'
run git add plan.txt
run git commit -m 'Resolve study plan conflict'
run git tag -a v1.0 -m 'Study project first release'
run git --no-pager log --oneline --graph --all --decorate
run cat plan.txt
run git status
[[ -z "$(git status --porcelain)" ]]
[[ "$(git rev-list --count HEAD)" == 4 ]]
pause_capture 4 'Conflict resolved. Four commits, v1.0 tag, and clean working tree.'
echo "Done. Project: $LAB_DIR/project"
echo "Command/output log: $LOG_FILE"
echo 'This is a script execution log, separate from your shell history.'
