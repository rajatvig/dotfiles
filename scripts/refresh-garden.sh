#!/usr/bin/env bash
#
# Refresh a garden file by planting every git repository found under a directory.
#
#   refresh-garden.sh [GARDEN_FILE] [DEV_DIR] [EXCLUDE_FILE...]
#
# Repositories already declared as trees in any EXCLUDE_FILE (typically the
# garden files that GARDEN_FILE includes) are skipped, so another file can own a
# subset of the repositories without them being re-added here.
#

set -uo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GARDEN_FILE="${1:-${script_dir}/../config/.config/garden/garden.yaml}"
DEV_DIR="${2:-${HOME}/development}"
shift $(($# < 2 ? $# : 2))
EXCLUDE_FILES=("$@")

echo "Refreshing garden configuration..."
echo "Garden file: ${GARDEN_FILE}"
echo "Development directory: ${DEV_DIR}"
echo

if [[ ! -d ${DEV_DIR} ]]; then
  echo "Error: Development directory not found: ${DEV_DIR}"
  exit 1
fi

# Tree names are relative to the garden root, not to DEV_DIR
garden_root=$(sed -n 's/^  root: *//p' "${GARDEN_FILE}" | head -1)
garden_root="${garden_root/#\~/${HOME}}"

excluded=$(mktemp)
trap 'rm -f "${excluded}"' EXIT
for f in ${EXCLUDE_FILES[@]+"${EXCLUDE_FILES[@]}"}; do
  sed -n 's/^  \([^ ].*\):$/\1/p' "${f}"
done > "${excluded}"

count=0
skipped=0
repos=()
while IFS= read -r -d '' repo_dir; do
  rel_path="${repo_dir#"${garden_root}/"}"

  if ! git -C "${repo_dir}" remote get-url origin &> /dev/null; then
    echo "⚠️  Skipping ${rel_path}: No origin remote configured"
    ((skipped++))
    continue
  fi

  if grep -qxF -- "${rel_path}" "${excluded}"; then
    echo "↷  Skipping ${rel_path}: declared in an included garden file"
    ((skipped++))
    continue
  fi

  echo "✓ Found ${rel_path}"
  repos+=("${repo_dir}")
  ((count++))
done < <(find "${DEV_DIR}" -mindepth 2 -maxdepth 4 -type d -name ".git" -exec dirname {} \; -prune | tr '\n' '\0')

if [[ ${count} -gt 0 ]]; then
  echo
  echo "Planting ${count} repositories..."
  garden -c "${GARDEN_FILE}" plant -o "${GARDEN_FILE}" --sort "${repos[@]}" > /dev/null 2>&1
fi

echo
echo "Done: ${count} planted, ${skipped} skipped."
