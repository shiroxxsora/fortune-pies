#!/usr/bin/env bash
set -euo pipefail

mode=${1:-}
case "$mode" in
  fmt | chk) ;;
  *)
    printf 'Usage: %s {fmt|chk}\n' "$0" >&2
    exit 2
    ;;
esac

cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.."

collect_files() {
  local file
  git ls-files -z --deduplicate --cached --others --exclude-standard -- "$@" |
    while IFS= read -r -d '' file; do
      if [[ -f $file ]]; then
        printf '%s\0' "./$file"
      fi
    done
}

md_options=(--wrap 88)
sh_options=(-ln bash -i 2 -ci)
mapfile -d '' -t md_files < <(collect_files '*.md' '*.markdown')
mapfile -d '' -t sh_files < <(collect_files '*.sh' '*.bash' '.envrc')

if [[ $mode == fmt ]]; then
  if (("${#md_files[@]}")); then
    mdformat "${md_options[@]}" "${md_files[@]}"
  fi
  if (("${#sh_files[@]}")); then
    shfmt "${sh_options[@]}" -w "${sh_files[@]}"
  fi
  cargo fmt --all
else
  if (("${#md_files[@]}")); then
    mdformat "${md_options[@]}" --check "${md_files[@]}"
  fi
  if (("${#sh_files[@]}")); then
    shfmt "${sh_options[@]}" -d "${sh_files[@]}"
    shellcheck -s bash "${sh_files[@]}"
  fi
  cargo fmt --all --check
  cargo clippy --locked --workspace --all-targets --all-features -- -D warnings
fi
