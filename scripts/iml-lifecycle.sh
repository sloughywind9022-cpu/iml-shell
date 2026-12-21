#!/usr/bin/env bash

iml_lock_lifecycle() {
    local runtime="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"

    if [[ "$runtime" != /* || ! -d "$runtime" || ! -O "$runtime" ]]; then
        echo "ImL: invalid runtime directory" >&2
        return 1
    fi

    if ! command -v flock >/dev/null; then
        echo "ImL: flock unavailable; refusing concurrent operation" >&2
        return 1
    fi

    exec {IML_LOCK_FD}>"$runtime/iml-shell-lifecycle.lock" || return 1

    if ! flock -n "$IML_LOCK_FD"; then
        echo "ImL: lifecycle operation already running" >&2
        exec {IML_LOCK_FD}>&-
        return 1
    fi
}
