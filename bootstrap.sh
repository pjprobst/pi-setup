#!/usr/bin/env bash
set -euo pipefail

mode=${1:---dry-run}
case "$mode" in
  --dry-run) apply=false ;;
  --apply|--capture) apply=true ;;
  *) printf 'Usage: %s [--dry-run|--apply|--capture]\n' "$0" >&2; exit 2 ;;
esac
if (( $# > 1 )); then printf 'Pass at most one option.\n' >&2; exit 2; fi
command -v jq >/dev/null || { printf 'Bootstrap requires jq.\n' >&2; exit 1; }

repo=$(cd -- "$(dirname -- "$0")" && pwd -P)
shared="$HOME/.agents"
pi_dir=${PI_CODING_AGENT_DIR:-"$HOME/.pi/agent"}
backup_root="${XDG_STATE_HOME:-"$HOME/.local/state"}/pi-setup"
backup=''
settings="$pi_dir/settings.json"
template="$repo/pi/settings.json"

exists() { [[ -e "$1" || -L "$1" ]]; }
linked_to() { [[ -L "$1" && $(readlink "$1") == "$2" ]]; }

# Refuse to replace a directory that contains this checkout.
for managed_dir in "$shared/skills" "$pi_dir/prompts" "$pi_dir/agents"; do
  [[ -d "$managed_dir" ]] || continue
  resolved=$(cd -- "$managed_dir" && pwd -P)
  if [[ "$repo" == "$resolved" || "$repo" == "$resolved/"* ]]; then
    printf 'Move the checkout outside %s first.\n' "$managed_dir" >&2
    exit 1
  fi
done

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
    if linked_to "$target" "$source"; then return; fi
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

# Import local-only files before linking a directory. Check both trees before writing.
merge_tree() (
  shopt -s dotglob nullglob
  local from=$1 to=$2 phase=$3 item dest
  for item in "$from/"*; do
    dest="$to/${item##*/}"
    if [[ -L "$item" || -L "$dest" ]]; then
      printf 'Resolve symlink manually before linking: %s -> %s\n' "$item" "$dest" >&2
      return 1
    elif [[ -d "$item" ]] && { [[ -d "$dest" ]] || ! exists "$dest"; }; then
      merge_tree "$item" "$dest" "$phase" || return 1
    elif [[ -f "$item" ]] && ! exists "$dest"; then
      if [[ "$phase" == copy ]]; then
        mkdir -p -- "$to"
        cp -- "$item" "$dest"
        printf 'Imported %s\n' "$dest"
      elif ! "$apply"; then
        printf 'Would import %s\n' "$dest"
      fi
    elif [[ -f "$item" && -f "$dest" ]] && cmp -s "$item" "$dest"; then
      continue
    else
      printf 'Resolve conflict before linking: %s and %s\n' "$item" "$dest" >&2
      return 1
    fi
  done
)

migrate_directory() {
  local source=$1 target=$2 label=$3 phase=$4
  if linked_to "$target" "$source"; then return; fi
  if exists "$target"; then
    if [[ ! -d "$target" || -L "$target" ]]; then
      printf 'Expected a regular directory at %s; resolve manually.\n' "$target" >&2
      return 1
    fi
    if [[ "$phase" == check ]] || "$apply"; then merge_tree "$target" "$source" "$phase"; fi
  fi
  if [[ "$phase" == copy ]]; then install_resource link "$source" "$target" "$label"; fi
}

is_agent_file() {
  awk '
    NR == 1 && /^---[[:space:]]*$/ { header = 1; next }
    NR == 1 { exit }
    header && /^---[[:space:]]*$/ { closed = 1; exit }
    header && /^name:[[:space:]]*[^[:space:]]/ { name = 1 }
    header && /^description:/ { description = 1 }
    END { exit !(name && description && closed) }
  ' "$1"
}

capture() {
  local captured source target name temp
  if ! linked_to "$pi_dir/agents" "$repo/agents"; then
    printf 'Run --apply before capturing agents.\n' >&2
    return 1
  fi
  captured=$(jq -es '
    def source: if type == "object" then .source else . end;
    def portable_package: source | strings | test(
      "^npm:([@][a-zA-Z0-9_.-]+/)?[a-zA-Z0-9_.-]+(@[a-zA-Z0-9_.*^~+<>=| -]+)?$|^(git:|https://)[a-zA-Z0-9.-]+/[a-zA-Z0-9_.-]+(/[a-zA-Z0-9_.-]+)+(@[a-zA-Z0-9_./+-]+)?$");
    if length != 1 or (.[0] | type) != "object" then error("Expected one Pi settings object") else .[0] end
    | del(.lastChangelogVersion, .extensionChangelogVersions, .sessionDir, .httpProxy,
          .shellPath, .shellCommandPrefix, .npmCommand, .selfUpdateCommand, .externalEditor,
          .extensions, .skills, .prompts, .themes, .subagents.machines,
          .subagents.agentScanDirs, .subagents.agentExcludeDirs)
    | if has("packages") then .packages |= map(select(portable_package)) else . end
    | walk(if type == "object" then with_entries(select(
        .key | test("^(api[_-]?key|.*[_-]?token|password|secret|authorization|credentials|headers|env)$"; "i") | not)) else . end)
  ' "$settings")
  for source in "$shared/"*.md; do
    [[ -f "$source" && ${source##*/} != *.chain.md ]] && is_agent_file "$source" || continue
    target="$repo/agents/${source##*/}"
    if exists "$target" && { [[ -L "$target" || ! -f "$target" ]] || ! cmp -s "$source" "$target"; }; then
      printf 'Resolve agent conflict before capture: %s and %s\n' "$source" "$target" >&2
      return 1
    fi
  done
  for source in "$shared/"*.md; do
    [[ -f "$source" && ${source##*/} != *.chain.md ]] && is_agent_file "$source" || continue
    name=${source##*/}
    target="$repo/agents/$name"
    if ! exists "$target"; then
      cp -- "$source" "$target"
      printf 'Captured %s\n' "$target"
    fi
    backup_target "$source" "shared/$name"
  done
  if [[ $(jq -cS . "$template") != $(jq -cS . <<< "$captured") ]]; then
    temp=$(mktemp "$repo/pi/.settings.XXXXXX")
    if ! printf '%s\n' "$captured" > "$temp" || ! mv -- "$temp" "$template"; then
      rm -f -- "$temp"
      return 1
    fi
    printf 'Captured %s\n' "$template"
  fi
}

if [[ "$mode" == --capture ]]; then capture; exit; fi

# Keep personal settings and package filters. Update only sources this repo manages.
current=/dev/null
if exists "$settings"; then current=$settings; fi
merged=$(jq -n --slurpfile defaults "$template" --slurpfile live "$current" '
  def source: if type == "object" then .source else . end;
  def package_key: source | if type == "string" and test("^(npm:|git:|https://)") then sub("@[^@/]+$"; "") else . end;
  $defaults[0] as $template | ($live[0] // {}) as $existing |
  if ($existing | type) != "object" or (($existing.packages // []) | type) != "array" then
    error("Existing Pi settings must be an object with an optional packages array")
  else
    ($template * $existing) |
    if ($template | has("packages")) then
      .packages = (reduce $template.packages[] as $entry (($existing.packages // []);
        ($entry | source) as $pin | ($entry | package_key) as $key |
        if any(.[]; package_key == $key) then
          map(if package_key == $key then
            if type == "object" then ((if ($entry | type) == "object" then $entry + . else . end) | .source = $pin)
            else $entry end
          else . end)
        else . + [$entry] end))
    else . end
  end
')

migrate_directory "$repo/pi/prompts" "$pi_dir/prompts" pi/prompts check
migrate_directory "$repo/agents" "$pi_dir/agents" pi/agents check
install_resource link "$repo/skills" "$shared/skills" shared/skills
migrate_directory "$repo/pi/prompts" "$pi_dir/prompts" pi/prompts copy
migrate_directory "$repo/agents" "$pi_dir/agents" pi/agents copy
if linked_to "$shared/bugbot.md" "$repo/agents/bugbot.md"; then
  backup_target "$shared/bugbot.md" shared/bugbot.md
fi
backup_target "$pi_dir/skills/socratic-tutor" pi/skills/socratic-tutor

for source in "$repo/pi/extensions/"*; do
  [[ -f "$source" ]] || continue
  name=${source##*/}
  install_resource copy "$source" "$pi_dir/extensions/$name" "pi/extensions/$name"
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
