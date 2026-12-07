#!/usr/bin/env bash
set -euo pipefail

case "${1:---dry-run}" in
  --dry-run) apply=false ;;
  --apply) apply=true ;;
  *) printf 'Usage: %s [--dry-run|--apply]\n' "$0" >&2; exit 2 ;;
esac
if (( $# > 1 )); then printf 'Pass at most one option.\n' >&2; exit 2; fi
command -v jq >/dev/null || { printf 'Bootstrap requires jq.\n' >&2; exit 1; }

repo=$(cd -- "$(dirname -- "$0")" && pwd -P)
shared="$HOME/.agents"
pi_dir=${PI_CODING_AGENT_DIR:-"$HOME/.pi/agent"}
backup_root="${XDG_STATE_HOME:-"$HOME/.local/state"}/pi-setup"
backup=''
settings="$pi_dir/settings.json"

# Refuse to replace a directory that contains this checkout.
if [[ -d "$shared/skills" ]]; then
  current_skills=$(cd -- "$shared/skills" && pwd -P)
  if [[ "$repo" == "$current_skills" || "$repo" == "$current_skills/"* ]]; then
    printf 'Move the checkout outside %s first.\n' "$shared/skills" >&2
    exit 1
  fi
fi

exists() { [[ -e "$1" || -L "$1" ]]; }

# Keep personal settings and npm package filters. Update only the pins this repo owns.
current=/dev/null
if exists "$settings"; then current=$settings; fi
merged=$(jq -n --slurpfile defaults "$repo/pi/settings.json" --slurpfile live "$current" '
  def source: if type == "object" then .source else . end;
  def matches($name): source | type == "string" and (. == $name or startswith($name + "@"));
  $defaults[0] as $template | ($live[0] // {}) as $existing |
  if ($existing | type) != "object" or (($existing.packages // []) | type) != "array" then
    error("Existing Pi settings must be an object with an optional packages array")
  else
    ($template * $existing) |
    .packages = (reduce $template.packages[] as $pin (($existing.packages // []);
      ($pin | sub("@[^@]+$"; "")) as $name |
      if any(.[]; matches($name)) then
        map(if matches($name) then (if type == "object" then .source = $pin else $pin end) else . end)
      else . + [$pin] end))
  end
')

backup_target() {
  local target=$1 label=$2
  if exists "$target"; then
    if "$apply"; then
      if [[ -z "$backup" ]]; then
        mkdir -p -- "$backup_root"
        backup=$(mktemp -d "$backup_root/backup.XXXXXX")
        printf 'Backup directory: %s\n' "$backup"
      fi
      mkdir -p -- "$(dirname -- "$backup/$label")"
      mv -- "$target" "$backup/$label"
      printf 'Backed up %s\n' "$target"
    else
      printf 'Would back up %s\n' "$target"
    fi
  fi
}

install_resource() {
  local mode=$1 source=$2 target=$3 label=$4
  if [[ "$mode" == link ]]; then
    if [[ -L "$target" && $(readlink "$target") == "$source" ]]; then return; fi
  elif [[ -f "$target" ]] && cmp -s "$source" "$target"; then
    return
  fi
  backup_target "$target" "$label"
  if "$apply"; then
    mkdir -p -- "$(dirname -- "$target")"
    if [[ "$mode" == link ]]; then ln -s -- "$source" "$target"; else cp -- "$source" "$target"; fi
    printf 'Installed %s\n' "$target"
  else
    printf 'Would %s %s -> %s\n' "$mode" "$source" "$target"
  fi
}

install_resource link "$repo/skills" "$shared/skills" shared/skills
install_resource link "$repo/agents/bugbot.md" "$shared/bugbot.md" shared/bugbot.md
backup_target "$pi_dir/skills/socratic-tutor" pi/skills/socratic-tutor

for folder in extensions prompts; do
  for source in "$repo/pi/$folder/"*; do
    [[ -f "$source" ]] || continue
    name=${source##*/}
    install_resource copy "$source" "$pi_dir/$folder/$name" "pi/$folder/$name"
  done
done

if ! exists "$settings" || [[ $(jq -cS . "$settings") != $(jq -cS . <<< "$merged") ]]; then
  backup_target "$settings" pi/settings.json
  if "$apply"; then
    mkdir -p -- "$pi_dir"
    (umask 077; printf '%s\n' "$merged" > "$settings")
    printf 'Installed %s\n' "$settings"
  else
    printf 'Would merge settings at %s\n' "$settings"
  fi
fi

if ! "$apply"; then printf 'Dry run only. Use --apply to install.\n'; fi
