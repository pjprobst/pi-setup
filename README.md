# pi-setup

My [Pi](https://pi.dev/) setup, shared skills, and custom read-only Bugbot subagent. The checkout is the source of truth; Pi's live config and runtime data stay outside it.

## Restore on another machine

Install Pi (this setup was migrated from Pi 1.8.0) and `jq`, then:

```sh
mkdir -p ~/src
git clone https://github.com/pjprobst/pi-setup.git ~/src/pi-setup
cd ~/src/pi-setup
./bootstrap.sh              # Preview changes
./bootstrap.sh --apply      # Install and back up anything replaced
```

Keep the checkout outside `~/.pi/agent` and `~/.agents/skills`. Bootstrap links `skills/` at `~/.agents/skills` and `agents/bugbot.md` at `~/.agents/bugbot.md`. It installs the Pi prompts and extensions, and merges pinned package versions into Pi settings while preserving existing preferences and unrelated packages. The duplicate Pi-local `socratic-tutor` is backed up. Backups go under `${XDG_STATE_HOME:-$HOME/.local/state}/pi-setup/`; the script prints the exact directory. Use `PI_CODING_AGENT_DIR` if you have a nonstandard Pi config location.

Restart Pi to pick up settings and reconcile dependencies. Use `/login` on a new machine. The checked-in template sets `defaultProjectTrust` to `always` for my setup; if you want Pi to ask before trusting project configuration, use `ask` in your live settings. Existing trust preferences are not overwritten.

## What lives here

- `skills/`: Shared skills, including their bundled references and assets. Some depend on another harness's tools or services and won't work unchanged everywhere.
- `agents/bugbot.md`: Pi's read-only child reviewer. `skills/review-bugbot/` is the separate routing skill. To port the agent, translate its frontmatter and preserve the read-only tool allowlist.
- `pi/`: Settings template, local extensions, and prompt templates. Pinned dependencies restore bundled subagents and skills, including `council-mode`; their installed files aren't vendored.

Pi's live settings and copied prompt/extension files are not linked back to the checkout. Make changes you want to keep in the repo first, then rerun bootstrap. Credentials, sessions, machine state, and caches are not part of this backup. Review third-party skills and assets for redistribution rights before making the full repository public.
