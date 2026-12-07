# pi-setup

My [Pi](https://pi.dev/) setup, shared skills, and subagents.

## How to restore on another machine

Install Pi (this setup was migrated from Pi 1.8.0) and `jq`, then:

```sh
mkdir -p ~/src
git clone https://github.com/pjprobst/pi-setup.git ~/src/pi-setup
cd ~/src/pi-setup
./bootstrap.sh              # Preview changes
./bootstrap.sh --apply      # Install and back up anything replaced
```

## How to save changes you make in Pi

Edits in the three linked directories already show up in the checkout. Use `~/.pi/agent/agents/` (or the repo's `agents/`) for new subagents. If Pi creates an agent Markdown file directly in `~/.agents/`, or you change live Pi settings, run:

```sh
cd ~/src/pi-setup
./bootstrap.sh --capture
git status --short
```
