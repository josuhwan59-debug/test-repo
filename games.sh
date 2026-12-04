#!/usr/bin/env bash
# Build two games from upstream source on Ubuntu.
# Usage: bash games.sh
set -Eeuo pipefail

command -v git >/dev/null || { echo "Git is required: sudo apt install git"; exit 1; }
command -v cmake >/dev/null || { echo "CMake is required: sudo apt install cmake"; exit 1; }
mkdir -p "$HOME/game_assignment"
WORK=$(mktemp -d "$HOME/game_assignment/games-XXXXXX")
LOG="$WORK/build.log"
: > "$LOG"
trap 'echo; echo "Stopped at line $LINENO. Send the error above. Build log: $LOG"' ERR

run() {
  printf '\n$ ' | tee -a "$LOG"
  printf '%q ' "$@" | tee -a "$LOG"
  printf '\n' | tee -a "$LOG"
  "$@" 2>&1 | tee -a "$LOG"
}
pause_capture() {
  echo
  echo "$1"
  read -r -p "캡처한 다음 Enter를 누르세요. " answer
}

echo "소스코드 다운로드 -> 직접 빌드 -> 게임 실행"
echo "작업 폴더: $WORK"
echo "빌드 로그: $LOG"
echo "sudo 비밀번호 입력 시 화면에 글자가 표시되지 않습니다."
run sudo apt-get update
run sudo apt-get install -y git build-essential cmake pkg-config libncurses-dev libogg-dev libvorbis-dev libopenal-dev libsdl2-dev libsdl2-image-dev libsdl2-ttf-dev libfreetype6-dev libraqm-dev libcurl4-openssl-dev libglew-dev libharfbuzz-dev libfribidi-dev libglm-dev zlib1g-dev libfmt-dev libphysfs-dev

echo
echo "=== 1/2 SuperTux: 소스 다운로드 및 빌드 ==="
run git clone --branch v0.7.0.1 --recurse-submodules https://github.com/SuperTux/supertux.git "$WORK/supertux"
run git -C "$WORK/supertux" rev-parse HEAD
run cmake -S "$WORK/supertux" -B "$WORK/supertux/build" -DCMAKE_BUILD_TYPE=Release
run cmake --build "$WORK/supertux/build" -j2
test -x "$WORK/supertux/build/supertux2"
pause_capture "SuperTux 빌드 성공! 지금 터미널 화면을 캡처하세요."

echo
echo "=== 2/2 vitetris: 소스 다운로드 및 빌드 ==="
run git clone https://github.com/vicgeralds/vitetris.git "$WORK/vitetris"
run git -C "$WORK/vitetris" rev-parse HEAD
cd "$WORK/vitetris"
run bash ./configure --without-xlib
run make
test -x "$WORK/vitetris/tetris"
pause_capture "vitetris 빌드 성공! 지금 터미널 화면을 캡처하세요."

echo
echo "SuperTux를 실행합니다. 게임 플레이 화면을 캡처한 다음 게임을 종료하세요."
read -r -p "실행하려면 Enter를 누르세요. " answer
cd "$WORK/supertux/build"
# Keep games connected directly to the terminal, rather than piping through tee.
if ./supertux2; then
  echo "SuperTux 종료."
else
  echo "SuperTux 실행에 문제가 있었습니다. 위 메시지를 캡처하세요."
fi

echo
echo "테트리스를 실행합니다. 1인용 게임 화면을 캡처하세요."
echo "방향키: 이동/회전, Space: 즉시 떨어뜨리기, Q: 종료"
read -r -p "실행하려면 Enter를 누르세요. " answer
cd "$WORK/vitetris"
if ./tetris; then
  echo "vitetris 종료."
else
  echo "vitetris 실행에 문제가 있었습니다. 위 메시지를 캡처하세요."
fi

echo
echo "빌드 결과 폴더: $WORK"
echo "빌드 로그: $LOG"
echo "SuperTux 다시 실행: cd $WORK/supertux/build && ./supertux2"
echo "테트리스 다시 실행: cd $WORK/vitetris && ./tetris"
