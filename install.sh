#!/usr/bin/env bash

set -o errexit
set -o pipefail
set -o nounset

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

info() { echo -e "${BLUE}==>${NC} $1"; }
success() { echo -e "${GREEN}==>${NC} $1"; }
error() { echo -e "${RED}==>${NC} $1" >&2; }

# Non-interactive apt: no debconf/needrestart/conffile prompts reading stdin
APT=(sudo DEBIAN_FRONTEND=noninteractive NEEDRESTART_MODE=a apt -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold)

BASE_PACKS=(
  apt-transport-https
  bash-completion
  build-essential
  ca-certificates
  curl
  debianutils
  file
  findutils
  fish
  fontconfig
  git
  gnupg
  iproute2
  libnss3-tools
  libssl-dev
  mtr
  nano
  ncdu
  nfs-common
  nmap
  openssh-client
  openssl
  openvpn
  procps
  software-properties-common
  sudo
  tar
  tmux
  ufw
  unzip
  vim
  wget
  xclip
  zip
  socat
  bubblewrap
  uidmap
  dbus-user-session
  unattended-upgrades
  needrestart
)

EXTRA_PACKS=(
  imagemagick
  luarocks
  neofetch
  pass
  pass-otp
  sshpass
  expect
  libpam-u2f
  pamu2fcfg
  fido2-tools
)

# Wrapped in main so bash parses the whole script before running it when piped from curl
main() {
  # Check sudo access upfront
  if ! sudo -v; then
    error "This script requires sudo access"
    exit 1
  fi

  # Keep sudo alive throughout the script
  while true; do
    sudo -n true
    sleep 60
    kill -0 "$$" || exit
  done 2>/dev/null &

  info "Updating and installing apt packages..."
  "${APT[@]}" update && "${APT[@]}" upgrade -y
  "${APT[@]}" install -y "${BASE_PACKS[@]}"
  "${APT[@]}" install -y "${EXTRA_PACKS[@]}"
  success "Apt packages installed"

  info "Installing Nerd Fonts (FiraCode)..."
  fonts_zip="FiraCode.zip"
  fonts_dir="$HOME/.local/share/fonts"
  mkdir -p "$fonts_dir"
  if ! ls "$fonts_dir"/FiraCode*.ttf &>/dev/null; then
    tmp_dir="$(mktemp -d)"
    wget -q -P "$tmp_dir" "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/$fonts_zip"
    wget -q -P "$tmp_dir" "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/SHA-256.txt"
    (cd "$tmp_dir" && grep -F "$fonts_zip" SHA-256.txt | sha256sum -c -)
    unzip -o "$tmp_dir/$fonts_zip" -d "$fonts_dir"
    rm -rf "$tmp_dir"
    fc-cache -fv
    success "Nerd Fonts installed"
  else
    info "FiraCode fonts already installed, skipping"
  fi

  info "Setting up Docker..."
  if ! command -v docker &>/dev/null; then
    docker_distro_id="$(. /etc/os-release && case " $ID ${ID_LIKE:-} " in
    *" ubuntu "*) echo ubuntu ;;
    *" debian "*) echo debian ;;
    *) echo "$ID" ;;
    esac)"
    docker_codename="$(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")"

    sudo install -m 0755 -d /etc/apt/keyrings
    sudo curl -fsSL "https://download.docker.com/linux/${docker_distro_id}/gpg" -o /etc/apt/keyrings/docker.asc

    # Docker's published apt signing key fingerprint (docs.docker.com) — must match before we trust it
    docker_key_fp="$(gpg --show-keys --with-fingerprint --with-colons /etc/apt/keyrings/docker.asc | awk -F: '/^fpr:/ { print $10; exit }')"
    if [[ "$docker_key_fp" != "9DC858229FC7DD38854AE2D88D81803C0EBFCD88" ]]; then
      error "Docker GPG key fingerprint mismatch (got ${docker_key_fp}) — aborting"
      exit 1
    fi

    sudo chmod a+r /etc/apt/keyrings/docker.asc

    sudo tee /etc/apt/sources.list.d/docker.sources >/dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/${docker_distro_id}
Suites: ${docker_codename}
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

    "${APT[@]}" update
    "${APT[@]}" install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin docker-ce-rootless-extras
    success "Docker installed"
  else
    info "Docker already installed, skipping"
  fi

  info "Setting up rootless Docker..."
  if ! docker context inspect rootless &>/dev/null; then
    sudo systemctl disable --now docker.service docker.socket
    sudo rm -f /var/run/docker.sock
    dockerd-rootless-setuptool.sh install
    docker context use rootless

    sudo mkdir -p /etc/systemd/system/user@.service.d
    sudo tee /etc/systemd/system/user@.service.d/delegate.conf >/dev/null <<'EOF'
[Service]
Delegate=cpu cpuset io memory pids
EOF
    sudo systemctl daemon-reload
    success "Rootless Docker configured"
  else
    info "Rootless Docker already configured, skipping"
  fi

  info "Setting up LazyVim..."
  if [[ ! -d ~/.config/nvim ]] || [[ ! -f ~/.config/nvim/lazy-lock.json ]]; then
    rm -rf ~/.config/nvim ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim
    git clone https://github.com/LazyVim/starter ~/.config/nvim
    rm -rf ~/.config/nvim/.git
    success "LazyVim installed"
  else
    info "LazyVim already configured, skipping"
  fi

  info "Installing mise..."
  if ! command -v mise &>/dev/null; then
    # mise's installer verifies the downloaded binary's checksum itself
    mise_install_script="$(mktemp)"
    curl -fsSL https://mise.run -o "$mise_install_script"
    sh "$mise_install_script"
    rm -f "$mise_install_script"
    success "mise installed"
  else
    info "mise already installed, skipping"
  fi

  info "Installing Claude Code..."
  if ! command -v claude &>/dev/null && [[ ! -x "$HOME/.local/bin/claude" ]]; then
    curl -fsSL https://claude.ai/install.sh | bash
    success "Claude Code installed"
  else
    info "Claude Code already installed, skipping"
  fi

  info "Setting Fish as default shell..."
  fish_path=$(which fish)
  if [[ "$SHELL" != "$fish_path" ]]; then
    sudo chsh -s "$fish_path" "$(whoami)"
    success "Fish set as default shell"
  else
    info "Fish already default shell, skipping"
  fi

  info "Cleaning up..."
  "${APT[@]}" autoclean && "${APT[@]}" autoremove -y
  touch ~/.hushlogin
  success "Cleanup complete"

  echo ""
  success "Setup complete! Reboot"
}

main "$@"
