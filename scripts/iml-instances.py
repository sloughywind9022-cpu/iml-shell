#!/usr/bin/env python3

import os
import select
import signal
import sys
import time
from pathlib import Path


def owned(proc, target):
    try:
        if proc.stat().st_uid != os.getuid():
            return False

        if Path(os.readlink(proc / "exe")).name not in ("qs", "quickshell"):
            return False

        args = (proc / "cmdline").read_bytes().rstrip(b"\0").split(b"\0")[1:]

        if len(args) == 2 and args[0] in (b"-p", b"--path"):
            arg = args[1]
        elif len(args) == 1 and args[0].startswith(b"--path="):
            arg = args[0].split(b"=", 1)[1]
        else:
            return False

        path = Path(os.fsdecode(arg))

        if not path.is_absolute():
            path = Path(os.readlink(proc / "cwd")) / path

        if path.is_dir():
            path /= "shell.qml"

        if path.resolve() != target:
            return False

        env = (proc / "environ").read_bytes().split(b"\0")

        for key in ("HYPRLAND_INSTANCE_SIGNATURE", "WAYLAND_DISPLAY"):
            value = os.environ.get(key)
            if value:
                return os.fsencode(key + "=" + value) in env

        return False

    except (OSError, ValueError, RuntimeError):
        return False



def owned_wallpaper(proc, target):
    try:
        if proc.stat().st_uid != os.getuid():
            return False

        if Path(os.readlink(proc / "exe")).name != "iml-hyprpaper":
            return False

        args = (proc / "cmdline").read_bytes().rstrip(b"\0").split(b"\0")[1:]

        if len(args) != 2 or args[0] != b"--config":
            return False

        path = Path(os.fsdecode(args[1]))

        if not path.is_absolute():
            path = Path(os.readlink(proc / "cwd")) / path

        if path.resolve() != target:
            return False

        env = (proc / "environ").read_bytes().split(b"\0")

        for key in ("HYPRLAND_INSTANCE_SIGNATURE", "WAYLAND_DISPLAY"):
            value = os.environ.get(key)
            if value:
                return os.fsencode(key + "=" + value) in env

        return False

    except (OSError, ValueError, RuntimeError):
        return False

def matches(target, predicate=owned):
    for proc in Path("/proc").iterdir():
        if proc.name.isdecimal() and predicate(proc, target):
            yield proc


def stop(target, predicate=owned):
    if not hasattr(os, "pidfd_open") or not hasattr(signal, "pidfd_send_signal"):
        raise RuntimeError("pidfd unavailable; refusing unsafe stop")

    handles = []

    try:
        for proc in matches(target, predicate):
            try:
                fd = os.pidfd_open(int(proc.name))
            except ProcessLookupError:
                continue

            if not predicate(proc, target):
                os.close(fd)
                continue

            handles.append(fd)

            try:
                signal.pidfd_send_signal(fd, signal.SIGTERM)
            except ProcessLookupError:
                pass

        poll = select.poll()

        for fd in handles:
            poll.register(fd, select.POLLIN)

        deadline = time.monotonic() + 5
        pending = set(handles)

        while pending:
            remaining = max(0, int((deadline - time.monotonic()) * 1000))
            ready = poll.poll(remaining)

            if not ready:
                raise RuntimeError("ImL did not stop within 5s; refusing duplicate launch")

            for fd, _ in ready:
                poll.unregister(fd)
                pending.discard(fd)

    finally:
        for fd in handles:
            os.close(fd)


if __name__ == "__main__":
    try:
        action, directory = sys.argv[1:]
        target = (Path(directory) / "shell.qml").resolve(strict=True)

        if not (os.environ.get("HYPRLAND_INSTANCE_SIGNATURE") or os.environ.get("WAYLAND_DISPLAY")):
            raise RuntimeError("No Hyprland/Wayland session identified")

        if action in ("list-wallpaper", "stop-wallpaper"):
            config = Path(os.environ.get("XDG_CONFIG_HOME") or str(Path.home() / ".config"))
            target = (config / "iml-shell/wallpaper/hyprpaper.conf").resolve()

            if action == "list-wallpaper":
                for proc in matches(target, owned_wallpaper):
                    print(proc.name)
            else:
                stop(target, owned_wallpaper)
                if list(matches(target, owned_wallpaper)):
                    raise RuntimeError("An ImL wallpaper instance is still running")

        elif action == "list":
            for proc in matches(target):
                print(proc.name)

        elif action == "stop":
            stop(target)

            if list(matches(target)):
                raise RuntimeError("An ImL instance is still running")

        else:
            raise ValueError("Unknown action")

    except (OSError, RuntimeError, ValueError) as error:
        print("ImL:", error, file=sys.stderr)
        sys.exit(1)
