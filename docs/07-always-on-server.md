# The always-on server

An old laptop, a mini PC or a small VPS that stays on all day. It runs the jobs nobody should have to watch: schedules, webhooks, overnight builds and the agent fleet. You reach it over SSH from your main machine.

Set it up with the [server setup prompt](../prompts/setup/always-on-server.md). This page explains the choices behind each step.

## What runs on it

| Piece | Why |
|---|---|
| Claude Code and this stack | The same router, skills and rules as your main machine. |
| [Hermes Agent](https://github.com/NousResearch/hermes-agent) | An agent runtime with schedules, messaging, subagents and sandboxed terminals. It can import settings from `~/.claude`. |
| [n8n](https://github.com/n8n-io/n8n) in Docker | Triggers and webhooks for workflows. |
| [OmniRoute](https://github.com/cheaper-inference/OmniRoute) as a user service | Free model calls for unattended scripts. |
| [cloudflared](https://github.com/cloudflare/cloudflared) | Reach a local service from the internet without opening a port. |

## Safety choices

- **Firewall first.** `ufw` denies all incoming traffic except SSH.
- **Everything on localhost.** n8n and OmniRoute bind to `127.0.0.1`. You reach their dashboards with an SSH port forward, for example `ssh -L 5678:localhost:5678 you@server`.
- **Tunnels instead of ports.** A Cloudflare quick tunnel gives a temporary public address for tests. A named tunnel gives a fixed address after `cloudflared tunnel login`, which is a manual step.
- **Security updates on.** `unattended-upgrades` installs them without you.
- **No lockouts.** The prompt never turns off password login before a key login works.

## Laptop tips

- Set the lid to "ignore" in `/etc/systemd/logind.conf`, then reboot once. Do not restart logind over SSH, it can end your session.
- A wired network beats Wi-Fi. On Wi-Fi only, turn off Wi-Fi power saving.
- Keep it plugged in, and keep the battery in, as a free UPS.

## Running services without a login

`systemctl --user enable --now <service>` starts a service for your user. `sudo loginctl enable-linger $USER` keeps user services running after you log out. Check them with `systemctl --user status` and `docker ps`.

## Using it from your main machine

- Open Claude Code on the server over SSH and work as usual.
- Point the automation hub `.env` on the server at the local OmniRoute.
- Read `~/SERVER-SETUP-REPORT.md` for addresses, stop commands and manual steps.
