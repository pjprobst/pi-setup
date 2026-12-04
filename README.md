# pi-setup

My [Pi](https://pi.dev/) settings, extensions, prompts, and skills.

## Copy the setup

1. [Install Pi](https://pi.dev/). Back up `~/.pi/agent` if you already use Pi; the copy below can overwrite existing config files.
2. Run:

   ```sh
   git clone https://github.com/pjprobst/pi-setup.git
   mkdir -p ~/.pi/agent
   cp -R pi-setup/extensions pi-setup/prompts pi-setup/skills pi-setup/settings.json ~/.pi/agent/
   ```

3. In `~/.pi/agent/settings.json`, set `defaultProjectTrust` to `"ask"` if you want Pi to prompt before trusting new projects. My setup uses `"always"`.
4. Run `pi` from your project. Pi installs the listed packages on first launch. Use `/login` to sign in and `/model` to pick an available model.
