# 🐉 Kali Linux in Docker

Run the **official Kali Linux** image from Docker Hub — no build step, no dual-boot. Pull once, run anytime. Installed tools persist across restarts via Docker volumes.

---

## 📋 Prerequisites

| Requirement | Notes |
|---|---|
| [Docker Desktop](https://www.docker.com/products/docker-desktop/) | v24+ |
| 10–20 GB free disk | Depending on tool bundles installed |
| macOS / Linux host | Windows needs WSL2 |

---

## 🚀 Quick Start

```bash
cd kali-docker
chmod +x kali.sh

# 1. Pull the latest official Kali Linux image
./kali.sh pull

# 2. Start the container
./kali.sh start

# 3. Enter the shell 🐉
./kali.sh shell
```

---

## 📦 Installing Tools (Inside the Shell)

After running `./kali.sh shell`, you are inside the Kali Linux container. Run these commands to install tools.

> **Note**: Tools are saved in the `kali-root` Docker volume — you only install once. Every future start of the container will have them ready.

### Step 1 — Fix locale warnings (run this first)
```bash
apt-get update && apt-get install -y locales
locale-gen en_US.UTF-8
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
```

### Step 2 — Install by category (pick what you need)

```bash
# ── Top 10 most popular Kali tools ───────────────────────────
# Includes: nmap, metasploit, burpsuite, sqlmap, aircrack-ng, etc.
apt-get install -y kali-tools-top10

# ── Network scanning & analysis ──────────────────────────────
apt-get install -y nmap masscan netcat-traditional netcat-openbsd \
  tshark tcpdump hping3 traceroute whois arp-scan

# ── Web application hacking ──────────────────────────────────
apt-get install -y sqlmap gobuster ffuf nikto whatweb dirb wfuzz zaproxy

# ── Password attacks & wordlists ─────────────────────────────
apt-get install -y hashcat john hydra medusa crunch wordlists

# ── Exploitation frameworks ───────────────────────────────────
apt-get install -y metasploit-framework exploitdb beef-xss set

# ── Wireless / WiFi hacking ───────────────────────────────────
apt-get install -y aircrack-ng kismet reaver wifite bully

# ── Forensics & recovery ──────────────────────────────────────
apt-get install -y binwalk foremost autopsy bulk-extractor exiftool

# ── Reverse engineering & binary analysis ─────────────────────
apt-get install -y radare2 gdb ltrace strace binutils

# ── Sniffing & spoofing / MITM ────────────────────────────────
apt-get install -y wireshark ettercap-text-only bettercap dsniff arpwatch

# ── Information gathering / OSINT ─────────────────────────────
apt-get install -y recon-ng theharvester amass maltego subfinder

# ── Post-exploitation ─────────────────────────────────────────
apt-get install -y weevely mimikatz

# ── Social engineering ────────────────────────────────────────
apt-get install -y set

# ── Crypto & steganography ────────────────────────────────────
apt-get install -y steghide stegosuite hashid

# ── Dev tools & scripting ─────────────────────────────────────
apt-get install -y python3 python3-pip python3-venv git vim nano \
  tmux zsh curl wget golang ruby perl
```

### Step 3 — Install Python security libraries
```bash
pip3 install --break-system-packages \
  requests beautifulsoup4 scapy pwntools \
  impacket paramiko cryptography
```

### Step 4 — (Optional) Install everything at once

```bash
# CLI-only bundle — best for Docker, covers most tools (~5GB)
apt-get install -y kali-linux-headless

# Everything Kali has — ⚠ very large (~17GB, takes a long time)
apt-get install -y kali-linux-everything
```

> **Interactive prompts during install**: If asked for **console encoding**, type `27` (UTF-8) and press Enter. For all other prompts, press Enter to accept defaults.

---

## 🛠 Management Commands

```
./kali.sh pull      → Pull latest kali-rolling image from Docker Hub
./kali.sh start     → Start container (auto-pulls if needed)
./kali.sh shell     → Open interactive bash shell inside Kali
./kali.sh stop      → Stop container (data preserved)
./kali.sh update    → Pull latest image + recreate container
./kali.sh status    → Container status, image info, volumes
./kali.sh run <cmd> → Run a single command and exit
./kali.sh reset     → Remove container (volumes kept)
./kali.sh destroy   → ⚠ Remove container + kali-root volume
./kali.sh logs      → Tail container logs
```

### Quick one-liner examples
```bash
./kali.sh run nmap -sV scanme.nmap.org
./kali.sh run sqlmap -u "http://target/?id=1" --dbs
./kali.sh status
```

---

## 📁 Structure

```
kali-docker/
├── docker-compose.yml   ← Container config
├── kali.sh              ← Management script
├── .env                 ← Config variables
├── workspace/           ← Your files (persisted on host)
└── README.md
```

### Persistence

| What | Location | Persists? |
|---|---|---|
| Your files & scripts | `./workspace` → `/workspace` | ✅ Host folder |
| Installed tools + configs | `kali-root` Docker volume → `/root` | ✅ Docker volume |
| The container itself | — | ❌ Recreated on `reset` (fine) |

---

## ⚙️ Configuration (`.env`)

```env
WORKSPACE=./workspace   # local folder mounted as /workspace
DISPLAY=:0              # for X11 GUI apps
```

---

## 🌐 Networking

The container runs in **host network mode** — tools like `nmap`, `tcpdump`, and `hping3` access your real network interfaces directly. No port mapping needed.

> **macOS note**: Docker Desktop on Mac routes host networking through a Linux VM, so network tools work correctly through Docker's virtual network.

---

## 🖥 GUI Tools (X11)

**macOS**: Install [XQuartz](https://www.xquartz.org/), then:
```bash
xhost + localhost
# Set in .env: DISPLAY=host.docker.internal:0
```

**Linux**:
```bash
xhost +local:docker
```

---

## ⚠️ Legal Disclaimer

For **ethical hacking, CTFs, and educational use only**. Always obtain proper authorization before testing systems you don't own.
