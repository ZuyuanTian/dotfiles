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
            echo "无法识别或不支持当前 WSL 网络模式" >&2
            exit 1
            ;;
    esac
fi

if [ -z "$proxy_host" ]; then
    echo "未获取到代理地址" >&2
    exit 1
fi

exec nc -X connect -x "$proxy_host:7897" "$1" "$2"
