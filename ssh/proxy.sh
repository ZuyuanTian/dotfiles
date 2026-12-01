#!/bin/bash
# default host is 127.0.0.1
proxy_host=127.0.0.1

if uname -r | grep -qi microsoft; then
    case "$(wslinfo --networking-mode)" in
        mirrored)
            ;;
        nat)
            proxy_host=$(ip -4 route show default | awk '/default/ {print $3; exit}')
            ;;
        *)
            echo "cannot recognize the current WSL networking mode, should be mirrored/nat" >&2
            exit 1
            ;;
    esac
fi

if [ -z "$proxy_host" ]; then
    echo "cannot obtain proxy host" >&2
    exit 1
fi
# port 7897 should be referred to Clash settings 
exec nc -X connect -x "$proxy_host:7897" "$1" "$2"
