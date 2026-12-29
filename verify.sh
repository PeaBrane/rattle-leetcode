#!/usr/bin/env bash
# Run from any directory, with the root of the pinned anthropics/rattle checkout.
set -euo pipefail

if (( $# != 1 )); then
    echo "Usage: $0 /path/to/anthropics/rattle" >&2
    exit 2
fi
revision=3237c1496bb7566637d2bacf51c67d8c984d4e56
source_dir=$(cd "$(dirname "$0")" && pwd -P)
upstream=$(cd "$1" && pwd -P)
if [[ $(git -C "$upstream" rev-parse HEAD) != "$revision" ]]; then
    echo "Expected anthropics/rattle at $revision" >&2
    exit 2
fi
git -C "$upstream" diff --quiet HEAD -- || {
    echo "Use a clean Rattle checkout" >&2
    exit 2
}
cd "$upstream/rattle"
if [[ ! -x build/rattle ]]; then
    echo "Build the Rattle compiler first (see README.md)" >&2
    exit 2
fi
sha256sum build/rattle
package=$(mktemp -d "$PWD/lc_check_XXXXXXXX")
trap 'rm -rf -- "$package"' EXIT
name=${package##*/}
cp -R "$source_dir"/{BUILD.bazel,src,specs,proofs} "$package/"

build() {
    bazel build --//bazel:rattle=//:bootstrapped --nokeep_going --noshow_progress --color=no \
        --remote_download_regex='.*\.verdict$' "//$name:exercises"
}

positive() {
    build
    local exe="bazel-bin/$name/exercises"
    cmp "$exe.verdict" "$exe"
    "$exe"
    echo "PASS  checked executable matches verdict and all runtime oracles passed"
}

# Start each mutation from the original. A toolchain failure is never a passing test.
reject() {
    local label=$1 function_name=$2 goal=$3 edit=$4
    local log="$package/rejection.log"
    sed "$edit" "$source_dir/src/main.rt" > "$package/src/main.rt"
    if cmp -s "$source_dir/src/main.rt" "$package/src/main.rt"; then
        echo "Mutation did not apply: $label" >&2
        exit 1
    fi
    if build > "$log" 2>&1; then
        echo "Unexpectedly verified: $label" >&2
        exit 1
    fi
    if ! grep -Fq "error: \`$function_name\` has goals" "$log" ||
       ! grep -Fq "goal $goal," "$log"; then
        cat "$log" >&2
        echo "Unexpected failure for $label" >&2
        exit 1
    fi
    echo "PASS  rejected $label at $function_name / $goal"
}

positive
reject self-pair two_sum returns-in-Some-clause-hit \
    's/return Some((i, j));/return Some((j, j));/'
reject false-miss two_sum returns-in-Some-clause-miss \
    's/return Some((i, j));/return None;/'
reject redundant-store place returns-clause-count \
    '/^    if xs\[j\] == x {$/,/^    }$/d'
reject taller-endpoint max_area loop-left-preserved \
    's/^        if a <= b {$/        if a > b {/'
reject stale-witness triplet returns-else-x-xs-clause-hit \
    's/return Some((anchor, hi, k));/return Some((low, hi, k));/'
cp "$source_dir/src/main.rt" "$package/src/main.rt"
positive
