# Rattle LeetCode

Ten optimized algorithms with [Rattle](https://github.com/anthropics/rattle) implementations and AnTT proofs. Nine are on [LeetCode 75](https://leetcode.com/studyplan/leetcode-75/). Start with the extra problem, Two Sum. The interesting question is what the program can promise when the hash lookup **misses**.

| Exercise | Algorithm | Checked result | Proof |
|---|---|---|---|
| [1 · Two Sum](src/main.rt#L15) | One pass with a hash map | A valid pair with the earliest second index, or no pair exists | [Seen and NoPair](proofs/Invariants.antt#L28) |
| [283 · Move Zeroes](src/main.rt#L59) | Stable in-place compaction | Correct order and the minimum number of single-cell writes for this input | [Frontier](proofs/Invariants.antt#L36) · [lower bound](proofs/Lib.antt#L77) |
| [11 · Container With Most Water](src/main.rt#L85) | Two shrinking endpoints | Global optimum over all pairs, with max(0, n − 1) candidate evaluations | [Discarded pairs](proofs/Invariants.antt#L54) · [dominance](proofs/Lib.antt#L84) |
| [334 · Increasing Triplet](src/main.rt#L116) | Two minimum tails | Three strictly increasing indices and values, or no such triple exists | [Independent witnesses](proofs/Invariants.antt#L64) |
| [724 · Find Pivot Index](src/pivot.rt) | Two passes with signed prefix sums | The first balanced index, or none exists | [Prefix sums](specs/Pivot.antt) · [invariant](proofs/Invariants.antt#L72) |
| [198 · House Robber](src/rob.rt) | Two rolling totals | An attainable maximum over every legal selection of houses | [Selections](specs/Rob.antt) · [invariant](proofs/Invariants.antt#L82) |
| [1004 · Max Consecutive Ones III](src/window.rt) | One shrink per step at most | A feasible interval and an upper bound on all feasible widths | [Exclusions](specs/Window.antt) · [invariant](proofs/Invariants.antt#L90) |
| [739 · Daily Temperatures](src/daily.rt) | Monotone stack | First strictly warmer day for every index, or zero delay if absent. At most n pops | [Pending days](specs/Daily.antt) · [invariant](proofs/Invariants.antt#L96) |
| [1679 · Max Number of K-Sum Pairs](src/pairs.rt) | Complement counts in a hash map | Maximum number of pairs without reusing occurrences | [Multiplicities](specs/Pairs.antt) · [invariant](proofs/Invariants.antt#L106) |
| [994 · Rotting Oranges](src/grid.rt) | Multi-source BFS | Earliest minute all fresh cells are reached, or no such minute exists | [Walks](specs/Grid.antt) · [invariant](proofs/Invariants.antt#L111) |

The [study guide and priority queue](QUEUE.md) link to the original problems and suggest one counterexample to try per proof.

## Read a proof

Read the function's `ensures` clauses first, then the [mathematical definitions](specs/Lib.antt), [loop invariants](proofs/Invariants.antt) and [supporting lemmas](proofs/Lib.antt). Rattle generates the proof obligations from the program. The default tactic discharges many of them directly.

### Two Sum

[LeetCode](https://leetcode.com/problems/two-sum/) promises exactly one solution. Here the input can have none or many. Before reading position j, every entry in `seen` points to an earlier occurrence, every missing key is absent from the prefix, and the prefix contains no solution.

A miss therefore rules out every pair ending at j. A hit returns an earlier index because insertion comes second. On `[3, 3]` with target 6 this gives `(0, 1)`. On `[3]` it gives `None`. Subtraction widens to `i64` first. The expected linear running time assumes constant expected cost per map operation. The same assumption applies to K-Sum Pairs. The proofs make no probabilistic claims about hashing.

### Move Zeroes

Consider `[0, 1, 1]` → `[1, 1, 0]`. The middle cell is already correct. Writing it again would preserve the result but lose optimality.

The [specification](specs/Lib.antt#L42) places each nonzero at the number of nonzeros preceding it and fills the remaining suffix with zeroes. The algorithm finalizes each destination once, skipping equal values. Its counter equals the input/output Hamming distance. The [Writes relation](specs/Lib.antt#L57) permits arbitrary sequences of in-bounds cell stores, including rewrites. The [attainable clause](src/main.rt#L62) constructs a witness for a sequence of exactly the reported length. By induction, a sequence of w stores can create at most w mismatches with the original array. This proves the lower bound for reaching the same output.

### Container With Most Water

The result must bound the area of **every** pair and be no greater than **any** such bound. This definition also gives zero for empty and singleton inputs. When the left endpoint is shorter, every narrower pair using it has no greater area than the current pair. The right case is symmetric. Each iteration discards one endpoint while preserving the bound on all discarded pairs. Areas use `u128` for `u32` heights and 64-bit indices.

### Increasing Triplet

A boolean can hide a bad witness. In `[2, 3, 1, 4]`, the new minimum 1 comes after 3. Returning its index with the old pair's end would put the indices out of order. The implementation saves the original start of the best pair separately and returns `(0, 1, 3)`.

### Find Pivot Index and House Robber

At index j the pivot test compares the prefix before j with the total minus the prefix through j. Both passes use `i128` for sums of `i32` values. On `[0, 0]` both indices work, so the first answer clause matters.

In House Robber, begin with [Picks](specs/Rob.antt), a description of arbitrary nonadjacent selections. The proof splits any competitor according to whether it chooses the last house. Choosing it leaves the shorter prefix available. Skipping it leaves the longer one. The proof also constructs a legal selection achieving the reported sum, even though the program stores only two running optima.

### Max Consecutive Ones III

The function returns a start and a width. For `[1, 1, 0]` with no flips, moving the left edge once leaves `[1, 0]`. Its width is optimal but the interval is infeasible. Save the start when the width grows, and the answer still points to `[1, 1]`. The proof excludes every earlier start for the current right endpoint. The previous optimum handles intervals ending earlier.

### Daily Temperatures

On `[70, 70, 71]`, both 70s must wait for day 2. The result is `[2, 1, 0]`. Before each new day, unresolved indices are on the stack in increasing index order and decreasing or equal temperature order. Every removed day has its first warmer successor. The invariant charges each one-element truncation against a previous push using `stack.len() + pops == i`.

### K-Sum Pairs

The proof records each pair by one value x, with its partner determined by k − x. Each value's total use must fit the input multiplicity. That accounts for distinct occurrences even when the values coincide. For `[3, 3, 3]` with k = 6, each pair spends two copies of 3. One leftover cannot fund another pair. The [upper bound](specs/Pairs.antt) removes one selected pair of the same kind for each pair in an arbitrary competing solution.

### Rotting Oranges

Pass a row-major slice of at most 100 cells and a width from 1 to 100. A 2 is a source, a 1 is fresh, and other cells block propagation. A partial last row is allowed. Labels store one plus the arrival time, leaving zero for unseen cells. Each positive label has a path from a source. Scanning all four directions from each queued cell gives the converse bound by induction on paths. Thus `Some(0)` includes the case of no fresh oranges, and `None` means some fresh orange is unreachable.

## Reproduce

Use x86-64 Linux with AVX2 and Bazel 9.3.1. Follow the [upstream build prerequisites](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/README.md#building-from-source). From this repository, prepare a separate upstream checkout once.

```bash
git clone https://github.com/anthropics/rattle.git ../rattle
git -C ../rattle checkout --detach 3237c1496bb7566637d2bacf51c67d8c984d4e56
(cd ../rattle/antt && rustup target add x86_64-unknown-linux-musl)
(cd ../rattle/rattle && ./bootstrap.sh)
./verify.sh ../rattle
```

If you already have that revision with a trusted compiler at `rattle/build/rattle`, only the last command is needed. The initial checks used a [prebuilt compiler](https://github.com/CS21B043/rattle-bench/releases/tag/rattle-3237c1496) with SHA-256 `f33002fbf311d44a0c1d4df229dbcbed5bdb06e401a992fb12f615fdc35747e0`. The script explicitly selects `//:bootstrapped` and prints the digest of `build/rattle`.

[verify.sh](verify.sh) creates a temporary Bazel package in the upstream workspace and cleans it on exit. It builds the checked target, compares the executable to its verdict byte for byte and runs the [independent oracles](src/checks.rt). A passing run makes 7,007 comparisons.

| Inputs | Checks |
|---|---:|
| 364 ternary arrays of length 0–5. Five targets each for Two Sum and K-Sum Pairs, plus Move Zeroes, Container, Triplet, Pivot, House Robber and Daily Temperatures | 5,824 |
| 63 binary arrays of length 0–5 with flip budgets 0–6 | 441 |
| Every 2×3 board over {0, 1, 2}, simulated in synchronous rounds with explicit neighborhoods | 729 |
| Extra cases including integer limits, stale witnesses and a 100-cell grid | 13 |

Signed inputs use {−1, 0, 1}, targets range from −2 to 2, and nonnegative inputs use {0, 1, 2}. The small oracles deliberately use different algorithms. For instance, House Robber checks subset masks and K-Sum Pairs enumerates disjoint index pairs.

Eleven negative checks each change one implementation and require a diagnostic for the expected function and proof goal. These include mistaking equal temperatures for a warmer day, losing duplicate counts and letting a grid edge wrap to the next row. The script restores each file and reruns the original checked program at the end.

## Scope

All ten algorithms are `#[total]` under [Rattle's assumptions](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/docs/THREAT_MODEL.md). The checked cost claims concern explicit counters. The link from each counter to its source operation is visible in [place](src/main.rt#L38), [max_area](src/main.rt#L85) and [daily_temperatures](src/daily.rt). Audit that link when changing the code. The checker does not count hardware stores, cache misses or CPU cycles. No new axioms or unproved modules are enabled in the [build rule](BUILD.bazel).
