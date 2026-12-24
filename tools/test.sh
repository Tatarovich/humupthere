#!/usr/bin/env bash
# Запуск тестов Swift Testing.
#
# В Command Line Tools Testing.framework лежит вне стандартного пути поиска,
# поэтому добавляем его явно. При установленном Xcode флаги не обязательны.
set -euo pipefail
cd "$(dirname "$0")/.."

FLAGS=()
for dir in \
    "$(xcode-select -p 2>/dev/null || true)/Library/Developer/Frameworks" \
    "/Library/Developer/CommandLineTools/Library/Developer/Frameworks"; do
    if [[ -d "$dir/Testing.framework" ]]; then
        FLAGS=(-Xswiftc "-F$dir" -Xlinker -rpath -Xlinker "$dir")
        break
    fi
done

exec swift test ${FLAGS[@]+"${FLAGS[@]}"} "$@"
