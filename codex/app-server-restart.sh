#!/usr/bin/env bash

if [[ -f "$HOME/.codex-proxy.rc" ]]; then
    source "$HOME/.codex-proxy.rc"
fi

exec codex app-server daemon restart
