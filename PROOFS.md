# Reading and reusing a proof

Start with the claim in the Rattle function. Read the AnTT predicate as a description of legal answers. Then look at the loop state that connects the input, the work already done and the output. A useful test is to imagine what a wrong answer would have to prove. See [the transfer exercises](TRANSFER.md) for examples of sharing one contract across multiple algorithms.

## 1. A score and a witness

[Common.antt](https://github.com/PeaBrane/antt-algorithms/blob/v0.1.0/src/Common.antt) defines two obligations for `IsMaximum feasible best`. The first field, `.0`, proves `feasible best`. The second, `.1`, takes any score and evidence of feasibility and bounds it by `best`. `IsMinimum` reverses the inequality. The meaning of a feasible score comes from the problem.

### House Robber and climbing stairs

For [House Robber](specs/Rob.antt), take `[2,1,1,2]`. Before the last house the best profit is 3. Taking that house leaves the first two houses available, where 2 is attainable. The two new candidates are 3 and 4.

1. Extend the old selection without choosing the new house. This witnesses 3.
2. Add the last house to a selection worth 2 from the shorter prefix. This witnesses 4.
3. In `best_next`, pass those two witnesses and the equality selecting one of the candidates to `choose_feasible`. This gives an actual selection for the larger score.
4. Use `all_picks` on an arbitrary competitor. Its last choice determines which of the two previous bounds applies.

The [program](src/rob.rt) stores two totals. The proof still exhibits a legal selection. A program that returned 5 could bound every selection on this input but could never supply the first field.

[Stairs](specs/Stairs.antt) reuses the selection step in the opposite direction. On `[10,15,20]`, reaching landing 2 costs 10. To reach the top, the last jump either departs from 2 for a total of 30 or departs from 1 for 15. Both jumps have witnesses. `choose_feasible` supplies one for the minimum. `last_jump` proves that every legal route has one of those final jumps.

### Container and Koko

[Container](specs/Lib.antt#L162) minimizes **upper bounds**. A feasible bound covers every pair. On an empty input every natural number qualifies, so the least one is zero. This avoids inventing a pair when none exists. [Endpoint dominance](proofs/Container.antt) lets a comparison exclude a whole set of pairs.

For [Koko](specs/Koko.antt), a feasible speed has a separate allocation of hours to each pile. On `[3,3]` with three hours, speed 2 would need two hours for each pile. Summing bananas before dividing would incorrectly admit it. `allocate` constructs a schedule when the rounded sum fits. `faster_bound` excludes every slower rate when that sum is too large. The [binary search proof](proofs/Search.antt) retains a feasible upper endpoint and a lower bound on all feasible rates.

## 2. Finding the first answer

`Witness valid` packages an index and evidence that it works. `Absent valid n` rules out every index in [0, n). `First valid i` requires both a hit at i and absence before i. Include input bounds in the predicate.

[Pivot](specs/Pivot.antt) and [Altitude](specs/Altitude.antt) use the same [signed prefix sum](https://github.com/PeaBrane/antt-algorithms/blob/v0.1.0/signed/src/Prefix.antt). The prefix of length zero is zero. `prefix_next` adds the next entry. A pivot is an array index, whereas an altitude belongs to one of the n + 1 points on the walk.

On gains `[2,-2,2]` the heights are 0, 2, 0, 2. Updating the winner on equality preserves the maximum but loses the first point. [Summit](proofs/Altitude.antt) tracks a weak bound on all visited heights and a strict bound before the saved point. The two facts answer different questions at return.

[Daily Temperatures](specs/Daily.antt) uses the same search vocabulary once per day. The predicate requires a **later** day and a **strictly warmer** reading. A zero delay requires absence across the whole forecast.

## 3. Share a mathematical object

A useful shared definition survives a change of algorithm.

- [Alignment](specs/Subseq.antt) is a chain of pairs of equal bytes, strictly increasing in both coordinates. Matching all m positions on the left decides subsequence membership. Maximizing the chain length solves [LCS](specs/Lcs.antt). On `a` and `aa`, extending a just-written cell could count the same left position twice. The [rolling proof](proofs/Sequences.antt) separates the updated cells from the old cells and preserves the old diagonal.
- [Marks](https://github.com/PeaBrane/antt-traversal/blob/v0.1.0/src/Marks.antt) counts the nonzero labels in a prefix. In both breadth-first searches an unmarked destination implies a free queue slot. In [Rooms](specs/Rooms.antt), a short final queue supplies a missing index. Induction on a hypothetical path would force that index to be marked, since the exhausted queue has scanned every outgoing key. In [Rotting Oranges](specs/Grid.antt), labels also carry arrival times. A candidate minute must admit a path within that time for every fresh cell. The minimum quantifies over these candidate minutes.
- [Intervals](specs/Intervals.antt) uses the upstream permutation and membership relations. Replacing a competitor's first interval with the earliest compatible finish leaves at least as much time for the rest. Positive duration prevents selecting the same interval twice. `Progress` turns an optimal suffix completion into an optimal schedule on the original input.

## 4. Check the boundary between the proof and the program

[Stock](specs/Stock.antt) keeps amounts paid and received separately. A natural-number subtraction could turn a losing sale into a spurious zero. The holding state carries a fixed credit of one maximum price. The ledger equality adds the credit while a share is held and removes it on sale. `ledger_bound` covers losses even when the net amount cannot be stored as a natural number.

[Reverse](proofs/Invariants/ReverseLoops.antt) uses the upstream list operation `reverse_aux`. Reversing the remaining chain onto the accumulator always gives the reversal of the original. The remaining length decreases at every turn. An independent [oracle](src/check_reverse.rt) checks both order and exact exhaustion of the result.

To exercise a new claim, choose a small input and a change that breaks only the fact of interest. Record the exact function and goal that reject it in [verify.sh](verify.sh). Check the unchanged program again after restoring the source. See [the reproduction instructions](README.md#reproduce).

## 5. Reuse the state that changes

### Moving a row boundary

Both [Edit Distance](specs/Edit.antt) and [LCS](specs/Lcs.antt) overwrite one row. The [shared row proof](https://github.com/PeaBrane/antt-algorithms/blob/v0.1.0/src/Rows.antt) takes a predicate describing a correct entry. It does not choose the recurrence.

For `a` against `aa`, consider the second column of the first row. LCS has an old diagonal value of 0 and a left value of 1. The match adds 1 to the diagonal. Reusing the left value would produce a chain of length 2 with only one left byte. In edit distance the old diagonal is 1, since building the first `a` from an empty string costs one insertion. Matching the next byte adds zero. Both answers are 1 for different reasons.

The proof uses `push_cell` while building row zero. During an update, `move_boundary` extends the verified prefix and retains the old suffix. The register holding the diagonal belongs to the caller. This separation makes a wrong register update detectable even when the array write is in bounds.

### Two kinds of interval

The selection and arrow problems share [sorting lemmas](specs/Intervals.antt), including `least_finish` and `ordered_tail`. On `[(1,2),(2,3)]`, a schedule can keep both intervals. A single arrow at 2 also hits both balloons. The scheduling proof admits a start equal to the last finish. The [arrow proof](src/arrows.rt) allows an arrow equal to either endpoint. Reusing one strictness test for both scans would get a boundary case wrong.

### Branch-local state

The [tree model](specs/Tree.antt) keeps shape and signed values. Its node count justifies recursion into either child. A borrowed call uses the size of the current tree. A mutable accumulator may grow while the measured tree shrinks.

In [Path Sum III](src/pathsum.rt), the prefix map counts ancestors on the current branch. Seed it with the empty prefix. Query before incrementing so the path has positive length. Restore the old count after visiting the children. On a zero root with two zero children, the valid paths are three singletons and two edges. A count left over from the left child would invent a sixth path while visiting the right child.

### What the implementation can reuse

Start with the pinned library. [Kth Largest](src/kth.rt) consumes the upstream selection guarantee, [hiring](src/hire.rt) and [subsequence scoring](src/score.rt) share [heap lemmas](specs/Priority.antt), and the [queue problems](specs/Timeline.antt) use the standard deque. Keep the proof of what a data structure means to a problem beside that problem. A heap can certify its top entry without saying which workers are eligible.
