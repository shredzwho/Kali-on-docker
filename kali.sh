#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────
#  kali.sh — Kali Linux Docker Management Script
#  Usage: ./kali.sh [command]
# ─────────────────────────────────────────────────────────────

set -euo pipefail

# ── Colors ────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

# ── Config ────────────────────────────────────────────────────
COMPOSE_FILE="$(dirname "$0")/docker-compose.yml"
CONTAINER="kali-linux"

# ── Helpers ───────────────────────────────────────────────────
banner() {
  echo -e "${CYAN}"
  echo "  ██╗  ██╗ █████╗ ██╗     ██╗"
  echo "  ██║ ██╔╝██╔══██╗██║     ██║"
  echo "  █████╔╝ ███████║██║     ██║"
  echo "  ██╔═██╗ ██╔══██║██║     ██║"
  echo "  ██║  ██╗██║  ██║███████╗██║"
  echo "  ╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝╚═╝"
  echo -e "  ${BOLD}Kali Linux Docker Manager 🐉${NC}"
  echo ""
}

info()    { echo -e "${GREEN}[+]${NC} $*"; }
warn()    { echo -e "${YELLOW}[!]${NC} $*"; }
error()   { echo -e "${RED}[✗]${NC} $*"; exit 1; }
heading() { echo -e "\n${BOLD}${CYAN}$*${NC}"; }

check_docker() {
  if ! command -v docker &>/dev/null; then
    error "Docker is not installed. Get it from https://docs.docker.com/get-docker/"
  fi
}

is_running() {
  docker ps --format '{{.Names}}' 2>/dev/null | grep -q "^${CONTAINER}$"
}

# ── Commands ──────────────────────────────────────────────────

cmd_pull() {
  heading "Pulling latest Kali Linux image from Docker Hub..."
  docker pull kalilinux/kali-rolling
  info "Image updated! Run './kali.sh start' to launch."
}

cmd_start() {
  heading "Starting Kali container..."
  mkdir -p "$(dirname "$0")/workspace"

  # Pull image if not already present
  if ! docker image inspect kalilinux/kali-rolling &>/dev/null; then
    warn "Image not found locally. Pulling now..."
    cmd_pull
  fi

  if is_running; then
    warn "Container is already running. Run './kali.sh shell' to enter."
  else
    docker compose -f "$COMPOSE_FILE" up -d
    info "Container started!"
    info "Run './kali.sh shell' to get a shell."
    info "Tip: run './kali.sh setup' inside the container to install all tools."
  fi
}

cmd_shell() {
  heading "Opening Kali shell..."
  if ! is_running; then
    warn "Container not running. Starting it..."
    cmd_start
    sleep 1
  fi
  info "Entering ${CONTAINER}... (type 'exit' to leave shell)"
  docker exec -it "$CONTAINER" /bin/bash
}

cmd_stop() {
  heading "Stopping Kali container..."
  docker compose -f "$COMPOSE_FILE" stop
  info "Container stopped. Your data is preserved in volumes."
}

cmd_reset() {
  heading "Resetting container (volumes preserved)..."
  warn "This removes the container but keeps your workspace and kali-root volume."
  docker compose -f "$COMPOSE_FILE" down
  info "Done. Run './kali.sh start' to bring it back instantly."
}

cmd_destroy() {
  heading "Destroying everything..."
  warn "This removes the container AND the kali-root volume (installed tools will be lost)."
  warn "Your './workspace/' folder on this machine is NOT affected."
  read -rp "Are you sure? [y/N] " confirm
  if [[ "$confirm" =~ ^[Yy]$ ]]; then
    docker compose -f "$COMPOSE_FILE" down -v
    info "Destroyed. Your host workspace/ files are still intact."
  else
    info "Cancelled."
  fi
}

cmd_status() {
  heading "Container Status"
  if is_running; then
    echo -e "${GREEN}● Running${NC}"
    docker stats "$CONTAINER" --no-stream --format \
      "  CPU: {{.CPUPerc}}  MEM: {{.MemUsage}}  NET: {{.NetIO}}"
  else
    echo -e "${RED}● Stopped${NC}"
  fi

  echo ""
  heading "Image Info"
  docker images kalilinux/kali-rolling --format \
    "  Image: {{.Repository}}:{{.Tag}}  Size: {{.Size}}  Created: {{.CreatedSince}}" \
    2>/dev/null || echo "  Image not pulled yet. Run './kali.sh pull'"

  echo ""
  heading "Volumes"
  docker volume ls --filter name=kali --format "  {{.Name}}" 2>/dev/null || true
}

cmd_logs() {
  heading "Container Logs"
  docker compose -f "$COMPOSE_FILE" logs -f --tail=50
}

