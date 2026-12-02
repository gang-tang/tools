#!/usr/bin/env bash
set -euo pipefail

valid_port() {
    [[ $1 =~ ^[1-9][0-9]{0,4}$ ]] && (( $1 <= 65535 ))
}

if (( $# < 2 || $# > 3 )) || [[ ! $1 =~ ^[a-zA-Z0-9_.@:][a-zA-Z0-9_.@:-]*$ ]] \
    || ! valid_port "$2" || ! valid_port "${3:-22}"; then
    printf 'Usage: %s SSH_DESTINATION REMOTE_PORT [LOCAL_PORT]\n' "$0" >&2
    exit 2
fi

source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
config_root=${XDG_CONFIG_HOME:-$HOME/.config}
config_dir=$config_root/reverse-proxy
unit_dir=$config_root/systemd/user

install -d -m 700 "$config_dir"
mkdir -p -- "$unit_dir"
config=$(mktemp "$config_dir/config.XXXXXX")
trap 'rm -f -- "$config"' EXIT
printf 'SSH_DESTINATION=%s\nREVERSE_FORWARD=127.0.0.1:%s:127.0.0.1:%s\n' \
    "$1" "$2" "${3:-22}" > "$config"
mv -f -- "$config" "$config_dir/config"
install -m 644 "$source_dir/reverse-proxy.service" "$unit_dir/reverse-proxy.service"

systemctl --user daemon-reload
systemctl --user enable reverse-proxy.service
systemctl --user restart reverse-proxy.service
