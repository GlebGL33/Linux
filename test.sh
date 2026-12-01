#!/usr/bin/env bash
set -euo pipefail

script=$(cd "$(dirname "$0")" && pwd)/delolder
sandbox=$(mktemp -d)
cd "$sandbox"
delolder() { bash "$script" "$@"; }

mkdir -p tmp/nested obj backup 'old files' ./-d
touch -d '241 hours ago' 'tmp/nested/old file' obj/old backup/old 'old files/old' ./-d/old
touch -d '239 hours ago' tmp/keep
find_version=$(find --version)
printf '%s\n%s\n%s\n' "$(uname -s)" "$BASH_VERSION" "${find_version%%$'\n'*}"

printf '\n$ delolder 10 -d tmp obj backup -d\n'
first=$(delolder 10 -d tmp obj backup -d)
printf '%s\n' "$first"
expected=$'./tmp/nested/old file\n./obj/old\n./backup/old'
[[ $first == "$expected" && -f 'tmp/nested/old file' && -f obj/old && -f backup/old ]]
printf '\n$ delolder 10 tmp obj backup -d\n'
second=$(delolder 10 tmp obj backup -d)
printf '%s\n' "$second"
[[ $second == "$first" && -f 'tmp/nested/old file' && -f obj/old && -f backup/old ]]
echo 'ОК: обе пробные проверки оставили файлы на месте.'

printf '\n$ delolder 10 dir1 dir2 -dir3\n'
status=0
delolder 10 dir1 dir2 -dir3 || status=$?
[[ $status == 2 ]]
printf 'Код завершения: %s\n' "$status"

printf '\n$ delolder 10 tmp obj -- backup -d\n'
deleted=$(delolder 10 tmp obj -- backup -d)
[[ -z $deleted && ! -e 'tmp/nested/old file' && ! -e obj/old && ! -e backup/old && ! -e ./-d/old ]]
[[ -f tmp/keep && -d tmp/nested && -d ./-d ]]
echo 'ОК: все четыре старых файла удалены, включая файл в ./-d.'
echo 'ОК: каталоги и более новый файл остались на месте.'

printf "\n$ delolder -v 10 'old files'\n"
verbose=$(delolder -v 10 'old files')
printf '%s\n' "$verbose"
[[ $verbose == './old files/old' && ! -e 'old files/old' ]]
echo 'ОК: режим -v вывел путь удалённого файла.'
