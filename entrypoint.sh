#!/bin/sh
set -euo pipefail

: "${do_access_token:?Error: do_access_token env variable is required}"
: "${do_project_id:?Error: do_project_id env variable is required}"
: "${do_tag_name:?Error: do_tag_name env variable is required}"

STH_OUTPUTS_PATH="${STH_OUTPUTS_PATH:-/app/outputs.json}"

echo "📝 Updating project $do_project_id description to include tag '$do_tag_name'..."

resp=$(
  curl -fsS -X PATCH "https://api.digitalocean.com/v2/projects/$do_project_id" \
    -H "Authorization: Bearer $do_access_token" \
    -H "Content-Type: application/json" \
    -d "$(cat <<JSON
{
  "description": "starthub-tag:$do_tag_name"
}
JSON
)"
)

# extract and emit
project_id="$(echo "$resp" | jq -r '.project.id')"
desc="$(echo "$resp" | jq -r '.project.description')"

[ -z "${project_id:-}" ] && { echo "❌ Failed to update project"; echo "$resp" | jq .; exit 1; }

echo "✅ Updated. description='$desc'"
printf '{ "project_id": "%s", "description": "%s" }\n' "$project_id" "$desc" > "$STH_OUTPUTS_PATH"
jq . "$STH_OUTPUTS_PATH"
