# Study routes and practice cases

Nineteen of these twenty foundation exercises are on [LeetCode 75](https://leetcode.com/studyplan/leetcode-75/). Two Sum is an extra introduction to proving a negative result. Read the [contracts and proofs](README.md) alongside these examples.

Use the [full collection](STUDY.md) to look up any of the 75 study-plan problems. For practice connecting proof techniques to simulations and inference systems, try the [ten transfer exercises](TRANSFER.md).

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

## Study routes

Use the [full index](STUDY.md) to look up an exercise by its LeetCode topic. For an order based on proof techniques, try one row at a time. Predict which claim the fault would break before running it.

| Priority | Start with | Continue with | What to carry over | Fault to reason about |
|---|---|---|---|---|
| 1 | [Two Sum](src/main.rt) | [K-Sum Pairs](src/pairs.rt) → [Path Sum III](src/pathsum.rt) | A missing key rules out an entire class of candidates. Counts distinguish occurrences. | Retain a path prefix after returning from a subtree. |
| 2 | [Pivot](src/pivot.rt) | [Altitude](src/altitude.rt) → [Maximum Level Sum](src/level.rt) | Exclude earlier valid answers to get the first one. | Update on equality when the old answer wins a tie. |
| 3 | [House Robber](src/rob.rt) | [Stairs](src/stairs.rt) → [Planting](src/flowers.rt) | Construct a legal winner, then bound every competitor. | Return the optimum for a shorter prefix. |
| 4 | [Subsequence](src/subseq.rt) | [LCS](src/lcs.rt) → [Edit Distance](src/edit.rt) | Track increasing matches and identify which row each cell describes. | Read a new cell in place of the old diagonal. |
| 5 | [Rooms](src/rooms.rt) | [Oranges](src/grid.rt) → [Nearest Exit](src/maze.rt) | Separate reachability, shortest paths and selection of a destination. | Treat the entrance itself as a boundary exit. |
| 6 | [Intervals](src/intervals.rt) | [Arrows](src/arrows.rt) → [Maximum Score](src/score.rt) | Recover a claim on the original input after sorting. | Use the half-open rule for two closed balloons that touch. |
| 7 | [Reverse](src/reverse.rt) | [Delete Middle](src/middle.rt) → [Twin Sum](src/twin.rt) | Relate two owned chains to positions in the original list. | Drop the saved prefix while reattaching a link. |
| 8 | [Temperature waits](src/daily.rt) | [Stock Span](src/span.rt) | Account for each pop across updates and handle equal keys carefully. | Stop at an equal price when extending a span. |
| 9 | [Tree Depth](src/depth.rt) | [Good Nodes](src/good.rt) → [BST Deletion](src/delete.rt) | Pass down ancestor information and prove facts about the returned subtree. | Check only immediate children when claiming global order. |
| 10 | [Koko](src/koko.rt) | [Successful Pairs](src/spells.rt) → [Guess Number](src/guess.rt) | Keep a shrinking range and justify everything outside it. | Charge an extra query after the candidate is unique. |

## How to evaluate a change

Freeze the postcondition before editing a solution. Give optimization claims both a witness and a bound. Check a small independent oracle and a deliberately faulty implementation against the same contract. Record which named goal rejects the fault. A timeout, parser error or unrelated build failure is inconclusive.

For a transfer exercise, hide the destination implementation, proof and test driver. Choose a fixed toolchain and budget. Record checked success, proof edits, hand-written lemmas and verification time. The repository contains the answers, so use a fresh session for an unseen attempt.
