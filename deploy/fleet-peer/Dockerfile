# F-PL-25 — Arch base so host-built `lyn` (new glibc) runs inside the peer.
FROM archlinux:latest
RUN pacman -Sy --noconfirm --needed python && pacman -Scc --noconfirm
WORKDIR /peer
COPY peer.py /peer/peer.py
ENTRYPOINT ["python", "/peer/peer.py"]
