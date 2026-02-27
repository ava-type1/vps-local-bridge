---
name: vps-local-bridge
description: Bridge a VPS-hosted OpenClaw agent to your local Mac (or Linux) machine via Tailscale SSH. Enables the always-on VPS brain to run commands, access files, and invoke local tools (Xcode, Homebrew, local services, etc.) on your personal machine. Also enables SSH access from a phone using OpenClaw as a relay. Use when you want OpenClaw running on a VPS to reach local machine resources, when you want to SSH into your Mac from your phone in the field, or when setting up a persistent remote dev environment accessible from anywhere.
---

# VPS → Local Machine Bridge via Tailscale

Your VPS runs OpenClaw 24/7. Your Mac has Xcode, local files, and tools the VPS can't run. This skill bridges them — the VPS agent SSHs into your Mac on demand, and you can reach your Mac from your phone anywhere in the world.

## Prerequisites

- OpenClaw running on a Linux VPS
- Mac (or Linux) local machine
- [Tailscale](https://tailscale.com) account (free tier works)
- Tailscale installed on both VPS and Mac
- SSH enabled on Mac: System Settings → General → Sharing → Remote Login → ON

## Setup

### 1. Install & Connect Tailscale

On your **Mac**:
```bash
brew install tailscale
sudo tailscaled &
tailscale up
```

On your **VPS**:
```bash
curl -fsSL https://tailscale.com/install.sh | sh
tailscale up
```

Both machines will appear in your [Tailscale admin panel](https://login.tailscale.com/admin/machines). Note your Mac's Tailscale IP (format: `100.x.x.x`).

### 2. Set Up SSH Key Auth (Passwordless)

On your **VPS**, generate a key if you don't have one:
```bash
ssh-keygen -t ed25519 -C "vps-openclaw-bridge"
```

Copy it to your Mac:
```bash
ssh-copy-id YOUR_MAC_USERNAME@YOUR_TAILSCALE_IP
```

Test it:
```bash
ssh YOUR_MAC_USERNAME@YOUR_TAILSCALE_IP "echo connected"
```

### 3. Add SSH Config Entry

On your **VPS**, add to `~/.ssh/config`:
```
Host mac
    HostName YOUR_TAILSCALE_IP
    User YOUR_MAC_USERNAME
    IdentityFile ~/.ssh/id_ed25519
    ServerAliveInterval 60
    ServerAliveCountMax 3
```

Now you can just type `ssh mac` from the VPS.

### 4. Create the Launcher Script

Run the setup script to generate a context-aware launcher on your Mac:
```bash
bash scripts/create-launcher.sh
```

This creates `~/bin/agent` on your Mac. Usage:
```bash
agent             # launch default session
agent myproject   # launch named session (cd ~/Projects/myproject first)
```

The launcher uses `screen` so sessions persist across disconnects.

### 5. Restrict SSH to Tailscale Only (Recommended)

On your **Mac**, edit `/etc/ssh/sshd_config`:
```
ListenAddress YOUR_TAILSCALE_IP
```

Reload SSH:
```bash
sudo launchctl unload /System/Library/LaunchDaemons/ssh.plist
sudo launchctl load /System/Library/LaunchDaemons/ssh.plist
```

Now SSH only accepts connections from within your Tailscale network.

## Daily Usage

**From your VPS agent (OpenClaw):**
```bash
ssh mac "cd ~/Projects/myapp && xcodebuild -scheme MyApp build"
ssh mac "cat ~/Documents/notes.txt"
ssh mac "agent myapp"   # start persistent session
```

**From your phone (field access):**
See `references/phone-access.md` for Termius setup.

## How OpenClaw Uses This

The agent SSHs into your Mac for tasks that require local tools:
- Build Xcode projects, run Swift/Kotlin targets
- Read/write local files not synced to the VPS
- Invoke local CLIs (Homebrew tools, local dev servers)
- Run `screen`-backed sessions that persist while you're in the field

For more on phone/field access: see `references/phone-access.md`
