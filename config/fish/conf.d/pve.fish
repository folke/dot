function pve
    set -l tty
    if isatty stdin; and isatty stdout
        set tty -t
    end
    ssh $tty root@10.0.10.10 $argv
end

function lxc --description 'Run a command or login shell in a Proxmox container'
    if not set -q argv[1]
        echo 'Usage: lxc <vmid|name> [command [args...]]' >&2
        return 2
    end

    set -l script '
        colorterm=$1
        id=$2
        shift 2
        case "$id" in
            ""|*[!a-zA-Z0-9_.-]*) printf "Invalid LXC ID or name: %s\n" "$id" >&2; exit 2 ;;
        esac
        case "$id" in
            *[!0-9]*)
                name=$id
                id=$(awk -v name="$name" '\''
                    FNR == 1   { current = 1 }
                    /^[[]/     { current = 0 }
                    current && $1 == "hostname:" && $2 == name {
                        path = FILENAME
                        sub(/^.*\//, "", path)
                        sub(/\.conf$/, "", path)
                        print path
                    }
                '\'' /etc/pve/lxc/*.conf) || exit
                if [ -z "$id" ]; then
                    printf "LXC not found: %s\n" "$name" >&2; exit 1
                elif ! [[ $id =~ ^[0-9]+$ ]]; then
                    printf "Multiple LXCs named %s; use a VMID\n" "$name" >&2; exit 1
                fi
                ;;
        esac
        if [ "$#" -eq 0 ]; then
            set -- /bin/sh -c '\''
                if command -v fish >/dev/null 2>&1; then exec fish -l; fi
                exec /bin/bash -l
            '\''
        fi
        terminal_env=(--set-var TERM=xterm-256color)
        if [ -n "$colorterm" ]; then terminal_env+=(--set-var "COLORTERM=$colorterm"); fi
        exec lxc-attach -n "$id" --clear-env "${terminal_env[@]}" -- "$@"
    '

    # SSH sends a command string, which PVE parses with Bash.
    set -l remote_args
    for arg in /bin/bash -c "$script" lxc "$COLORTERM" $argv
        set -l escaped (string replace -a "'" "'\"'\"'" -- "$arg" | string collect -N)
        set -a remote_args (string replace -r '\n\z' "'" -- "'$escaped" | string collect)
    end
    pve (string join ' ' -- $remote_args | string collect)
end
