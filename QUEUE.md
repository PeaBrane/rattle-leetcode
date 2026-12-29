# Proof exercise priority queue

The ranking favors a new proof technique per exercise, a concrete bug the contract should catch, and a small enough implementation to isolate verifier limitations. These are teaching priorities, not measured difficulty scores.

## Implemented

1. [Two Sum](https://leetcode.com/problems/two-sum/) — Turn a dictionary lookup into both a witness and a proof of absence. Compare with [this Lean formulation](https://github.com/Wang-jiong-han/leetcode-hot100-lean/blob/main/CodewithProve/Hot100/Lookups.lean#L5-L65).
2. [Move Zeroes](https://leetcode.com/problems/move-zeroes/) — Reason about the original and mutated slices at once. Separate a correct result from an optimal write count.
3. [Container With Most Water](https://leetcode.com/problems/container-with-most-water/) — Prove a greedy elimination step against all pairs. Keep the operation count separate from the maximum-area specification.
4. [Increasing Triplet](https://leetcode.com/problems/increasing-triplet-subsequence/) — Maintain two witnesses whose starts can differ. Require a concrete triple on success and a universal exclusion on failure.

## Next exercises

| Priority | Problem | Target proof and reason to try it | Counterexample to keep |
|---|---|---|---|
| 5 | [739 · Daily Temperatures](https://leetcode.com/problems/daily-temperatures/) | A monotone stack of exactly the unresolved indices. Each answer is the **first** warmer day or zero. Charge one push and at most one pop per index. | `[70,70,71]` gives `[2,1,0]`. Equality must not resolve a day. |
| 6 | [1004 · Max Consecutive Ones III](https://leetcode.com/problems/max-consecutive-ones-iii/) | A feasible window attaining the result and an upper bound on every feasible window. Try both repeated shrink and one-step shrink with the same postcondition. | `[1,1,0]`, k = 0. A one-step shrink can leave an infeasible window of optimal width. |
| 7 | [198 · House Robber](https://leetcode.com/problems/house-robber/) | Prove a two-register DP equals the maximum over non-adjacent subsets. Split on membership of the final index. | `[2,1,1,2]` gives 4. Committing to the larger parity loses. |
| 8 | [1679 · Max Number of K-Sum Pairs](https://leetcode.com/problems/max-number-of-k-sum-pairs/) | Revisit hashing with consumable multiplicities. Exhibit disjoint pairs and prove an upper bound, including self-complements. | `[3,3,3]`, k = 6 gives 1. A value cannot be reused. |
| 9 | [994 · Rotting Oranges](https://leetcode.com/problems/rotting-oranges/) | Multi-source BFS. Derive the time from shortest paths, distinguish unreachable cells from no fresh cells and bound enqueues. | `[[2,1,1,2]]` finishes in one minute, not two. |

## How to evaluate the next proof

Freeze the postcondition before writing the optimized implementation. State feasibility and a matching bound separately for optimization problems. Check a small brute-force oracle and a deliberately faulty implementation against the same contract. Record which named goal rejects the fault. A timeout, parser error or unrelated build failure is inconclusive.

Keep [901 · Online Stock Span](https://leetcode.com/problems/online-stock-span/) as an unseen transfer exercise after Daily Temperatures. Compare fresh attempts with the same toolchain and budget. Record checked success, proof edits, hand-written lemmas and warm verification time. Keep the solution out of the teaching material until that comparison is complete.
