#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# Non-destructive verification; never invoke the modifying path.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
script=./ubuntu-server-security.sh
count=0
pass() { count=$((count+1)); printf 'PASS: %s\n' "$*"; }
check_text() {
    local expected=$1
    shift
    local output
    output=$(bash "$script" "$@")
    [[ "$output" == *"$expected"* ]] || { echo "FAIL: $*"; exit 1; }
    pass "$*"
}
reject() {
    if bash "$script" "$@" >/dev/null 2>&1; then
        echo "FAIL: unexpected success: $*"; exit 1
    fi
    pass "reject $*"
}
bash -n "$script"
pass "Bash syntax"
check_text "Ubuntu Server Security" --help
check_text "1.0.0" --version
check_text "Usage:" --lang en --help
check_text "Kullanım:" --help --lang tr
check_text "Verwendung:" --lang de --help
check_text "Utilisation:" --lang fr --help
check_text "Uso:" --lang es --help
check_text "22/TCP" --allow 51820/udp --allow 8080/tcp --help
check_text "22/TCP" --allow 1/tcp --allow 65535/udp --help
reject --allow
reject --allow 0/tcp
reject --allow 65536/tcp
reject --allow 80/sctp
reject --allow invalid
reject --lang
reject --lang xx
reject --not-an-option
printf '%s tests passed.\n' "$count"
