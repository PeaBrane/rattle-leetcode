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
    local label=$1 function_name=$2 goal=$3 edit=$4 module=${5:-main}
    local original="$package/backup" mutated="$package/src/$module.rt"
    local log="$package/rejection.log"
    cp "$mutated" "$original"
    sed "$edit" "$original" > "$mutated"
    if cmp -s "$original" "$mutated"; then
        echo "Mutation did not apply: $label" >&2
        exit 1
    fi
    if build > "$log" 2>&1; then
        echo "Unexpectedly verified: $label" >&2
        exit 1
    fi
    if ! awk -v fn="$function_name" -v goal="$goal" '
        /^error:/ { here = index($0, "error: `" fn "` has goals") == 1 }
        here && $1 == "goal" && $2 == goal "," { found = 1 }
        END { exit !found }
    ' "$log"; then
        cat "$log" >&2
        echo "Unexpected failure for $label" >&2
        exit 1
    fi
    cp "$original" "$mutated"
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
reject skip-pivot pivot-pivot_index returns-then-left-total-clause-absent \
    's/return Some(j);/return None;/' pivot
reject shorter-prefix rob-rob returns-clause-optimum \
    's/^    best$/    prev/' rob
reject shifted-witness window-longest_ones returns-clause-attained \
    's/(witness, right - left)/(left, right - left)/' window
reject equal-temperature daily-daily_temperatures settle-preserved \
    's/if ts\[j\] >= ts\[i\]/if ts[j] > ts[i]/' daily
reject lose-count pairs-count returns \
    's/Some(\&n) => n,/Some(\&n) => 1,/' pairs
reject wrap-row grid-neighbor returns \
    's/if i % cols + 1 == cols { 100 } else { i + 1 }/i + 1/' grid
reject lose-summit altitude-highest returns-clause-first \
    's|(best as u128, point)|(best as u128, 0)|' altitude
reject wrong-slope peak-find_peak_element loop-lo-preserved \
    's|if xs\[mid\] < xs\[mid + 1\] {|if xs[mid] > xs[mid + 1] {|' peak
reject round-down koko-hours_needed loop-i-preserved \
    's|(piles\[i\] as u64 + rate as u64 - 1)|(piles[i] as u64)|' koko
reject short-climb stairs-min_cost_climbing_stairs returns-clause-optimum \
    's|^    here$|    prev|' stairs
reject extra-fee stock-max_profit returns-clause-optimum \
    's|^    cash$|    if cash > fee as u128 { cash - fee as u128 } else { 0 }|' stock
reject require-empty-suffix subseq-is_subsequence returns-clause-miss \
    's|^    i == xs\.len()$|    i == xs.len() \&\& j == ys.len()|' subseq
reject shorten-match lcs-longest_common_subsequence returns-clause-optimum \
    's|^    left$|    if left > 0 { left - 1 } else { 0 }|' lcs
reject revisit-room rooms-can_visit_all_rooms loop-d-init \
    's|let i = q\[c\];|let i = q[c / 2];|' rooms
reject drop-prefix reverse-reverse_list turn-preserved \
    's|head = replace(&mut \*next, out);|head = replace(\&mut *next, Chain::End);|' reverse
reject touching-intervals intervals-compatible returns-clause-complete \
    's|time <= x\.0 && x\.0 < x\.1|time < x.0 \&\& x.0 < x.1|' intervals
positive