cmd_update() {
  heading "Updating to latest Kali image..."
  cmd_pull
  info "Recreating container with updated image..."
  docker compose -f "$COMPOSE_FILE" up -d --force-recreate
  info "Done! Your volumes (tools, files) are untouched."
}

cmd_run() {
  # Run a one-off command and exit
  if ! is_running; then
    cmd_start
    sleep 1
  fi
  docker exec "$CONTAINER" /bin/bash -c "$*"
}

cmd_setup() {
  heading "Installing Kali tools (this will take a while)..."
  if ! is_running; then
    warn "Container not running. Starting it..."
    cmd_start
    sleep 1
  fi

  info "Updating package lists..."
  docker exec "$CONTAINER" bash -c "apt-get update -y"

  info "[1/5] Installing Kali top-10 bundle..."
  docker exec "$CONTAINER" bash -c "DEBIAN_FRONTEND=noninteractive apt-get install -y kali-tools-top10" || warn "kali-tools-top10 had some issues, continuing..."

  info "[2/5] Installing network tools..."
  docker exec "$CONTAINER" bash -c "DEBIAN_FRONTEND=noninteractive apt-get install -y \
    nmap masscan netcat-traditional netcat-openbsd tshark tcpdump hping3 traceroute whois" || true

  info "[3/5] Installing web/recon tools..."
  docker exec "$CONTAINER" bash -c "DEBIAN_FRONTEND=noninteractive apt-get install -y \
    sqlmap gobuster ffuf nikto whatweb dirb wfuzz" || true

  info "[4/5] Installing password & exploitation tools..."
  docker exec "$CONTAINER" bash -c "DEBIAN_FRONTEND=noninteractive apt-get install -y \
    hashcat john hydra wordlists medusa crunch \
    exploitdb binwalk foremost radare2 gdb exiftool" || true

  info "[5/5] Installing dev tools + Python libs..."
  docker exec "$CONTAINER" bash -c "DEBIAN_FRONTEND=noninteractive apt-get install -y \
    python3 python3-pip python3-venv git vim nano tmux zsh curl wget golang ruby" \
    && docker exec "$CONTAINER" bash -c "pip3 install --break-system-packages \
      requests beautifulsoup4 scapy pwntools impacket paramiko cryptography" || true

  echo ""
  info "✅ Setup complete! All tools saved in the kali-root volume."
  info "   They will be present every time you start this container."
  info "   Run './kali.sh shell' and try: nmap --version"
}

usage() {
  banner
  echo -e "${BOLD}Usage:${NC} ./kali.sh <command>\n"
  echo -e "${BOLD}First time:${NC}"
  echo -e "  ${GREEN}pull${NC}     → Download latest Kali Linux image"
  echo -e "  ${GREEN}start${NC}    → Start the container (auto-pulls if needed)"
  echo -e "  ${GREEN}shell${NC}    → Open a bash shell inside Kali"
  echo -e "  ${GREEN}setup${NC}    → Install all security tools (run once after first start)"
  echo ""
  echo -e "${BOLD}Daily use:${NC}"
  echo -e "  ${GREEN}start${NC}    → Start the container"
  echo -e "  ${GREEN}shell${NC}    → Open interactive bash shell"
  echo -e "  ${GREEN}stop${NC}     → Stop the container (data preserved)"
  echo -e "  ${GREEN}run <cmd>${NC} → Run a single command inside Kali"
  echo ""
  echo -e "${BOLD}Management:${NC}"
  echo -e "  ${GREEN}status${NC}   → Container status, image info, volumes"
  echo -e "  ${GREEN}logs${NC}     → Tail container logs"
  echo -e "  ${GREEN}update${NC}   → Pull latest Kali image + recreate container"
  echo -e "  ${GREEN}reset${NC}    → Remove container (volumes/files kept)"
  echo -e "  ${GREEN}destroy${NC}  → Remove container + kali-root volume (⚠ tools lost)"
  echo ""
  echo -e "${BOLD}Examples:${NC}"
  echo -e "  ./kali.sh pull                          # get latest Kali"
  echo -e "  ./kali.sh start && ./kali.sh shell      # start + enter"
  echo -e "  ./kali.sh setup                         # install all tools (once)"
  echo -e "  ./kali.sh run nmap -sV scanme.nmap.org  # quick scan"
  echo ""
}

# ── Entry point ───────────────────────────────────────────────
check_docker

case "${1:-}" in
  pull)    cmd_pull    ;;
  start)   banner; cmd_start  ;;
  shell)   banner; cmd_shell  ;;
  stop)    cmd_stop    ;;
  reset)   cmd_reset   ;;
  destroy) cmd_destroy ;;
  status)  cmd_status  ;;
  logs)    cmd_logs    ;;
  update)  cmd_update  ;;
  setup)   cmd_setup   ;;
  run)     shift; cmd_run "$@" ;;
  *)       usage ;;
esac
