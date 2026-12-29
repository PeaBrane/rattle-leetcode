# Rattle LeetCode

Four optimized algorithms with [Rattle](https://github.com/anthropics/rattle) implementations and AnTT proofs. Start with Two Sum. The interesting question is what the program can promise when the hash lookup **misses**.

| Exercise | Algorithm | Checked result | Proof |
|---|---|---|---|
| [1 · Two Sum](src/main.rt#L9) | One pass with a hash map | A valid pair with the earliest second index, or no pair exists | [Seen and NoPair](proofs/Invariants.antt#L10) |
| [283 · Move Zeroes](src/main.rt#L53) | Stable in-place compaction | Correct order and the minimum number of single-cell writes for this input | [Frontier](proofs/Invariants.antt#L18) · [lower bound](proofs/Lib.antt#L53) |
| [11 · Container With Most Water](src/main.rt#L79) | Two shrinking endpoints | Global optimum over all pairs, with max(0, n − 1) candidate evaluations | [Discarded pairs](proofs/Invariants.antt#L36) · [dominance](proofs/Lib.antt#L75) |
| [334 · Increasing Triplet](src/main.rt#L110) | Two minimum tails | Three strictly increasing indices and values, or no such triple exists | [Independent witnesses](proofs/Invariants.antt#L46) |

The [priority queue](QUEUE.md) explains the order and proposes follow-up exercises. Only the four above are implemented.

## Read a proof

Read the function's `ensures` clauses first, then the [mathematical definitions](specs/Lib.antt), [loop invariants](proofs/Invariants.antt) and [supporting lemmas](proofs/Lib.antt). Rattle generates the proof obligations from the program. The default tactic discharges many of them directly.

### Two Sum

[LeetCode](https://leetcode.com/problems/two-sum/) promises exactly one solution. Here the input can have none or many. Before reading position j, every entry in `seen` points to an earlier occurrence, every missing key is absent from the prefix, and the prefix contains no solution.

A miss therefore rules out every pair ending at j. A hit returns an earlier index because insertion comes second. On `[3, 3]` with target 6 this gives `(0, 1)`. On `[3]` it gives `None`. Subtraction widens to `i64` first. The expected linear running time assumes constant expected cost per map operation. The proof makes no probabilistic claim about hashing.

### Move Zeroes

Consider `[0, 1, 1]` → `[1, 1, 0]`. The middle cell is already correct. Writing it again would preserve the result but lose optimality.

The [specification](specs/Lib.antt#L31) places each nonzero at the number of nonzeros preceding it and fills the remaining suffix with zeroes. The algorithm finalizes each destination once, skipping equal values. Its counter equals the input/output Hamming distance. The [Writes relation](specs/Lib.antt#L50) permits arbitrary sequences of in-bounds cell stores, including rewrites. The [attainable clause](src/main.rt#L56) constructs a witness for a sequence of exactly the reported length. By induction, a sequence of w stores can create at most w mismatches with the original array. This proves the lower bound for reaching the same output.

### Container With Most Water

The result must bound the area of **every** pair and be no greater than **any** such bound. This definition also gives zero for empty and singleton inputs. When the left endpoint is shorter, every narrower pair using it has no greater area than the current pair. The right case is symmetric. Each iteration discards one endpoint while preserving the bound on all discarded pairs. Areas use `u128` for `u32` heights and 64-bit indices.

### Increasing Triplet

A boolean can hide a bad witness. In `[2, 3, 1, 4]`, the new minimum 1 comes after 3. Returning its index with the old pair's end would put the indices out of order. The implementation saves the original start of the best pair separately and returns `(0, 1, 3)`.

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

[verify.sh](verify.sh) creates a temporary Bazel package in the upstream workspace and cleans it on exit. It builds the checked target, compares the executable to its verdict byte for byte and runs the [independent oracles](src/checks.rt). The oracles enumerate all 364 arrays of lengths 0 through 5 over {−1, 0, 1}, testing targets −2 through 2 for Two Sum. Heights use {0, 1, 2}. Extra cases exercise integer extremes and witness order.

Five negative checks require specific proof failures. They reuse an index, suppress a valid pair, store an unchanged value, discard the taller endpoint, or return the wrong start of a triplet. The script then restores and checks the original program again.

## Scope

All four algorithms are `#[total]` under [Rattle's assumptions](https://github.com/anthropics/rattle/blob/3237c1496bb7566637d2bacf51c67d8c984d4e56/rattle/docs/THREAT_MODEL.md). The checked cost claims concern explicit counters. The link from each counter to its source operation is visible in [place](src/main.rt#L32) and [max_area](src/main.rt#L79). Audit that link when changing the code. The checker does not count hardware stores, cache misses or CPU cycles. No new axioms or unproved modules are enabled in the [build rule](BUILD.bazel).
