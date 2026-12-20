#!/usr/bin/env bash
set -euo pipefail

# Keep the Runtipi catalog recipe in step with Renovate image changes. Invoke
# once per top-level app directory after Renovate updates docker-compose.yml.
app_id=${1:?Usage: renovate-app-version.sh <app-id>}
app_dir="apps/$app_id"
config_file="$app_dir/config.json"

if [[ ! -f "$config_file" ]]; then
  echo "Missing $config_file" >&2
  exit 1
fi

compose_files=()
while IFS= read -r -d '' file; do
  compose_files+=("$file")
done < <(find "$app_dir" -type f -name docker-compose.yml \
  ! -path '*/.history/*' ! -name 'docker-compose.generated.yml' \
  ! -name 'docker-compose.dev.yml' -print0)

if ((${#compose_files[@]} == 0)); then
  echo "No docker-compose.yml found under $app_dir; nothing to synchronize."
  exit 0
fi

for yaml_file in "${compose_files[@]}"; do
  json_file="${yaml_file%docker-compose.yml}docker-compose.json"
  [[ -f "$json_file" ]] || continue

  yaml_services=$(yq -o=json '.services // {}' "$yaml_file")
  jq --argjson yaml "$yaml_services" '
    reduce (.services[] | {name, image} | select(.image != null)) as $service
      (.services |= map(if .name == $service.name then .image = $service.image else . end))
  ' "$json_file" > "$json_file.tmp"
  mv "$json_file.tmp" "$json_file"
done

# Catalog version tracks the main app image when it has a semantic version.
# For app versions embedded in npm commands, keep the two known MCP packages
# aligned as well; other dependency-only changes still bump tipi_version.
main_json="$app_dir/docker-compose.json"
main_image=""
if [[ -f "$main_json" ]]; then
  main_image=$(jq -r '.services[] | select(.isMain == true) | .image // empty' "$main_json" | head -n 1)
fi

version=""
if [[ "$main_image" == *:* && "$main_image" != *@* ]]; then
  version=${main_image##*:}
  version=${version#v}
  if [[ ! "$version" =~ ^[0-9]+\.[0-9]+(\.[0-9]+)?([+-][A-Za-z0-9.-]+)?$ ]]; then
    version=""
  fi
fi

if [[ "$app_id" == "mcp-ghost" && -f "$main_json" ]]; then
  version=$(grep -Eo '@tryghost/ghst@[0-9]+\.[0-9]+\.[0-9]+' "$main_json" | head -n 1 | cut -d@ -f3 || true)
fi
if [[ "$app_id" == "mcp-linkwarden" && -f "$main_json" ]]; then
  version=$(grep -Eo 'linkwarden-mcp@[0-9]+\.[0-9]+\.[0-9]+' "$main_json" | head -n 1 | cut -d@ -f2 || true)
fi

jq --arg version "$version" '
  .tipi_version = ((.tipi_version // 0) + 1)
  | if $version != "" then .version = $version else . end
' "$config_file" > "$config_file.tmp"
mv "$config_file.tmp" "$config_file"

echo "Synchronized $app_id; bumped tipi_version once."
