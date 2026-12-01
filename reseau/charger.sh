#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 3 || ! $1 =~ ^(--render|--test|--apply)$ ]]; then
    echo "Usage : $0 --render|--test|--apply interface-interne interface-externe" >&2
    exit 2
fi

mode=$1
interne=$2
externe=$3
if [[ ! $interne =~ ^[a-zA-Z0-9_.-]{1,15}$ ||
      ! $externe =~ ^[a-zA-Z0-9_.-]{1,15}$ || $interne == "$externe" ]]; then
    echo "Indiquer deux noms d'interface distincts et valides." >&2
    exit 2
fi

rules="$(dirname -- "${BASH_SOURCE[0]}")/forward.rules.in"
render() {
    sed -e "s/@INTERNE@/$interne/g" -e "s/@EXTERNE@/$externe/g" "$rules"
}

if [[ $mode == --render ]]; then
    render
    exit
fi

ip -4 -o addr show dev "$interne" | awk '$4 == "192.168.60.11/24" { ok=1 } END { exit !ok }' ||
    { echo "Passerelle interne absente sur $interne." >&2; exit 1; }
ip -4 -o addr show dev "$externe" | awk '$4 == "10.9.0.11/24" { ok=1 } END { exit !ok }' ||
    { echo "Passerelle externe absente sur $externe." >&2; exit 1; }

if [[ $mode == --test ]]; then
    render | iptables-restore --wait --noflush --test
else
    render | iptables-restore --wait --noflush
fi
