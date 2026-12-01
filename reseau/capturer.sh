#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 3 || ! $3 =~ ^(protocole|hote|sous-reseau)$ ]]; then
    echo "Usage : $0 interface repertoire-sortie protocole|hote|sous-reseau" >&2
    exit 2
fi

case $3 in
    protocole) filtre='tcp' ;;
    hote) filtre='ip and host 192.168.60.11' ;;
    sous-reseau) filtre='ip and net 192.168.60.0/24' ;;
esac

mkdir -p -- "$2"
capture="$2/$3.pcap"
if [[ -e $capture ]]; then
    echo "Capture existante : $capture" >&2
    exit 1
fi

exec tcpdump -p -n -i "$1" -s 0 -w "$capture" "$filtre"
