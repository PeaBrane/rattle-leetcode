# Study guide and priority queue

Nine of these ten exercises are on [LeetCode 75](https://leetcode.com/studyplan/leetcode-75/). Two Sum is an extra introduction to proving a negative result. Read the [contracts and proofs](README.md) alongside these examples.

## Worked problems

| Problem | Question to answer before opening the proof | Case to try |
|---|---|---|
| [1 · Two Sum](https://leetcode.com/problems/two-sum/) | What does an absent map key say about *every* earlier index? | With target 6, compare `[3]` with `[3,3]`. |
| [724 · Find Pivot Index](https://leetcode.com/problems/find-pivot-index/) | What rules out every earlier pivot when a hit is returned? | `[0,0]` has two balanced indices. Return 0. |
| [283 · Move Zeroes](https://leetcode.com/problems/move-zeroes/) | Why can't any other sequence of single-cell writes use fewer stores? | `[0,1,1]` needs only two writes. |
| [11 · Container With Most Water](https://leetcode.com/problems/container-with-most-water/) | Which whole set of pairs can one comparison eliminate? | `[1,2,4,3]` has optimum 4. Dropping the taller side first loses it. |
| [334 · Increasing Triplet](https://leetcode.com/problems/increasing-triplet-subsequence/) | Why store the pair's own starting index? | `[2,3,1,4]` has a late minimum. |
| [198 · House Robber](https://leetcode.com/problems/house-robber/) | Why does a bound on both prefixes cover every legal selection? | `[2,1,1,2]` gives 4. Neither parity achieves it. |
| [1004 · Max Consecutive Ones III](https://leetcode.com/problems/max-consecutive-ones-iii/) | Can the working window be invalid even when its width is optimal? | `[1,1,0]`, k = 0. Save the start of the first two entries. |
| [739 · Daily Temperatures](https://leetcode.com/problems/daily-temperatures/) | What excludes all earlier warmer days? How many pops can the nested loop perform? | `[70,70,71]` gives `[2,1,0]`. |
| [1679 · Max Number of K-Sum Pairs](https://leetcode.com/problems/max-number-of-k-sum-pairs/) | Why is a locally unmatchable remainder enough for global optimality here? | `[3,3,3]`, k = 6 gives 1. `[1,1,5,5]` gives 2. |
| [994 · Rotting Oranges](https://leetcode.com/problems/rotting-oranges/) | How do queue order and the edges already scanned bound the time of every path? | `[[2,1,1,2]]` finishes in one minute. `[[0,2],[1,0]]` is impossible. |

For a second proof language, compare [Two Sum in Lean](https://github.com/Wang-jiong-han/leetcode-hot100-lean/blob/main/CodewithProve/Hot100/Lookups.lean#L5-L65). Check which assumptions and outputs each contract uses.

## Next exercises

Ranked by how much new reasoning each introduces for the size of the implementation. All five are on LeetCode 75. These are proposals.

| Priority | Problem | Proof target | Fault to inject |
|---|---|---|---|
| 1 | [875 · Koko Eating Bananas](https://leetcode.com/problems/koko-eating-bananas/) | Prove binary search returns a feasible rate and that every smaller positive rate fails. Show ceiling division and the sum of hours are safe. | Round hours down for `[3,6,7,11]`, h = 8. The minimum is 4. |
| 2 | [206 · Reverse Linked List](https://leetcode.com/problems/reverse-linked-list/) | Track two owned chains as a reversed prefix and an untouched suffix. Preserve every value and discharge the termination and drop obligations. | Lose the head of the remaining suffix on `[1,2,3]`. |
| 3 | [435 · Non-overlapping Intervals](https://leetcode.com/problems/non-overlapping-intervals/) | Prove an exchange argument after sorting and relate the sorted list back to the input. | Treat touching endpoints as overlapping on `[[1,2],[2,3]]`. |
| 4 | [1143 · Longest Common Subsequence](https://leetcode.com/problems/longest-common-subsequence/) | Connect a rolling row to arbitrary pairs of increasing embeddings. Keep the old diagonal across a write. | Reuse one character twice in `"a"` and `"aa"`. |
| 5 | [1448 · Count Good Nodes in Binary Tree](https://leetcode.com/problems/count-good-nodes-in-binary-tree/) | Prove a path-maximum parameter summarizes exactly the ancestors of each node. | Reject a child whose value equals its parent's maximum. |

## How to evaluate the next proof

Freeze the postcondition before writing the optimized implementation. State feasibility and a matching bound separately for optimization problems. Check a small brute-force oracle and a deliberately faulty implementation against the same contract. Record which named goal rejects the fault. A timeout, parser error or unrelated build failure is inconclusive.

Keep [901 · Online Stock Span](https://leetcode.com/problems/online-stock-span/) as an unseen transfer exercise after Daily Temperatures. Compare fresh attempts with the same toolchain and budget. Record checked success, proof edits, hand-written lemmas and warm verification time. Keep the solution out of the teaching material until that comparison is complete.
