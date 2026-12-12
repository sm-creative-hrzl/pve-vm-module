#!/usr/bin/env bash
# Base post-install provisioning for an Ubuntu/Debian VM (vm_type = "linux").
# Run as root on the VM after the ISO install:
#   VM_USER=… VM_PASSWORD=… sudo -E ./provision-ubuntu-debian.sh
# Idempotent. Copy it into your repo and extend the "App installs" section.
#
# Does: English locale, Swiss German keyboard (CH_DE), user + password from the
# environment (supply them from org-level secrets), qemu-guest-agent, Docker.
set -euo pipefail

: "${VM_USER:?VM_USER not set}"
: "${VM_PASSWORD:?VM_PASSWORD not set}"

export DEBIAN_FRONTEND=noninteractive

# --- Language: English ------------------------------------------------------
apt-get update -qq
apt-get install -y -qq ca-certificates curl locales openssl
locale-gen en_US.UTF-8
update-locale LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8

# --- Keyboard: Swiss German (xkb "ch" = German; console keymap "sg") ---------
cat > /etc/default/keyboard <<'KB'
XKBMODEL="pc105"
XKBLAYOUT="ch"
XKBVARIANT=""
XKBOPTIONS=""
BACKSPACE="guess"
KB
# Ubuntu's console uses console-setup (/etc/default/keyboard), not vconsole.conf.
dpkg-reconfigure -f noninteractive keyboard-configuration
setupcon --force --save 2>/dev/null || true   # apply to the current console without a reboot
localectl set-x11-keymap ch pc105 2>/dev/null || true

# --- User -------------------------------------------------------------------
id "$VM_USER" &>/dev/null || useradd -m -s /bin/bash "$VM_USER"
printf '%s:%s\n' "$VM_USER" "$VM_PASSWORD" | chpasswd
usermod -aG sudo "$VM_USER"

# --- Guest agent (lets Proxmox report the VM's IP) ---------------------------
apt-get install -y -qq qemu-guest-agent
systemctl enable --now qemu-guest-agent || true

# --- Docker (official apt repo; "ubuntu" or "debian" taken from os-release) ---
if ! command -v docker &>/dev/null; then
  # shellcheck disable=SC1091
  . /etc/os-release
  install -m 0755 -d /etc/apt/keyrings
  curl -fsSL "https://download.docker.com/linux/${ID}/gpg" -o /etc/apt/keyrings/docker.asc
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/${ID} ${VERSION_CODENAME} stable" \
    > /etc/apt/sources.list.d/docker.list
  apt-get update -qq
  apt-get install -y -qq docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
fi
systemctl enable --now docker
usermod -aG docker "$VM_USER"

# --- App installs (extend here) ----------------------------------------------
# e.g. docker compose stacks, node_exporter, ...
