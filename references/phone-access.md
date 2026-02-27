# Field Access via Phone

Access your Mac from your phone anywhere — even with no cell signal as long as you have data.

## Recommended App: Termius

Termius (iOS/Android) is the most polished SSH client for mobile. Free tier supports everything needed here.

[Download Termius](https://termius.com)

## Setup

### 1. Install Tailscale on Your Phone

Install Tailscale from the App Store / Play Store and sign in with the same account as your VPS and Mac. Your Mac will appear in the device list automatically.

### 2. Add Your Mac as a Host in Termius

1. Open Termius → New Host
2. **Address:** your Mac's Tailscale IP (`100.x.x.x`)
3. **Port:** 22
4. **Username:** your Mac username
5. **Auth:** SSH key (import the private key you generated, or use password as fallback)

### 3. Connect

1. Enable Tailscale on your phone (tap the toggle)
2. Open Termius → tap your Mac host
3. You're in — full terminal on your Mac

## Workflow in the Field

Once connected to your Mac via Termius:

```bash
# Resume a named screen session (persistent, survives disconnects)
agent myproject

# Or list running sessions
screen -ls

# Reattach to a specific one
screen -r myproject
```

Sessions started with the `agent` launcher persist on your Mac even after you disconnect — so you can start a long build on your phone, close Termius, drive to the job site, and reattach later.

## Tips

- **Low signal:** Screen keeps your session alive if the SSH connection drops. Just reattach when you're back online.
- **Keyboard:** Termius has a customizable toolbar with common keys (Tab, Ctrl, arrows). Worth configuring before heading to the field.
- **Tailscale subnet routing:** If you need to reach other devices on your home network from the field, enable subnet routing in your Tailscale settings.
