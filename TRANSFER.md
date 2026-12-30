# Ten exercises for simulation and inference

Start one exercise in each section. Write down what a second algorithm could
safely assume about the first. Then open the contract and try to break your
assumption with a small input. [The verifier](verify.sh) includes 22 changes
to these ten implementations that must fail at specific proof goals.

## Sampling with integer tickets

1. [528 · Random Pick with Weight](src/weighted.rt) · [Contract](specs/Weighted.antt) · [Oracle](src/check_weighted.rt).
   Build cumulative sums once, then binary search for the first cut strictly
   above the ticket. A prepared table maps each index to exactly its original
   weight in tickets. Out-of-range tickets return the length. The oracle expands
   1,365 small vectors, checks every cut and walks all 9,558 valid tickets.
2. [497 · Random Point in Non-overlapping Rectangles](src/rectangles.rt) · [Contract](specs/Rectangles.antt) · [Oracle](src/check_rectangles.rt).
   Reuse 528 with inclusive lattice counts. Subtract the previous cut, then
   decode the offset by remainder and quotient. Prove an inverse for each
   point. Disjointness makes its ticket unique. Each rectangle must fit a u64
   count, while the total uses u128. The oracle scans a 3×3 grid for 2,692
   ticket comparisons and tests a union with 2⁶⁴ points.
3. [470 · Implement Rand10 Using Rand7](src/randten.rt) · [Contract](specs/RandTen.antt) · [Oracle](src/check_randten.rt).
   Return a face and the number of pairs consumed, or zero on exhaustion.
   With n independent uniform pairs there are 49ⁿ tapes and 9ⁿ exhaustions.
   Each face owns four of the first 40 outcomes per attempt. Conditioned on
   success each has probability 1/10. A literal table checks all 2,451 tapes
   of lengths zero through two. Try appending a batch to a failed draw and
   to a successful one. The resumption theorem covers both.

**Try a shard.** Split weights into `[1,4] | [2,0,1] | [3]`. Global ticket 7
enters the middle shard at local ticket 2. The cuts there are `[2,2,3]`, so
the zero-weight bucket is skipped. The local index 2 becomes global index 4.
Subtract **five tickets** on the way in and add **two indices** on the way out.
[Probability.Buckets](https://github.com/PeaBrane/antt-probability/blob/883a2930774f9a3db8743cde54d6f7af8008ad1a/src/Buckets.antt)
proves this agreement for contiguous shards and the same ticket. Drawing new
randomness on each shard would need a different argument.

These proofs assume the caller supplies the random input. For Monte Carlo or
token sampling, separately justify the source of uniform bits, the conversion
from real weights to integers and the order of any reductions.

## Components and percolation

1. [200 · Number of Islands](src/islands.rt) · [Contract](specs/Islands.antt) · [Oracle](src/check_islands.rt).
   Union adjacent land cells and shorten parent chains. Labels agree exactly
   when the cells are connected. Water stays isolated. The minimum cell of
   each land component counts it once. A flood fill checks labels and counts
   on all 512 binary 3×3 boards, plus larger cases.
2. [827 · Making a Large Island](src/large.rt) · [Contract](specs/Large.antt) · [Oracle](src/check_large.rt).
   Switch on at most one tile. Sum distinct neighboring components and the
   tile itself. An optimal component away from that tile was already present,
   so choosing one of its own cells does at least as well. The proof supplies
   an attainable maximum. Try every edit on all 512 small boards, then check
   the two 500×500 cases.
3. [1970 · Last Day Where You Can Still Cross](src/crossing.rt) · [Contract](specs/Crossing.antt) · [Oracle](src/check_crossing.rt).
   Binary search the last day with a dry path between the first and last rows.
   Cells hold their zero-based positions in flood order. On day d a cell
   is dry if its position is at least d. Days range from zero through the
   cell count. Positions can repeat or exceed the horizon. The oracle simulates
   all 1,440 orders on 2×3 and 3×2 grids, plus a route requiring an uphill
   detour and a 20,000-cell case.

**Try a ring.** Surround one water tile with eight land tiles. Four adjacent
cells name one component, so the answer after filling the center is 9.
The [partition proof](proofs/Islands.antt) makes comparing labels enough to
avoid counting a cluster four times. For a spin simulation, change the edge
predicate and boundary conditions first. Four-neighbor grid connectivity
alone says nothing about which bonds open in a periodic lattice.

**Add a bridge.** On the row `[1, 1, 0, 1, 1]`, the labels are
`[0, 0, 2, 3, 3]`. A bridge from 1 to 3 connects 4 back to 0 by crossing
the bridge in reverse. `connected_after` checks both orientations and the
original labels in constant time. The extra edge is unconditional, even
when one endpoint is water. It leaves every other water tile isolated.
A separate flood fill checks all 4,096 choices of 2×2 board, ordered
endpoints and ordered query cells.

The `updates` clause of `partition` proves why this works.
`Traversal.Connectivity.merge` reduces a path to zero or one crossing.
For any batch of extra edges, `Traversal.Connectivity.batch` proves that
paths using equal-label hops and those edges give exactly the same
connectivity as paths using original grid edges and the extra edges.
This lets a caller reuse labels without rescanning the grid. The batch
result is a theorem. The executable query handles one extra edge.

## Ordered output and resource ownership

1. [1656 · Design an Ordered Stream](src/ordered.rt) · [Contract](specs/Ordered.antt) · [Oracle](src/check_ordered.rt).
   Represent opaque values by nonzero u32 tokens. The first arrival at an ID
   wins. Emit the maximal newly available prefix, preserving order. Check all
   720 arrival orders of six IDs against release times, plus duplicates and a
   1,000-token reverse stream.
2. [2502 · Design Memory Allocator](src/allocator.rt) · [Contract](specs/Allocator.antt) · [Oracle](src/check_allocator.rt).
   Return the leftmost contiguous fit. A failed request preserves every
   owner. Free all cells of one ID and return the exact count. A bitmask
   model checks all 32,768 five-operation histories on four cells.
3. [146 · LRU Cache](src/lru.rt) · [Contract](specs/Lru.antt) · [Oracle](src/check_lru.rt).
   Link slots in recency order. Hits and updates both promote. The proof
   checks the complete map and order. Direct addressing gives constant work
   per operation at the cost of storage for keys 0 through 10,000. The
   timestamp oracle checks 3,888 short histories and a capacity-3,000 trace.
4. [1882 · Process Tasks Using Servers](src/servers.rt) · [Contract](specs/Servers.antt) · [Oracle](src/check_servers.rt).
   Prove a FIFO schedule with the earliest possible start for each task.
   Release every server due by that time before comparing weight and index.
   Compare two heaps to a scan on 15,872 generated cases, then exercise
   200,000 servers and tasks.

**Try fragmentation.** With owners `[1,2,1,0]`, freeing 1 returns 2. The
three free cells still cannot serve a contiguous request of size three.
A free-count check alone misses both fragmentation and a stale owner.
For a prefix cache, check which pages can be reclaimed after two writers
diverge and whether the surviving prefix still resolves to the same pages.

The cost descriptions here follow the code. These exercises prove sequential
contracts. Concurrent access, actual network ordering and the behavior of a
production scheduler need separate evidence.
