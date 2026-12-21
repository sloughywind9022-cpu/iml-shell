#!/usr/bin/env bash

iml_resolve_shell_dir() {
    local script_dir="$1" checkout config_dir legacy candidate

    checkout="$(dirname -- "$script_dir")"
    config_dir="${XDG_CONFIG_HOME:-${HOME:-}/.config}"
    legacy="${HOME:-}/iml-shell"

    if [[ -n "${IML_SHELL_DIR:-}" ]]; then
        if [[ -f "$IML_SHELL_DIR/shell.qml" ]]; then
            (cd -- "$IML_SHELL_DIR" && pwd -P)
            return $?
        fi
        printf "ImL: invalid IML_SHELL_DIR: %s\n" "$IML_SHELL_DIR" >&2
        return 1
    fi

    if [[ "$checkout" == /usr/share/iml-shell ]]; then
        checkout=""
    fi

    for candidate in "$checkout" "$config_dir/iml-shell" "$legacy" /usr/share/iml-shell; do
        if [[ -n "$candidate" && -f "$candidate/shell.qml" ]]; then
            (cd -- "$candidate" && pwd -P)
            return $?
        fi
    done

    printf "ImL: shell.qml not found; set IML_SHELL_DIR explicitly.\n" >&2
    return 1
}
