#!/usr/bin/env bash
# Stands in for bash when PR_CATCHUP_TEST_BASH names it: kcov runs each script and
# adds the lines of scripts/ that ran to coverage/.
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
kcov=(kcov --include-path="$root/scripts" "$root/coverage")

if [[ ${1-} != -c ]]; then
  exec "${kcov[@]}" "$@"
fi

# kcov runs a script file, not a -c string.
inline="$(mktemp -d)"
trap 'rm -rf -- "$inline"' EXIT
printf '#!/usr/bin/env bash\n%s\n' "$2" > "$inline/inline.sh"
shift 2
# bash -c reads the argument after the string as $0, which a script file cannot set.
if (($# > 0)); then shift; fi
"${kcov[@]}" "$inline/inline.sh" "$@"
