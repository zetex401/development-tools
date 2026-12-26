#!/usr/bin/env bash
# Запускать из WSL или Linux. Результаты идут в stdout.
set -euo pipefail
export LC_ALL=C.UTF-8
src=$(cd -- "$(dirname -- "$0")" && pwd)
work=$(mktemp -d /tmp/sem01.XXXXXXXX)
cleanup() {
    if [[ $work =~ ^/tmp/sem01\.[a-zA-Z0-9]{8}$ && -d $work && ! -L $work ]]; then
        rm -rf -- "$work"
    fi
}
trap cleanup EXIT
cd "$work"
section() { printf '\n[%02d] %s\n' "$1" "$2"; }

section 1 "Оболочка"
echo "$SHELL"
echo "Bash $BASH_VERSION, $(date +%F)"
grep '^PRETTY_NAME=' /etc/os-release

section 2 "Корневой каталог"
ls -l / >root-list.txt
head -n 5 root-list.txt

section 3 "Шаблоны"
mkdir patterns
(
    cd patterns
    touch {a,b,c}.txt file{1,2,10}.txt notes.md
    echo '*.txt'
    ls -1 -- *.txt
    echo 'file?.txt'
    ls -1 file?.txt
    echo '{a,b,c}.txt'
    ls -1 {a,b,c}.txt
)

section 4 "Кавычки"
printf '%s\n' $'Цена: 5$!\nВторая строка'

section 5 "Потоки"
rc=0
ls /nonexistent /tmp >out.txt 2>err.txt || rc=$?
echo "Код ls: $rc"
cat err.txt
[[ -s out.txt && -s err.txt && $rc == 2 ]]
ls /nonexistent /tmp >both.txt 2>&1 || [[ $? == 2 ]]
grep -q '/nonexistent' both.txt
grep -q '/tmp:' both.txt
echo 'Проверено: stdout и stderr записаны отдельно и вместе.'

section 6 "Условное создание каталога"
if [ -d /tmp/mydir ]; then
    echo 'Каталог уже существует.'
else
    [ -d /tmp/mydir ] || mkdir /tmp/mydir
    [ -d /tmp/mydir ] || mkdir /tmp/mydir
    echo 'Каталог создан. При повторе mkdir пропущен.'
    rmdir /tmp/mydir
fi

section 7 "Встроенная команда cd"
type cd
(cd patterns && printf 'В дочерней оболочке: %s\n' "${PWD##*/}")
[[ $PWD == "$work" ]]
echo 'В родительской оболочке каталог остался прежним.'

section 8 "Проверка файла"
touch "мой файл.txt"
bash "$src/check.sh" "мой файл.txt"
rc=0
bash "$src/check.sh" missing.txt || rc=$?
[[ $rc == 1 ]]

section 9 "Право запуска"
install -m 644 "$src/check.sh" check.sh
ls -l check.sh
rc=0
./check.sh "мой файл.txt" 2>&1 || rc=$?
echo "Код до chmod: $rc"
[[ $rc == 126 ]]
chmod +x check.sh
ls -l check.sh
./check.sh "мой файл.txt"
echo "Код после chmod: $?"

section 10 "Трассировка"
bash "$src/trace.sh" 2>&1

section 11 "Резервная копия"
echo 'Заметки семинара' >notes.txt
backup="notes_$(date +%Y-%m-%d).txt"
cp notes.txt "$backup"
cmp notes.txt "$backup"
echo "$backup совпадает с оригиналом"

section 12 "Запуск до первого сбоя"
rc=0
bash "$src/flaky.sh" bash "$src/demo-test.sh" "счётчик теста" || rc=$?
[[ $rc == 7 && $(cat "счётчик теста") == 3 ]]
logs=(test_runs_*)
[[ ${#logs[@]} == 1 ]]
grep -qx 'Тестовый сбой на третьем запуске' "${logs[0]}"
[[ $(wc -l < "${logs[0]}") == 1 ]]

section 13 "Расширения в домашнем каталоге"
find "$HOME" -type f -printf '%f\0' |
    awk -v RS='\0' -F. 'NF>1 && $NF!="" && length($0)>length($NF)+1 {print tolower($NF)}' |
    sort | uniq -c | sort -rn | sed -n '1,5p'

section 14 "Строки в скриптах"
mkdir scripts
cp "$src"/*.sh scripts/
cp check.sh "scripts/check copy.sh"
(
    cd scripts
    find . -type f -name '*.sh' -print0 | sort -z | xargs -0 -r wc -l
)

section 15 "Лекции 2026 года"
curl -fsSL --max-time 30 --retry 2 https://missing.csail.mit.edu/ |
    grep -Ec '<a href="/2026/[^/"]+/">'

section 16 "Имена при version > 6"
curl -fsSL --max-time 30 --retry 2 https://microsoftedge.github.io/Demos/json-dummy-data/64KB.json |
    jq -er '.[] | select(.version > 6) | .name' >names.txt
cat names.txt
echo "Всего: $(wc -l < names.txt)"

section 17 "Фильтр и перестановка"
printf 'a 50 x\nb 150 y\nc 200 z\n' |
    awk '$2 > 100 {tmp=$1; $1=$3; $3=tmp; print}'

section 18 "Частота команд Bash"
if [[ -s $HOME/.bash_history ]]; then
    awk '$1 ~ /^[a-zA-Z][a-zA-Z0-9_-]*$/ {print $1}' "$HOME/.bash_history" |
        sort | uniq -c | sort -rn | sed -n '1,10p'
else
    echo 'Нет сохранённой истории Bash.'
fi
