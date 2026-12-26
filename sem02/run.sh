#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C.UTF-8
src=$(cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=marco.sh
source "$src/marco.sh"
work=$(mktemp -d /tmp/sem02.XXXXXXXX)
cd "$work"
mux() { tmux -S "$work/tmux.sock" "$@"; }
cleanup() {
    mux kill-server 2>/dev/null || true
    if [[ $work =~ ^/tmp/sem02\.[a-zA-Z0-9]{8}$ && ! -L $work ]]; then
        rm -rf -- "$work"
    fi
}
trap cleanup EXIT

echo '1. Аргументы и окружение'
mkdir 'test dir'
cd 'test dir'
touch -- -myfile
rm -myfile 2>&1 || echo "Код rm: $?"
test -f ./-myfile
rm -- -myfile
touch .hidden
truncate -s 1200K data
ls -laht --color=always >../list
sed -E 's/\x1b\[[0-9;]*m//g' ../list
rc=0
diff <(printenv | sort) <(export | sort) >/dev/null || rc=$?
echo "diff: $rc"
[[ $rc == 1 ]]
echo '2. Функции'
marco
cd /
polo
echo "После polo: ${PWD##*/}"
[[ $PWD == "$work/test dir" ]]
cd "$work"
echo '3. Код возврата'
bash "$src/retry.sh"
echo '4. Управление процессами'
mux -f /dev/null new-session -d -s job -x 100 -y 28 'env PS1="$ " bash --norc -i'
send() { mux send-keys -t job "$1" Enter; sleep 0.3; }
send 'sleep 10000'
mux send-keys -t job C-z
sleep 0.3
send bg
send 'jobs -l'
send 'pgrep -P "$$" -lfx "sleep 10000"'
send 'pkill -P "$$" -fx "sleep 10000"'
send 'jobs'
mux capture-pane -pt job | sed '/^$/d'
mux kill-server
echo '5. Файлы по времени'
mkdir -p tree/sub
touch -t 202601011200 tree/old
touch -t 202601021200 tree/sub/middle
touch -t 202601031200 'tree/sub/new file'
bash "$src/recent.sh" tree
echo '6. tmux'
mux -f "$src/dotfiles/.tmux.conf" new-session -d -s lab
mux split-window -h -t lab
mux new-window -t lab
mux list-windows -t lab
mux show-options -gv mouse
mux kill-server
echo '7. Алиасы и dotfiles'
if [[ -s $HOME/.bash_history ]]; then
    history -r "$HOME/.bash_history"
    history | awk '{$1="";print substr($0,2)}' | sort | uniq -c | sort -n | tail -n 10 |
        awk '{if ($2 ~ /^(cd|ls|git|cat|nano|echo|python3|chmod|sudo|shellcheck|clear|pwd|exit|mkdir|bash|history)$/) print $1,$2, (NF>2?"[…]":""); else print $1,"[…]"}'
fi
mkdir profile
export HOME="$work/profile"
bash "$src/dotfiles/install.sh"
bash "$src/dotfiles/install.sh"
# shellcheck source=dotfiles/.bash_aliases
source "$HOME/.bash_aliases"
alias dc
bash --norc -O expand_aliases -c 'source "$HOME/.bash_aliases"
dc "$HOME"
test "$PWD" = "$HOME" && echo "dc: OK"'
