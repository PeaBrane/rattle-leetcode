# Rattle LeetCode

All **75 problems** in the [LeetCode 75 study plan](https://leetcode.com/studyplan/leetcode-75/), plus Two Sum and [ten exercises for simulation and serving](TRANSFER.md). Each exercise has a [Rattle](https://github.com/anthropics/rattle) implementation, a contract checked with AnTT, an independent runtime check and at least one deliberate change that must fail at a named proof goal.

**[Browse all 75 by topic](STUDY.md)** · **[Choose a study route](QUEUE.md)** · **[Reuse a proof](PROOFS.md)** · **[Reproduce the checks](#reproduce)**

## Where to start

Start with [Two Sum](src/main.rt#L169). A hash table hit is enough to produce an answer. What must the table tell us when the lookup misses? [Read the proof idea](#two-sum), then try the same question for [path sums on a tree](src/pathsum.rt), where an entry must disappear when the search returns from a branch.

| If you want to prove… | Start here | Then try |
|---|---|---|
| No answer was overlooked | [Two Sum](#two-sum) | [Keys and Rooms](src/rooms.rt) |
| The answer is attainable and best possible | [House Robber](specs/Rob.antt) | [Maximum Subsequence Score](specs/Score.antt) |
| A greedy choice is safe | [Intervals](specs/Intervals.antt) | [Arrows](specs/Arrows.antt) |
| An update keeps a data structure valid | [Reverse Linked List](src/reverse.rt) | [BST Deletion](src/delete.rt) |
| A cost bound holds across many updates | [Daily Temperatures](#daily-temperatures) | [Online Stock Span](src/span.rt) |

## Twenty foundation exercises

These examples introduce the proof patterns used in the [full collection](STUDY.md). The proofs cover the contracts in the linked source. Domain details and the difference between a result guarantee and a cost claim are in [Scope](#scope).

| Exercise | Algorithm | Checked result | Proof |
|---|---|---|---|
| [1 · Two Sum](src/main.rt#L169) | One pass with a hash map | A valid pair with the earliest second index, or no pair exists | [Seen and NoPair](proofs/Invariants.antt#L112) |
| [283 · Move Zeroes](src/main.rt#L213) | Stable in-place compaction | Correct order and the minimum number of single-cell writes for this input | [Frontier](proofs/Invariants.antt#L120) · [lower bound](proofs/Move.antt#L60) |
| [11 · Container With Most Water](src/main.rt#L239) | Two shrinking endpoints | Global optimum over all pairs, with max(0, n − 1) candidate evaluations | [Discarded pairs](proofs/Invariants.antt#L138) · [dominance](proofs/Container.antt#L7) |
| [334 · Increasing Triplet](src/main.rt#L270) | Two minimum tails | Three strictly increasing indices and values, or no such triple exists | [Independent witnesses](proofs/Invariants.antt#L148) |
| [724 · Find Pivot Index](src/pivot.rt) | Two passes with signed prefix sums | The first balanced index, or none exists | [Prefix sums](specs/Pivot.antt) · [invariant](proofs/Invariants.antt#L163) |
| [198 · House Robber](src/rob.rt) | Two rolling totals | An attainable maximum over every legal selection of houses | [Selections](specs/Rob.antt) · [invariant](proofs/Invariants.antt#L173) |
| [1004 · Max Consecutive Ones III](src/window.rt) | One shrink per step at most | A feasible interval and an upper bound on all feasible widths | [Exclusions](specs/Window.antt) · [invariant](proofs/Invariants.antt#L181) |
| [739 · Daily Temperatures](src/daily.rt) | Monotone stack | First strictly warmer day for every index, or zero delay if absent. At most n pops | [Pending days](specs/Daily.antt) · [invariant](proofs/Invariants.antt#L187) |
| [1679 · Max Number of K-Sum Pairs](src/pairs.rt) | Complement counts in a hash map | Maximum number of pairs without reusing occurrences | [Multiplicities](specs/Pairs.antt) · [invariant](proofs/Invariants.antt#L197) |
| [994 · Rotting Oranges](src/grid.rt) | Multi-source BFS | Earliest minute all fresh cells are reached, or no such minute exists | [Walks](specs/Grid.antt) · [invariant](proofs/Invariants/MazeLoops.antt#L24) |
| [1732 · Find the Highest Altitude](src/altitude.rt) | Signed prefix scan | Highest altitude and earliest point, including the starting zero | [Summit](specs/Altitude.antt) |
| [162 · Find Peak Element](src/peak.rt) | Binary search on slopes | A strict local peak for a nonempty array with unequal neighbors | [Inward slopes](specs/Peak.antt) |
| [875 · Koko Eating Bananas](src/koko.rt) | Binary search on rate | Minimum positive speed over legal allocations of hours | [Schedules](specs/Koko.antt) |
| [746 · Min Cost Climbing Stairs](src/stairs.rt) | Two rolling costs | Least total paid by any legal climb to the top | [Last jump](specs/Stairs.antt) |
| [714 · Best Time to Buy and Sell Stock with Transaction Fee](src/stock.rt) | Cash and holding balances | Maximum profit over completed trades, charging one fee per sale | [Ledgers](specs/Stock.antt) |
| [392 · Is Subsequence](src/subseq.rt) | Greedy scan | A complete embedding of the first byte string in the second exactly on success | [Matching positions](specs/Subseq.antt) |
| [1143 · Longest Common Subsequence](src/lcs.rt) | One rolling row | Maximum length over all increasing chains of equal byte pairs | [Diagonal bound](specs/Lcs.antt) |
| [841 · Keys and Rooms](src/rooms.rt) | Mark on enqueue | Paths from room 0 to every room, or a witness with no such path | [Queue closure](specs/Rooms.antt) |
| [206 · Reverse Linked List](src/reverse.rt) | Reverse links in one pass | Exact reverse order on an owned chain | [Reversal invariant](proofs/Invariants/ReverseLoops.antt) |
| [435 · Non-overlapping Intervals](src/intervals.rt) | Sort by finish time and scan | Minimum removals on the original input and a sorted permutation in memory | [Exchange](specs/Intervals.antt) |

## Read a proof

Read the function's `ensures` clauses first, then the [mathematical definitions](specs/Lib.antt), [loop invariants](proofs/Invariants.antt) and [supporting lemmas](proofs/Lib.antt). Rattle generates the proof obligations from the program. The default tactic discharges many of them directly.

### Two Sum

[LeetCode](https://leetcode.com/problems/two-sum/) promises exactly one solution. Here the input can have none or many. Before reading position j, every entry in `seen` points to an earlier occurrence, every missing key is absent from the prefix, and the prefix contains no solution.

A miss therefore rules out every pair ending at j. A hit returns an earlier index because insertion comes second. On `[3, 3]` with target 6 this gives `(0, 1)`. On `[3]` it gives `None`. Subtraction widens to `i64` first. The expected linear running time assumes constant expected cost per map operation. The same assumption applies to K-Sum Pairs. The proofs make no probabilistic claims about hashing.

### Move Zeroes

Consider `[0, 1, 1]` → `[1, 1, 0]`. The middle cell is already correct. Writing it again would preserve the result but lose optimality.

The [specification](specs/Lib.antt#L131) places each nonzero at the number of nonzeros preceding it and fills the remaining suffix with zeroes. The algorithm finalizes each destination once, skipping equal values. Its counter equals the input/output Hamming distance. The [Writes relation](specs/Lib.antt#L142) permits arbitrary sequences of in-bounds cell stores, including rewrites. The [attainable clause](src/main.rt#L216) constructs a witness for a sequence of exactly the reported length. By induction, a sequence of w stores can create at most w mismatches with the original array. This proves the lower bound for reaching the same output.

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

### Number of Islands

[The grid proof](proofs/Islands.antt) shows that the output labels agree
exactly with connectivity. [A query](src/islands.rt) then uses only four
label reads to decide whether two sites connect after one new undirected
edge. It covers both crossing directions, including endpoints on water.
[The test](src/check_islands.rt) checks all 4,096 choices of a 2×2 grid,
a pair of endpoints and a query pair against a fresh reachability search.
The [specification](specs/Islands.antt) also proves the corresponding
snapshot law for arbitrary batches of added edges.

### Input conventions

The two subsequence problems operate on byte slices. Each match uses one byte from each input. The altitude result includes the earliest point. Koko accepts a budget of at least the pile count, allows zero-size piles, and returns 1 for no piles. The stairs and stock functions accept empty input. Stair costs, prices and fees are unsigned 32-bit values.

Keys and Rooms accepts 1–1,000 rooms and ignores out-of-range keys. Reverse Linked List uses an owned, boxed chain. The proof specifies the order of values. The source shows how the implementation reuses each box. Intervals may arrive in any order. Touching endpoints are compatible, and an entry with start ≥ end counts as a removal.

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

The proof sources use [antt-algorithms](https://github.com/PeaBrane/antt-algorithms/tree/v0.1.0) for witnesses, optimality, rows and signed windows, [antt-traversal](https://github.com/PeaBrane/antt-traversal/tree/e5db2961afc6a1015cfbce545ab0b5f71bc3ee71) for worklists, reachability and incremental connectivity, [antt-numerics](https://github.com/PeaBrane/antt-numerics/tree/v0.1.0) for ratio comparisons and quantization, and [antt-probability](https://github.com/PeaBrane/antt-probability/tree/883a2930774f9a3db8743cde54d6f7af8008ad1a) for counting tickets and conditioning on success. The verifier needs Git access to GitHub to fetch all four by commit. The problem statements, witnesses and loop invariants stay here.

[verify.sh](verify.sh) creates a temporary Bazel package in the upstream workspace and cleans it on exit. It builds the checked target, compares the executable to its verdict byte for byte and runs the [independent oracles](src/checks.rt). The [entry point](src/main.rt#L295) also calls the per-exercise test drivers. A passing run covers **428,236** cases across the original 76 exercises. The [ten additional suites](TRANSFER.md) count tickets, boards and operation histories separately. A case is one algorithm comparison or one stateful trace, as defined in the [index](STUDY.md). The first 20 account for 22,660.

| Inputs | Checks |
|---|---:|
| 364 ternary arrays of length 0–5. Five targets each for Two Sum and K-Sum Pairs, plus Move Zeroes, Container, Triplet, Pivot, House Robber and Daily Temperatures | 5,824 |
| 63 binary arrays of length 0–5 with flip budgets 0–6 | 441 |
| Every 2×3 board over {0, 1, 2}, simulated in synchronous rounds with explicit neighborhoods | 729 |
| Extra cases for the first ten including integer limits, stale witnesses and a 100-cell grid | 13 |
| [Altitude](src/checks.rt), recomputing prefixes on 364 arrays and two signed-limit cases | 366 |
| [Peak](src/check_peak.rt), scanning 93 eligible ternary inputs and one boundary case | 94 |
| [Koko](src/check_koko.rt), 864 hourly simulations and four edge cases | 868 |
| [Stairs](src/check_stairs.rt) and [Stock](src/check_stock.rt), subsets of paid steps or trading days | 365 + 1,095 |
| [Subsequence](src/check_subseq.rt) and [LCS](src/check_lcs.rt), all pairs of binary strings through length four and two extra pairs each | 963 + 963 |
| [Rooms](src/check_rooms.rt), all 512 three-room graphs plus invalid keys and a full queue | 514 |
| [Reverse](src/check_reverse.rt), every ternary list through length six | 1,093 |
| [Intervals](src/check_intervals.rt), all ordered lists of up to five intervals from six choices, plus malformed and extreme endpoints | 9,332 |

For the foundational ternary arrays, signed inputs use {−1, 0, 1}, targets range from −2 to 2, and nonnegative inputs use {0, 1, 2}. The small oracles deliberately use different algorithms. For instance, House Robber checks subset masks and K-Sum Pairs enumerates disjoint index pairs.

The 102 negative checks each change one implementation and require a diagnostic for the expected function and proof goal. These include mistaking equal temperatures for a warmer day, losing duplicate counts and letting a grid edge wrap to the next row. The script restores each file and reruns the original checked program at the end.

To divide the negative checks into independent jobs, pass `--shard I/N` to `verify.sh`. For example, `./verify.sh ../rattle --shard 1/8` runs checks 1, 9, 17 and so on. Run every index from 1 through 8 for the complete suite. Each job builds and runs the full original program before and after its own mutations.

## Scope

All 86 solutions are `#[total]` under [Rattle's assumptions](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/docs/THREAT_MODEL.md). The checked cost claims concern explicit counters. The link from each counter to its source operation is visible in [place](src/main.rt#L192), [max_area](src/main.rt#L239), [daily_temperatures](src/daily.rt), [StockSpanner](src/span.rt) and [query](src/guess.rt). Audit that link when changing the code. The checker does not count hardware stores, cache misses or CPU cycles. No new axioms or unproved modules are enabled in the [build rule](BUILD.bazel).

### What the contracts mean

Function arguments model the problem data directly. Strings generally use byte slices. Tree functions use a shared [boxed tree](src/tree.rt) and list functions an [owned chain](src/reverse.rt). Recursive termination does not ensure a physical machine has enough stack for every tree or chain. The [catalogue](STUDY.md) and [transfer exercises](TRANSFER.md) give the exact input conventions and result for each exercise. Some differences from the online judge matter when reusing a proof.

- [Maximum Average](src/average.rt) returns an exact numerator and denominator. [Evaluate Division](src/division.rt) uses integer variable IDs and returns a product of exact ratio factors. Its path and consistency proofs make no floating-point error claim.
- [Unique Paths](src/paths.rt) caps its count at 2,000,000,001, just above the promised answer range. [Guess Number](src/guess.rt) models the judge locally and bounds the number of queries.
- [Senate](src/senate.rt) proves the winner under the next-opponent banning strategy. The proof does not compare every possible strategy. [Asteroids](src/asteroids.rt) and [Remove Stars](src/stars.rt) prove legal reductions to an irreducible result. They do not establish uniqueness under every possible order of rewrites.
- [Keypad](src/letters.rt) and [Combination Sum](src/combinations.rt) specify exact equality to canonical enumerations. There is no separate theorem asserting that these enumerations contain no duplicates.

The mathematical objects in [specs](specs) are checked alongside the algorithms. Translating an English exercise into such a statement remains a modeling decision. To assess an answer, read the stated preconditions and postconditions, then compare them to the original exercise.
