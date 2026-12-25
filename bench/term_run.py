#!/usr/bin/env python3
"""Drive a pty so Lyn and Ratatui can report size, raw mode, and poll delivery."""
import fcntl
import os
import pty
import select
import struct
import sys
import termios
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LYN = os.environ.get("LYN", os.path.join(ROOT, "target", "debug", "lyn"))
RAT = os.path.join(ROOT, "bench", "ratatui", "target", "release", "ratatui_bench")


def set_size(fd, rows, cols):
    fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", rows, cols, 0, 0))


def read_some(fd, buf, timeout):
    ready, _, _ = select.select([fd], [], [], timeout)
    if not ready:
        return buf
    try:
        chunk = os.read(fd, 4096)
    except OSError:
        return buf
    if not chunk:
        return buf
    return buf + chunk


def wait_text(fd, buf, needle, timeout=5.0):
    end = time.time() + timeout
    while needle not in buf.decode("utf-8", "replace").replace("\r", ""):
        if time.time() > end:
            raise SystemExit(f"timeout waiting for {needle!r} in {buf!r}")
        buf = read_some(fd, buf, 0.1)
    return buf


def command(side):
    if side == "lyn":
        return [LYN, os.path.join(ROOT, "examples", "tui_term.lyn")]
    if side == "ratatui":
        return [RAT, "term"]
    raise SystemExit("side must be lyn or ratatui")


def run(side):
    env = os.environ.copy()
    env["LYN_ROOT"] = ROOT
    pid, fd = pty.fork()
    if pid == 0:
        set_size(0, 12, 40)
        os.execvpe(command(side)[0], command(side), env)
    set_size(fd, 12, 40)
    buf = b""
    buf = wait_text(fd, buf, "ready")
    os.write(fd, b"\x1b[A")
    buf = wait_text(fd, buf, "key ")
    os.write(fd, b"\x1b[<0;3;2M")
    buf = wait_text(fd, buf, "mouse ")
    os.write(fd, b"\x1b[200~abcd\x1b[201~")
    buf = wait_text(fd, buf, "paste ")
    set_size(fd, 14, 50)
    buf = wait_text(fd, buf, "resize ")
    end = time.time() + 2.0
    while time.time() < end:
        buf = read_some(fd, buf, 0.1)
        waited, status = os.waitpid(pid, os.WNOHANG)
        if waited == pid:
            break
    else:
        os.kill(pid, 9)
        os.waitpid(pid, 0)
        raise SystemExit("terminal example did not exit")
    text = buf.decode("utf-8", "replace").replace("\r\n", "\n").replace("\r", "\n")
    cleaned = []
    i = 0
    while i < len(text):
        if text[i] == "\x1b":
            i += 1
            if i < len(text) and text[i] == "[":
                i += 1
                while i < len(text) and not text[i].isalpha():
                    i += 1
                i += 1
            continue
        cleaned.append(text[i])
        i += 1
    lines = [line for line in "".join(cleaned).split("\n") if line and line != "ready"]
    sys.stdout.write("\n".join(lines) + "\n")


if __name__ == "__main__":
    run(sys.argv[1] if len(sys.argv) > 1 else "lyn")
