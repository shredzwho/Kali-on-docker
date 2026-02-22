# ─────────────────────────────────────────────────────────────
#  Kali Linux Docker Image
#  Base: kalilinux/kali-rolling (official, always latest)
# ─────────────────────────────────────────────────────────────
FROM kalilinux/kali-rolling

ARG KALI_USER=kali
ARG KALI_PASSWORD=kali

# ── System update ──────────────────────────────────────────
RUN apt-get update && apt-get upgrade -y --no-install-recommends

# ── Core CLI tools & shell ─────────────────────────────────
RUN apt-get install -y --no-install-recommends \
    git \
    curl \
    wget \
    vim \
    nano \
    tmux \
    zsh \
    sudo \
    less \
    man-db \
    unzip \
    zip \
    jq \
    tree \
    htop \
    net-tools \
    iputils-ping \
    dnsutils \
    iproute2 \
    procps \
    ca-certificates \
    locales \
    && locale-gen en_US.UTF-8

# ── Kali Top 10 tools (nmap, metasploit, burpsuite, etc.) ──
RUN apt-get install -y --no-install-recommends \
    kali-tools-top10

# ── Network tools ──────────────────────────────────────────
RUN apt-get install -y --no-install-recommends \
    nmap \
    masscan \
    netcat-traditional \
    netcat-openbsd \
    wireshark-common \
    tshark \
    tcpdump \
    hping3 \
    traceroute \
    whois

# ── Web / Recon tools ──────────────────────────────────────
RUN apt-get install -y --no-install-recommends \
    sqlmap \
    dirb \
    nikto \
    httpie \
    gobuster \
    ffuf \
    wfuzz \
    whatweb \
    sublist3r

# ── Password & Crypto tools ────────────────────────────────
RUN apt-get install -y --no-install-recommends \
    hashcat \
    john \
    hydra \
    wordlists \
    crunch \
    medusa

# ── Exploitation ───────────────────────────────────────────
RUN apt-get install -y --no-install-recommends \
    exploitdb \
    beef-xss \
    set

# ── Forensics & Reverse engineering ───────────────────────
RUN apt-get install -y --no-install-recommends \
    binwalk \
    foremost \
    volatility3 \
    autopsy \
    exiftool \
    file \
    ltrace \
    strace \
    gdb \
    radare2

# ── Dev / Scripting ────────────────────────────────────────
RUN apt-get install -y --no-install-recommends \
    python3 \
    python3-pip \
    python3-venv \
    python3-dev \
    golang \
    ruby \
    perl

# ── Python security libs ───────────────────────────────────
RUN pip3 install --break-system-packages \
    requests \
    beautifulsoup4 \
    scapy \
    pwntools \
    impacket \
    paramiko \
    cryptography

# ── Oh-My-Zsh (non-interactive) ────────────────────────────
RUN sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended

# ── Create non-root user ───────────────────────────────────
RUN useradd -m -s /bin/zsh -G sudo "${KALI_USER}" \
    && echo "${KALI_USER}:${KALI_PASSWORD}" | chpasswd \
    && echo "${KALI_USER} ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# ── Copy Oh-My-Zsh and zshrc into user home ───────────────
RUN cp -r /root/.oh-my-zsh /home/${KALI_USER}/.oh-my-zsh \
    && chown -R ${KALI_USER}:${KALI_USER} /home/${KALI_USER}/.oh-my-zsh

COPY .zshrc /home/${KALI_USER}/.zshrc
RUN chown ${KALI_USER}:${KALI_USER} /home/${KALI_USER}/.zshrc

# ── Workspace directory ────────────────────────────────────
RUN mkdir -p /workspace && chown ${KALI_USER}:${KALI_USER} /workspace

# ── Cleanup ────────────────────────────────────────────────
RUN apt-get autoremove -y && apt-get clean && rm -rf /var/lib/apt/lists/*

# ── Default user & working dir ─────────────────────────────
USER ${KALI_USER}
WORKDIR /workspace

CMD ["/bin/zsh"]
