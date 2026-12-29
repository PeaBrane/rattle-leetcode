# Study guide and priority queue

Nineteen of these twenty exercises are on [LeetCode 75](https://leetcode.com/studyplan/leetcode-75/). Two Sum is an extra introduction to proving a negative result. Read the [contracts and proofs](README.md) alongside these examples.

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
| [1732 · Find the Highest Altitude](https://leetcode.com/problems/find-the-highest-altitude/) | Can a tie move the witness? | `[2,-2,2]` reaches 2 twice. Keep point 1. |
| [162 · Find Peak Element](https://leetcode.com/problems/find-peak-element/) | Can the search discard a higher peak? | `[5,1,2,3]` can return 3. The peak at 0 is higher. |
| [875 · Koko Eating Bananas](https://leetcode.com/problems/koko-eating-bananas/) | Why round separately for each pile? | `[3,3]` in 3 hours needs rate 3. Rate 2 takes 4 hours. |
| [746 · Min Cost Climbing Stairs](https://leetcode.com/problems/min-cost-climbing-stairs/) | When does a jump incur its cost? | `[10,15,20]` costs 15 by starting at step 1. |
| [714 · Best Time to Buy and Sell Stock with Transaction Fee](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-with-transaction-fee/) | Can a loss become an attainable zero by rounding? | Buy at 3 and sell at 2 with fee 1. The trade loses 2. Skipping it earns 0. |
| [392 · Is Subsequence](https://leetcode.com/problems/is-subsequence/) | Must both strings end together? | `a` fits in `ab` before the scan reaches `b`. |
| [1143 · Longest Common Subsequence](https://leetcode.com/problems/longest-common-subsequence/) | Why save the old diagonal before overwriting a cell? | `a` and `aa` share only one matched position. |
| [841 · Keys and Rooms](https://leetcode.com/problems/keys-and-rooms/) | What turns an unseen room into an unreachable one? | `[[1],[2],[]]` needs the second queue entry to reach room 2. |
| [206 · Reverse Linked List](https://leetcode.com/problems/reverse-linked-list/) | What must survive overwriting a link? | On `[1,2,3]`, preserve the suffix `[2,3]` and move 1 into the reversed prefix. |
| [435 · Non-overlapping Intervals](https://leetcode.com/problems/non-overlapping-intervals/) | Why can the first choice replace a competitor's first choice? | `[(1,3),(1,2),(2,3)]` keeps the last two, which touch. |

For a second proof language, compare [Two Sum in Lean](https://github.com/Wang-jiong-han/leetcode-hot100-lean/blob/main/CodewithProve/Hot100/Lookups.lean#L5-L65). Check which assumptions and outputs each contract uses.

## Next exercises

These five priorities sample the remaining topics in LeetCode 75. Each introduces a new obligation or tests whether an existing proof transfers.

| Priority | Problem | Proof target | Fault to inject |
|---|---|---|---|
| 1 | [1448 · Count Good Nodes in Binary Tree](https://leetcode.com/problems/count-good-nodes-in-binary-tree/) | Prove that a path maximum summarizes exactly the ancestors of each node. | Reject a child whose value equals the path maximum. |
| 2 | [72 · Edit Distance](https://leetcode.com/problems/edit-distance/) | Compare a rolling row to the minimum cost of an alignment. | Replace the old diagonal with the new left cell. |
| 3 | [1926 · Nearest Exit from Entrance in Maze](https://leetcode.com/problems/nearest-exit-from-entrance-in-maze/) | Give a path to an exit and bound all competing paths. | Count a boundary entrance as its own exit. |
| 4 | [208 · Implement Trie](https://leetcode.com/problems/implement-trie-prefix-tree/) | Separate matching a prefix from finding a stored word. | Insert `apple` and accept `app` as a full word. |
| 5 | [452 · Minimum Number of Arrows to Burst Balloons](https://leetcode.com/problems/minimum-number-of-arrows-to-burst-balloons/) | Give a covering set of points and a matching lower bound. | Fire twice for closed intervals meeting at one endpoint. |

## How to evaluate the next proof

Freeze the postcondition before writing the optimized implementation. State feasibility and a matching bound separately for optimization problems. Check a small brute-force oracle and a deliberately faulty implementation against the same contract. Record which named goal rejects the fault. A timeout, parser error or unrelated build failure is inconclusive.

Keep [901 · Online Stock Span](https://leetcode.com/problems/online-stock-span/) as an unseen transfer exercise after Daily Temperatures. Compare fresh attempts with the same toolchain and budget. Record checked success, proof edits, hand-written lemmas and warm verification time. Keep the solution out of the teaching material until that comparison is complete.
