#!/usr/bin/env bash
# Run from any directory, with the root of the pinned anthropics/rattle checkout.
set -euo pipefail

usage() {
    echo "Usage: $0 /path/to/anthropics/rattle [--shard I/N]" >&2
    exit 2
}

# Every shard checks the complete original and restored program.
# The default runs every mutation. Shard indices start at one.
shard=1
shards=1
total=102
if (( $# == 3 )) && [[ $2 == --shard && $3 =~ ^([1-9][0-9]{0,2})/([1-9][0-9]{0,2})$ ]]; then
    shard=${BASH_REMATCH[1]}
    shards=${BASH_REMATCH[2]}
    (( shard <= shards && shards <= total )) || usage
elif (( $# != 1 )); then
    usage
fi
number=0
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

# Resolve each library inside this run's disposable Bazel package. Keep
# concurrent shards independent even in a single upstream checkout.
fetch_library() {
    local lib=$1 rev=$2
    local checkout="$package/deps/$lib"
    git init -q "$checkout"
    git -C "$checkout" fetch -q --depth=1 "https://github.com/PeaBrane/antt-$lib.git" "$rev"
    git -C "$checkout" checkout -q --detach FETCH_HEAD
    [[ $(git -C "$checkout" rev-parse HEAD) == "$rev" ]] || exit 1
    echo "Using antt-$lib $rev"
}
fetch_library algorithms ff40853ebd02b951b1617f019ae90acf2bb0b366
fetch_library traversal e5db2961afc6a1015cfbce545ab0b5f71bc3ee71
fetch_library numerics 839d94f8278a719d8530728d326f4c45b42e13bd
fetch_library probability 883a2930774f9a3db8743cde54d6f7af8008ad1a
sed "s|//pilot/|//$name/deps/|g" "$source_dir/BUILD.bazel" > "$package/BUILD.bazel"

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
    number=$((number + 1))
    if (( (number - 1) % shards + 1 != shard )); then
        return 0
    fi
    local label=$1 function_name=$2 goal=$3 edit=$4 module=${5:-main}
    local original="$package/backup" mutated="$package/src/$module.rt"
    local log="$package/rejection.log"
    cp "$mutated" "$original"
    sed "$edit" "$original" > "$mutated"
    if cmp -s "$original" "$mutated"; then
        echo "Mutation did not apply: $label" >&2
        exit 1
    fi
    local status=0
    build > "$log" 2>&1 || status=$?
    if (( status == 0 )); then
        echo "Unexpectedly verified: $label" >&2
        exit 1
    fi
    if (( status != 1 )) || ! awk -v fn="$function_name" -v goal="$goal" '
        /^error:/ { here = index($0, "error: `" fn "` has goals") == 1 }
        here && $1 == "goal" && $2 == goal "," { found = 1 }
        /^found [1-9][0-9]* errors?$/ && found { complete = 1 }
        END { exit !complete }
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
    's/if i % cols + 1 == cols { 10000 } else { i + 1 }/i + 1/' grid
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
reject change-depth depth-visit returns-clause-computed_depth \
    's|^            if a > b { a + 1 } else { b + 1 }$|            if a < b { a + 1 } else { b + 1 }|' depth
reject change-good good-classify returns-clause-decision \
    's|^    if x >= high { (x, 1) } else { (high, 0) }$|    if x > high { (x, 1) } else { (high, 0) }|' good
reject change-zigzag zigzag-visit returns-clause-left \
    's|^            let left = a\.1 + 1;$|            let left = a.0 + 1;|' zigzag
reject change-kth kth-find_kth_largest returns-clause-rank \
    's|^    let index = xs\.len() - k;$|    let index = k - 1;|' kth
reject change-infinite infinite-impl-SmallestInfiniteSet-add_back returns-clause-ready \
    's|^            if x <= self\.cursor {$|            if x < self.cursor {|' infinite
reject change-bst bst-search_bst returns-clause-subtree \
    's|^                search_bst(left, key)$|                search_bst(right, key)|' bst
reject change-delete delete-delete_node returns-clause-removal \
    's|^                join(\*l, \*r)$|                join(*r, *l)|' delete
reject change-bits bits-count_bits returns-clause-table \
    's|^    while i <= n as usize {$|    while i < n as usize {|' bits
reject change-single single-single_number returns-clause-answer \
    's|^    acc$|    acc \& i32::MAX|' single
reject change-flips flips-min_flips returns-clause-optimum \
    's|^    let twice = (a & b) & mismatch;$|    let twice = (a \| b) \& mismatch;|' flips
reject change-stars stars-remove_stars returns-clause-reachable \
    's|^    stack$|    stack.reverse(); stack|' stars
reject change-asteroids asteroids-asteroid_collision returns-clause-reachable \
    's|^    stack$|    stack.truncate(1); stack|' asteroids
reject change-merge merge-merge_alternately loop-x-init \
    's|^    let mut j = 0;$|    let mut j = 1;|' merge
reject change-reverse-vowels reverse_vowels-is_vowel returns-clause-ascii \
    's|^    is_lower_vowel(x) \|\| x == 65 \|\| x == 69 \|\| x == 73 \|\| x == 79 \|\| x == 85$|    is_lower_vowel(x) \|\| x == 65 \|\| x == 69 \|\| x == 73 \|\| x == 79 \|\| x == 89|' reverse_vowels
reject change-words words-append_word loop-c-init \
    's|^        out\.push(32);$|        out.push(9);|' words
reject change-division division-turn returns-clause-orientation \
    's|^        (e\.0, e\.3, e\.2)$|        (e.0, e.2, e.3)|' division
reject change-average average-find_max_average returns-clause-optimum \
    's|^    (best, k)$|    (sum, k)|' average
reject change-vowels vowels-vowel returns-then-not-is_lower_vowel \
    's|^    if crate::reverse_vowels::is_lower_vowel(c) {$|    if !crate::reverse_vowels::is_lower_vowel(c) {|' vowels
reject change-deletion deletion-longest_subarray returns-clause-optimum \
    's|^    width - 1$|    width|' deletion
reject change-tribonacci tribonacci-tribonacci loop-i-init \
    's|^    let mut b = 1u64;$|    let mut b = 0u64;|' tribonacci
reject change-paths paths-count returns-clause-paths \
    's|^    while i < steps {$|    while i + 1 < steps {|' paths
reject change-tiling tiling-num_tilings returns-clause-count \
    's|^    a$|    b|' tiling
reject change-gcd gcd-tiles returns-then-xs-block-clause-no \
    's|^        if xs\[i\] != block\[i % block\.len()\] {$|        if xs[i] != block[0] {|' gcd
reject change-products products-product_except_self loop-j-init \
    's|^    let mut right = 1i32;$|    let mut right = 0i32;|' products
reject change-middle middle-split_middle returns-clause-halves \
    's|^    for i in 0\.\.n / 2 {$|    for i in 0..(n + 1) / 2 {|' middle
reject change-odd-even odd_even-odd_even_list pairs-preserved \
    's|^                        evens = Chain::Link(y, tail);$|                        evens = Chain::Link(x, tail);|' odd_even
reject change-twin twin-larger returns-clause-maximum \
    's|^    if score >= best { score } else { best }$|    if score <= best { score } else { best }|' twin
reject change-trie trie-search returns \
    's|^    query(&t\.root, word, true)$|    query(\&t.root, word, false)|' trie
reject change-suggestions suggestions-suggested_products returns-clause-sorted \
    's|^    products\.sort_unstable();$|    products.reverse();|' suggestions
reject change-recent recent-impl-RecentCounter-ping returns-clause-window \
    's|^        record(&mut self\.times, t)$|        record(\&mut self.times, t / 1000)|' recent
reject change-senate senate-seats returns-clause-schedule \
    's|^    (r, d)$|    (d, r)|' senate
reject change-compress compress-end_of_run loop-j-preserved \
    's|^    while j < xs\.len() && xs\[j\] == xs\[i\] {$|    while j < xs.len() \&\& xs[j] != xs[i] {|' compress
reject change-decode decode-advance returns-then-x-le57-clause-step \
    's|^        let mut next = n \* 10 + (x - b'\''0'\'') as usize;$|        let mut next = n * 9 + (x - b'\''0'\'') as usize;|' decode
reject change-leaves leaves-leaf_similar returns-clause-equal \
    's|^    collect(b, &mut right);$|    collect(a, \&mut right);|' leaves
reject change-pathsum pathsum-visit returns-clause-restore \
    's|^                m\.insert(s, copies);$|                m.insert(s, 0);|' pathsum
reject change-ancestor ancestor-lowest_common_ancestor returns-clause-found \
    's|^    if a && b { Some(x) } else { None }$|    if a \|\| b { Some(x) } else { None }|' ancestor
reject change-right right-right_side_view returns-clause-visible \
    's|^    collect(t, false)$|    collect(t, true)|' right
reject change-level level-winner loop-i-preserved \
    's|^        if xs\[i\] > xs\[p\] {$|        if xs[i] >= xs[p] {|' level
reject change-edit edit-cost returns-clause-step \
    's|^    let paired = if x == y { diag } else { diag + 1 };$|    let paired = if x != y { diag } else { diag + 1 };|' edit
reject change-maze maze-nearest_exit returns-clause-nearest \
    's|^    if best == 0 { None } else { Some(best - 1) }$|    if best == 0 { None } else { Some(best) }|' maze
reject change-maze-again maze-nearest_exit returns-clause-impossible \
    's|^    if best == 0 { None } else { Some(best - 1) }$|    if best <= 2 { None } else { Some(best - 1) }|' maze
reject change-candies candies-reaches returns-clause-threshold \
    's|^    count as u64 + extra as u64 >= best as u64$|    count as u64 + extra as u64 > best as u64|' candies
reject change-flowers flowers-clear returns-clause-safe \
    's|^    !bed\[i\] && (i == 0 \|\| !bed\[i - 1\]) && (i + 1 == bed\.len() \|\| !bed\[i + 1\])$|    !bed[i] \&\& (i == 0 \|\| !bed[i - 1])|' flowers
reject change-equal equal-read_line loop-k-preserved \
    's|^        let offset = if column { k \* n + index } else { index \* n + k };$|        let offset = index * n + k;|' equal
reject change-provinces provinces-join loop-k-preserved \
    's|^            labels\[k\] = lo;$|            labels[k] = hi;|' provinces
reject change-routes routes-outward returns \
    's|^    if flag != 0 { 1 } else { 0 }$|    if flag == 0 { 1 } else { 0 }|' routes
reject change-arrows arrows-needs_shot returns-clause-fire \
    's|^    x\.0 <= x\.1 && (shots == 0 \|\| last < x\.0)$|    x.0 <= x.1 \&\& (shots == 0 \|\| last <= x.0)|' arrows
reject change-spells spells-count_pairs loop-lo-init \
    's|^    let mut lo = 0;$|    let mut lo = 1;|' spells
reject omit-query-count guess-guess_number returns-clause-charged \
    's|^    (lo, calls)$|    (lo, 0)|' guess
reject change-guess guess-guess_number returns-clause-logarithmic \
    's|^    (lo, calls)$|    (lo, calls + 1)|' guess
reject change-score score-product returns \
    's|^    a \* b as u128$|    a + b as u128|' score
reject change-hire hire-priority returns \
    's|^    (u32::MAX - price) as u64 \* 4294967296 + (4294967295 - i as u64)$|    (u32::MAX - price) as u64 * 4294967296 + (i as u64)|' hire
reject change-letters letters-keypad returns-clause-letters \
    's|^    if d == 55 \|\| d == 57 {$|    if d == 55 {|' letters
reject change-combinations combinations-visit prove \
    's|^        let balance = n - d as usize;$|        let balance = n;|' combinations
reject change-difference difference-find_difference returns-clause-left \
    's|^    (outside(&ka, &b), outside(&kb, &a))$|    (outside(\&ka, \&a), outside(\&kb, \&a))|' difference
reject change-unique unique-unique_occurrences returns-in-Some-clause-yes \
    's|^            return false;$|            return true;|' unique
reject change-close close-same_bag returns-clause-yes \
    's|^    agree(&ka, &a, &b) && agree(&kb, &b, &a)$|    agree(\&ka, \&a, \&b) \|\| agree(\&kb, \&b, \&a)|' close
reject change-span span-impl-StockSpanner-next returns-clause-maximum \
    's|^        n + 1 - start$|        n - start|' span
reject nonstrict-cut weighted-pick_index loop-lo-preserved \
    's/if cut <= ticket {/if cut < ticket {/' weighted
reject lose-weight-total weighted-prepare returns-clause-total \
    's/^    (cuts, total)$/    (cuts, 0u128)/' weighted
reject islands-not-flat islands-partition loop-j-preserved \
    's|parent\[j\] = parent\[p\];|parent[j] = p;|' islands
reject islands-bad-split islands-root loop-i-preserved \
    's|parent\[i\] = parent\[p\];|parent[i] = 0;|' islands
reject islands-extra islands-num_islands returns-clause-count \
    's|^    count$|    count + 1|' islands
reject change-ordered ordered-impl-OrderedStream-insert returns-clause-arrival \
    's#^            self\.slots\[id - 1\] = value;$#            self.slots[id - 1] = value | 1;#' ordered
reject allocator-failed-write allocator-impl-Allocator-allocate returns-in-None-clause-failure \
    's/None => return None,/None => { self.cells = Vec::zeroed(self.cells.len()); return None; }/' allocator
reject allocator-keep-owner allocator-release loop-i-preserved \
    's/cells\[i\] = 0;/cells[i] = id;/' allocator
reject allocator-later-fit allocator-locate returns-then-cells-eq0-clause-first \
    's/return Some(start);/if size == 1 \&\& i + 1 < cells.len() \&\& cells[i + 1] == 0 { return Some(i + 1); } return Some(start);/' allocator
reject allocator-wrong-count allocator-impl-Allocator-free_memory returns-clause-freed \
    's/^        release(\&mut self.cells, id)$/        release(\&mut self.cells, id); 0/' allocator
reject stuck-column rectangles-decode returns-clause-point \
    's/(r.0 as i64 + dx as i64) as i32/r.0/' rectangles
reject omit-endpoint rectangles-extent returns-clause-size \
    's/hi as i64 - lo as i64 + 1/hi as i64 - lo as i64/' rectangles
reject wrong-cut rectangles-left returns-clause-start \
    's/cuts\[i - 1\]/cuts[i]/' rectangles
reject extra-ticket randten-roll returns-clause-ticket \
    's/if rank < 40/if rank < 41/' randten
reject crossing-early crossing-latest_day_to_cross returns-clause-optimum \
    's/^    lo$/    0/' crossing
reject crossing-miss crossing-can_cross returns-then-deref-cols-clause-absent \
    's/return true;/return false;/' crossing
reject crossing-false-positive crossing-can_cross returns-clause-found \
    's/^    false$/    true/' crossing
reject servers-index servers-pack returns \
    's/+ (4294967295 - i as u128)/+ i as u128/' servers
reject large-duplicate large-credit returns-clause-once \
    's/ || r == c { 0 }/ { 0 }/' large
reject large-water large-pick returns-clause-pick \
    's/if grid\[y\] == 1/if grid[y] == 0/' large
reject change-lru lru-impl-LruCache-get returns-clause-read \
    '/^        if code > 0 {$/,/^        }$/d' lru
reject ignore-lru-update lru-impl-LruCache-put returns-clause-written \
    's|^        self.write(k, v + 1);$|        if self.codes[k] == 0 { self.write(k, v + 1); }|' lru
reject islands-one-way islands-connected_after returns-clause-complete \
    's/ || (from == right.*$//' islands
if (( number != total )); then
    echo "Expected $total mutations, found $number" >&2
    exit 1
fi
positive
