# LeetCode 75

The [study plan](https://leetcode.com/studyplan/leetcode-75/) groups problems by topic. Here the headings follow that order. Each entry links to the actual Rattle code and the AnTT statements used to check it. To start by proof technique, use the [study routes](QUEUE.md).

The 19 exercises from the foundation set use the [foundation examples](README.md#read-a-proof) and [shared proof guide](PROOFS.md). The other entries include the input contract, a proof step, an example and a reference test. Counts refer to checked program calls or traces, never to the number of mathematical cases covered by the proof.

## Array / String

### 1768 · Merge Strings Alternately

[Problem](https://leetcode.com/problems/merge-strings-alternately/) · [Implementation](src/merge.rt) · [Specification](specs/Merge.antt) · [Invariants](proofs/Invariants/WordsLoops.antt) · [Proof](proofs/Words.antt)

Emit each left byte followed by its right partner when available. Drain the right suffix in a second loop. O(m + n) time and O(1) space beyond the output. Two byte slices of any lengths, including empty slices.

**Claim**  The result alternates bytes starting on the left and preserves the longer input’s unmatched suffix.

**Proof idea**  Keep the emitted prefix concatenated with weave of the two remaining inputs equal to the whole answer. The `right_empty` lemma handles exhaustion of the right input before the left loop ends.

**Example**  “abc” and “pqrst” give “apbqcrst”.

[Oracle](src/check_merge.rt) · 963 checks. Compute each byte’s source from position parity and the shorter length. Test all pairs of binary strings up to length four and two unequal-length examples.

### 1071 · Greatest Common Divisor of Strings

[Problem](https://leetcode.com/problems/greatest-common-divisor-of-strings/) · [Implementation](src/gcd.rt) · [Specification](specs/Gcd.antt) · [Invariants](proofs/Invariants/ProductsLoops.antt) · [Proof](proofs/Products.antt)

Use Euclid’s algorithm on the lengths, then test whether the prefix of that length tiles both strings. Two nonempty byte strings.

**Claim**  The returned block tiles both inputs and has maximum length, or is empty exactly when no nonempty common block exists.

**Proof idea**  A shorter common block of length d would force the GCD prefix to work too. Since d divides the GCD g, `lift_match` uses (i % g) % d = i % d. A single mismatch therefore rules out every candidate. IsMaximum records both the winning block and the bound.

**Example**  ABABAB and ABAB give AB.

[Oracle](src/check_gcd.rt) · 3,847 checks. Try prefixes from longest to shortest with a cursor that resets after each copy. Check every pair of binary words of lengths 1–5 and three longer examples.

### 1431 · Kids With the Greatest Number of Candies

[Problem](https://leetcode.com/problems/kids-with-the-greatest-number-of-candies/) · [Implementation](src/candies.rt) · [Specification](specs/Candies.antt) · [Invariants](proofs/Invariants/ArraysLoops.antt) · [Proof](proofs/Arrays.antt)

Find the largest count, then compare each boosted count with it in two linear passes. Any slice of u32 counts and any u32 bonus, including an empty slice. Addition uses u64.

**Claim**  Every true entry ties or beats all original counts. Every false entry has a strictly larger rival.

**Proof idea**  `Peak` stores an upper bound and either a rival attaining it or a zero sentinel. The sentinel covers empty input. A loss rules out zero, so `decide` can produce the rival’s index.

**Example**  [2, 3, 5, 1, 3] with 3 extra gives [true, true, true, false, true].

[Oracle](src/check_candies.rt) · 1,095 checks. Compare each child with every rival on all lists of length 0–5 over 0–2 with bonuses 0–2, plus three examples including u32 limits.

### 605 · Can Place Flowers

[Problem](https://leetcode.com/problems/can-place-flowers/) · [Implementation](src/flowers.rt) · [Specification](specs/Flowers.antt) · [Invariants](proofs/Invariants/ArraysLoops.antt) · [Proof](proofs/Arrays.antt)

Track the best counts for two adjacent prefixes in linear time and constant space. Any Boolean bed and usize request. True marks an existing flower. A new flower may touch neither an old nor another new flower.

**Claim**  The capacity is attainable and bounds every legal planting. The Boolean answer decides whether exactly the requested number can be added.

**Proof idea**  At a clear site, `clear_step` removes the last flower of any competing planting. The remainder fits before the left neighbor. The trim lemma realizes smaller requests.

**Example**  [true, false, false, false, true] accepts one new flower and rejects two.

[Oracle](src/check_flowers.rt) · 898 checks. Try every subset for every bed of length 0–6 with requests from zero through one beyond its length. Also check both sides of the limit on 20,000 empty sites.

### 345 · Reverse Vowels of a String

[Problem](https://leetcode.com/problems/reverse-vowels-of-a-string/) · [Implementation](src/reverse_vowels.rt) · [Specification](specs/ReverseVowels.antt) · [Invariants](proofs/Invariants/WordsLoops.antt) · [Proof](proofs/Words.antt)

Scan the output slots from the left and search for their vowel replacements from the right. Each cursor crosses each byte at most once. O(n) time and O(1) space beyond the output. Any byte slice. The vowels are the five ASCII vowels in either case.

**Claim**  The output replaces exactly the vowel slots with the reversed vowel subsequence and copies every other byte in place.

**Proof idea**  Filling equates the remaining vowel count with the number of slots still to fill. This proves the backwards search cannot run out. `picked_reverse` shows that selecting vowels commutes with reversal.

**Example**  “hEllo” gives “hollE”.

[Oracle](src/check_reverse_vowels.rt) · 1,350 checks. Look up vowels in a table and consume the collected bytes as a stack. Test all strings over a, X and E through length six, each byte before aE, and all ten vowels together.

### 151 · Reverse Words in a String

[Problem](https://leetcode.com/problems/reverse-words-in-a-string/) · [Implementation](src/words.rt) · [Specification](specs/Words.antt) · [Invariants](proofs/Invariants/WordsLoops.antt) · [Proof](proofs/Words.antt)

Scan from the right and copy each maximal non-space run forwards. Insert a space only between nonempty words. O(n) time and O(1) space beyond the output. Any byte slice. Only ASCII space separates words. Empty and all-space inputs produce empty output.

**Claim**  Reverse the word order, preserve every byte within each word, trim the ends and separate adjacent words by one space.

**Proof idea**  The inner loop keeps the pending word in its original byte order. peel exposes the preceding byte, grow extends the slice at the front, and flush commits a word without creating empty fields.

**Example**  “  the  sky is blue ” gives “blue is sky the”.

[Oracle](src/check_words.rt) · 1,095 checks. Read left to right and prepend completed words. Test all strings over space, a and b through length six, a longer sentence and a case with tabs and non-ASCII bytes.

### 238 · Product of Array Except Self

[Problem](https://leetcode.com/problems/product-of-array-except-self/) · [Implementation](src/products.rt) · [Specification](specs/Products.antt) · [Invariants](proofs/Invariants/ProductsLoops.antt) · [Proof](proofs/Products.antt)

Save exclusive prefix products in the output, then multiply each cell by a running suffix product in reverse order. Signed 32-bit slices. Checked multiplication reports overflow as None outside the promised bounds.

**Claim**  Every returned cell equals the mathematical product after deleting its index. If all prefix, suffix and output products fit signed 32 bits, the function returns the entire exact vector.

**Proof idea**  `split_except` factors the product of the list with one entry removed. At boundary j, Prefixes covers the untouched cells below j and Finished covers the final answers starting at j. `finish_one` shifts that boundary by one without dividing, so zeros need no special case.

**Example**  [-1, 1, 0, -3, 3] gives [0, 0, 9, 0, 0].

[Oracle](src/check_products.rt) · 3,908 checks. Skip each index and multiply the remaining entries directly in 64 bits. Check all arrays of lengths 2–5 over −2 through 2, five extra examples and three overflow cases.

### 334 · Increasing Triplet Subsequence

[Problem](https://leetcode.com/problems/increasing-triplet-subsequence/) · [Implementation](src/main.rt#L270) · [Independent witnesses](proofs/Invariants.antt#L148) |

Two minimum tails. Three strictly increasing indices and values, or no such triple exists.

Why store the pair's own starting index? `[2,3,1,4]` has a late minimum.

### 443 · String Compression

[Problem](https://leetcode.com/problems/string-compression/) · [Implementation](src/compress.rt) · [Specification](specs/Compress.antt) · [Invariants](proofs/Invariants/CodingLoops.antt) · [Proof](proofs/Coding.antt)

Read a maximal run, then overwrite the next output cells with its byte and, for runs longer than one, its decimal length. Mutable byte slices, including empty input and literal digits.

**Claim**  The returned prefix encodes every maximal input run in order and fits inside the original buffer.

**Proof idea**  Encoded records complete runs while Unread protects the unscanned suffix. Rattle’s `last_digit` lemma proves the recursive writer spells each count in order. Its size bound keeps the write cursor behind the read cursor.

**Example**  abbbbbbbbbbbbc becomes ab12c and returns 5.

[Oracle](src/check_compress.rt) · 9,844 checks. Count backwards at each run boundary for every word of length 0 through 8 over three bytes. Check runs of 10, 12 and 2,000 against explicit spellings.

## Two Pointers

### 283 · Move Zeroes

[Problem](https://leetcode.com/problems/move-zeroes/) · [Implementation](src/main.rt#L213) · [Frontier](proofs/Invariants.antt#L120) · [lower bound](proofs/Move.antt#L60) |

Stable in-place compaction. Correct order and the minimum number of single-cell writes for this input.

Why can't any other sequence of single-cell writes use fewer stores? `[0,1,1]` needs only two writes.

### 392 · Is Subsequence

[Problem](https://leetcode.com/problems/is-subsequence/) · [Implementation](src/subseq.rt) · [Matching positions](specs/Subseq.antt) |

Greedy scan. A complete embedding of the first byte string in the second exactly on success.

Must both strings end together? `a` fits in `ab` before the scan reaches `b`.

### 11 · Container With Most Water

[Problem](https://leetcode.com/problems/container-with-most-water/) · [Implementation](src/main.rt#L239) · [Discarded pairs](proofs/Invariants.antt#L138) · [dominance](proofs/Container.antt#L7) |

Two shrinking endpoints. Global optimum over all pairs, with max(0, n − 1) candidate evaluations.

Which whole set of pairs can one comparison eliminate? `[1,2,4,3]` has optimum 4. Dropping the taller side first loses it.

### 1679 · Max Number of K-Sum Pairs

[Problem](https://leetcode.com/problems/max-number-of-k-sum-pairs/) · [Implementation](src/pairs.rt) · [Multiplicities](specs/Pairs.antt) · [invariant](proofs/Invariants.antt#L197) |

Complement counts in a hash map. Maximum number of pairs without reusing occurrences.

Why is a locally unmatchable remainder enough for global optimality here? `[3,3,3]`, k = 6 gives 1. `[1,1,5,5]` gives 2.

## Sliding Window

### 643 · Maximum Average Subarray I

[Problem](https://leetcode.com/problems/maximum-average-subarray-i/) · [Implementation](src/average.rt) · [Specification](specs/Average.antt) · [Invariants](proofs/Invariants/SpansLoops.antt) · [Proof](proofs/Spans.antt)

Roll a signed sum across all width-k windows and return the best sum over k as an exact fraction. Signed 32-bit values and 1 ≤ k ≤ length.

**Claim**  The denominator is k and positive. A width-k window attains the numerator, and every width-k sum is at most that numerator. `dominates` lifts this order to signed rational means. `truncation` proves a separate conversion bound of less than one unit at any positive integer scale.

**Proof idea**  BestSpan stores a winning right endpoint. Since all denominators agree, `next_span` only compares the new sum with the prior winner. Starting with the first full window handles negative averages.

**Example**  [1, 12, −5, −6, 50, 3] with k = 4 returns (51, 4), or 12.75.

[Oracle](src/check_average.rt) · 1,644 checks. Recompute each sum from scratch for every width on all arrays of lengths 1–5 over {−1, 0, 1}, plus two signed-limit cases and a fractional example.

### 1456 · Maximum Number of Vowels in a Substring of Given Length

[Problem](https://leetcode.com/problems/maximum-number-of-vowels-in-a-substring-of-given-length/) · [Implementation](src/vowels.rt) · [Specification](specs/Vowels.antt) · [Invariants](proofs/Invariants/SpansLoops.antt) · [Proof](proofs/Spans.antt)

Subtract the outgoing vowel indicator and add the incoming one at each slide. Byte slices and 1 ≤ k ≤ length. Only a, e, i, o and u count.

**Claim**  Some width-k substring contains exactly the returned number of lowercase ASCII vowels. No such substring contains more.

**Proof idea**  The outgoing lemma uses prefix monotonicity to prove unsigned subtraction safe. Lifting the counts to signed scores lets `next_span` reuse the maximum-average argument.

**Example**  abciiidef with k = 3 returns 3 for iii.

[Oracle](src/check_vowels.rt) · 1,898 checks. Rescan every candidate against a vowel table for every width on all strings of lengths 1–5 over {a, b, u}, all 256 single bytes and one mixed example.

### 1004 · Max Consecutive Ones III

[Problem](https://leetcode.com/problems/max-consecutive-ones-iii/) · [Implementation](src/window.rt) · [Exclusions](specs/Window.antt) · [invariant](proofs/Invariants.antt#L181) |

One shrink per step at most. A feasible interval and an upper bound on all feasible widths.

Can the working window be invalid even when its width is optimal? `[1,1,0]`, k = 0. Save the start of the first two entries.

### 1493 · Longest Subarray of 1's After Deleting One Element

[Problem](https://leetcode.com/problems/longest-subarray-of-1s-after-deleting-one-element/) · [Implementation](src/deletion.rt) · [Specification](specs/Deletion.antt) · [Invariants](proofs/Invariants/SpansLoops.antt) · [Proof](proofs/Spans.antt)

Find the longest interval containing at most one zero with #1004, then subtract one from its width. Nonempty Boolean slices with false denoting zero.

**Claim**  The result is the longest consecutive run of ones obtainable by deleting exactly one input position, even if that position lies outside the run.

**Proof idea**  The hole lemma chooses the unique zero or a spare one. For the reverse bound, `delete_one` clamps an external deletion to the nearer run boundary, giving a competing input window one position wider.

**Example**  [1, 1, 1] returns 2 because one element must be deleted.

[Oracle](src/check_deletion.rt) · 510 checks. Try every deletion and scan the remaining stream for the longest streak on all binary arrays of lengths 1–8.

## Prefix Sum

### 1732 · Find the Highest Altitude

[Problem](https://leetcode.com/problems/find-the-highest-altitude/) · [Implementation](src/altitude.rt) · [Summit](specs/Altitude.antt) |

Signed prefix scan. Highest altitude and earliest point, including the starting zero.

Can a tie move the witness? `[2,-2,2]` reaches 2 twice. Keep point 1.

### 724 · Find Pivot Index

[Problem](https://leetcode.com/problems/find-pivot-index/) · [Implementation](src/pivot.rt) · [Prefix sums](specs/Pivot.antt) · [invariant](proofs/Invariants.antt#L163) |

Two passes with signed prefix sums. The first balanced index, or none exists.

What rules out every earlier pivot when a hit is returned? `[0,0]` has two balanced indices. Return 0.

## Hash Map / Set

### 2215 · Find the Difference of Two Arrays

[Problem](https://leetcode.com/problems/find-the-difference-of-two-arrays/) · [Implementation](src/difference.rt) · [Specification](specs/Difference.antt) · [Invariants](proofs/Invariants/CountsLoops.antt) · [Proof](proofs/Counts.antt)

Build two histograms and filter each list of distinct keys against the opposite table. Two i32 slices, including empty inputs and duplicates.

**Claim**  Each side contains exactly one copy of every value found only on that side and no other values.

**Proof idea**  Counting records a key only on its first visit. Keep balances the output against the unscanned suffix, so each qualifying key survives exactly once.

**Example**  [1, 2, 2, 3] and [2, 4, 4] give [1, 3] and [4].

[Oracle](src/check_difference.rt) · 14,643 checks. Rescan both inputs and outputs for missing, extraneous or repeated values on all pairs of ternary words through length four and two signed edge cases.

### 1207 · Unique Number of Occurrences

[Problem](https://leetcode.com/problems/unique-number-of-occurrences/) · [Implementation](src/unique.rt) · [Specification](specs/Unique.antt) · [Invariants](proofs/Invariants/CountsLoops.antt) · [Proof](proofs/Counts.antt)

Index a second hash table by occurrence count and reject any collision between distinct keys. Any i32 slice, including the empty slice.

**Claim**  Returns true exactly when no two distinct input values occur equally often.

**Proof idea**  Owners connects each claimed count to its original key. A collision supplies two different keys, while completing the scan proves every positive count has a unique owner.

**Example**  [-1, 2, -1, 0, -1, 2] gives true with counts 3, 2 and 1.

[Oracle](src/check_unique.rt) · 124 checks. Compare every pair of unequal values by repeated scans on all ternary words through length four and three extra cases, including 1,000 copies of a single value.

### 1657 · Determine if Two Strings Are Close

[Problem](https://leetcode.com/problems/determine-if-two-strings-are-close/) · [Implementation](src/close.rt) · [Specification](specs/Close.antt) · [Invariants](proofs/Invariants/CountsLoops.antt) · [Proof](proofs/Counts.antt)

Compare the sets of letters, then compare the multisets of their occurrence counts using the same histogram routine. Words encoded as i32 symbols, each of length at most 2,147,483,647 so every count fits in i32.

**Claim**  Returns true exactly when position swaps and global exchanges of two distinct present letters can transform the first word into the second.

**Proof idea**  The preserved lemma proves each operation keeps the alphabet and the multiset of counts. The arrange proof fixes one letter at a time, then `freq_perm` constructs the remaining position swaps.

**Example**  abbccc and caabbb give true after exchanging a with b and then b with c.

[Oracle](src/check_close.rt) · 14,644 checks. For all pairs of ternary words through length four, try the six alphabet permutations, reject any moving an absent letter and match each renamed letter to a free target position. Three longer cases distinguish a cycle, a count mismatch and a missing letter.

### 2352 · Equal Row and Column Pairs

[Problem](https://leetcode.com/problems/equal-row-and-column-pairs/) · [Implementation](src/equal.rt) · [Specification](specs/Equal.antt) · [Invariants](proofs/Invariants/ArraysLoops.antt) · [Proof](proofs/Arrays.antt)

Hash complete rows with multiplicities and look up each column in expected O(n²) time and O(n²) space. Any square u32 grid in row-major order, with side n and exactly n² cells. Zero is allowed.

**Claim**  The result counts all ordered row and column index pairs whose entries agree in order, including duplicates.

**Proof idea**  Histogram equates each lookup to a sum of row indicators. Specialize the map update to one arbitrary key, then `next_pairs` adds its multiplicity for a column.

**Example**  [[3, 2, 1], [1, 7, 6], [2, 7, 7]] has one pair. Its third row equals its second column.

[Oracle](src/check_equal.rt) · 534 checks. Compare each pair element by element on all grids of sides 0–3 over {1, 2} and two larger-alphabet examples. A constant 200 × 200 grid must yield 40,000.

## Stack

### 2390 · Removing Stars From a String

[Problem](https://leetcode.com/problems/removing-stars-from-a-string/) · [Implementation](src/stars.rt) · [Specification](specs/Stars.antt) · [Invariants](proofs/Invariants/ReductionsLoops.antt) · [Proof](proofs/Reductions.antt)

Push ordinary bytes and pop one survivor for each star. Byte strings with 42 as the star. An unmatched star is ignored.

**Claim**  The output has no stars and follows from legal adjacent byte-star cancellations, with unmatched leading stars discarded.

**Proof idea**  Editing relates the whole input to the stack followed by the unread suffix. In `erase_pair`, `top_split` exposes the last surviving byte and Plain rules out erasing another star.

**Example**  `leet**co*de` → `lecde`

[Oracle](src/check_stars.rt) · 9,843 checks. Count pending erasures from right to left on every string of length 0–8 over a, b and star, plus two edge cases.

### 735 · Asteroid Collision

[Problem](https://leetcode.com/problems/asteroid-collision/) · [Implementation](src/asteroids.rt) · [Specification](specs/Asteroids.antt) · [Invariants](proofs/Invariants/ReductionsLoops.antt) · [Proof](proofs/Reductions.antt)

Keep a stack of survivors. A larger incoming asteroid can pop several opponents before it settles. Nonzero signed 32-bit integers. Positive moves right and negative moves left.

**Claim**  A sequence of legal adjacent collisions reaches the output, which has no adjacent pair moving toward each other.

**Proof idea**  Drifting keeps the incoming asteroid in the unread suffix while it wins. Each such win shortens the stack. The sign of the sum compares opposing sizes safely even at the minimum signed integer.

**Example**  [10, 2, −5] → [10]

[Oracle](src/check_asteroids.rt) · 5,464 checks. Rescan for the first collision after each removal on every list of length 0–6 over −2, −1, 1 and 2, plus three edge cases.

### 394 · Decode String

[Problem](https://leetcode.com/problems/decode-string/) · [Implementation](src/decode.rt) · [Specification](specs/Decode.antt) · [Invariants](proofs/Invariants/CodingLoops.antt) · [Proof](proofs/Coding.antt)

Save a prefix and count on each opening bracket. At the matching close, append that many copies of the inner text to the suspended prefix. Lowercase ASCII literals, concatenation and nested bracket groups with decimal counts from 1 through 300. The code materializes the expansion. The theorem assumes sufficient memory. The largest runtime example expands to 100,000 bytes.

**Claim**  For every parse of the input under Expands, the returned bytes equal its full expansion.

**Proof idea**  Prove phrase with an arbitrary stack, output prefix and remaining input. That lets the induction handle a nested body while preserving the outer context. `read_count` uses the decimal value bound to show that valid prefixes never need clipping.

**Example**  3[a2[c]] expands to accaccacc.

[Oracle](src/check_decode.rt) · 4,665 checks. Generate every sequence of one to four tokens from a, b, 1[a], 1[b], 2[a] and 2[b] with its expected bytes. Test each directly and under two wrappers, plus three decimal cases reaching 100,000 output bytes.

## Queue

### 933 · Number of Recent Calls

[Problem](https://leetcode.com/problems/number-of-recent-calls/) · [Implementation](src/recent.rt) · [Specification](specs/Recent.antt) · [Invariants](proofs/Invariants/QueuesLoops.antt) · [Proof](proofs/Queues.antt)

Evict expired timestamps from a deque, append t and return its length. Each ping enters once and leaves at most once. A fresh RecentCounter followed by strictly increasing positive u32 timestamps.

**Claim**  Each ping counts every request in [t − 3000, t] and preserves exactly those timestamps for the next call.

**Proof idea**  History relates the deque to the full stream. The refilter lemma proves that a timestamp discarded earlier can never reenter the window.

**Example**  Pings at 1, 100, 3001 and 3002 return 1, 2, 3 and 3.

[Oracle](src/check_recent.rt) · 16,150 checks. Rescan every prefix of 1,024 six-ping streams with gaps 1, 2999, 3000 or 3001. Check 10,000 consecutive pings and six edge calls through the u32 maximum.

### 649 · Dota2 Senate

[Problem](https://leetcode.com/problems/dota2-senate/) · [Implementation](src/senate.rt) · [Specification](specs/Senate.antt) · [Invariants](proofs/Invariants/QueuesLoops.antt) · [Proof](proofs/Queues.antt)

Queue each party’s turn times. The earlier head bans the other and returns one round later. 1 to 10,000 seats in voting order. True means Radiant and false means Dire.

**Claim**  The result identifies the surviving party when every senator bans the next opposing speaker. Game-theoretic optimality is outside the proof.

**Proof idea**  Match keeps the two ordered schedules disjoint within one revolution. The advance lemma places the surviving senator beyond all pending turns. Each ban shortens the combined queues.

**Example**  RDD gives Dire. R bans the first D, then the second D bans R before its next turn.

[Oracle](src/check_senate.rt) · 1,023 checks. Play literal rounds on fixed seats, scanning cyclically for a live opponent, for every lineup through nine seats. Also check 10,000 alternating seats.

## Linked List

### 2095 · Delete the Middle Node of a Linked List

[Problem](https://leetcode.com/problems/delete-the-middle-node-of-a-linked-list/) · [Implementation](src/middle.rt) · [Specification](specs/Middle.antt) · [Invariants](proofs/Invariants/ChainsLoops.antt) · [Proof](proofs/Chains.antt)

Count nodes, reverse the first half, skip one node and reverse the prefix back onto the tail. At most 100,000 nodes with i32 values.

**Claim**  Removes exactly the node at zero-based index ⌊n/2⌋ and preserves the order of all other values. Empty input stays empty.

**Proof idea**  Half records how to reconstruct the input from a reversed prefix and a suffix. The cut lemma turns this equation into take and drop facts so `remove_node` can skip one position.

**Example**  [1, 3, 4, 7, 1, 2, 6] → [1, 3, 4, 1, 2, 6]

[Oracle](src/check_middle.rt) · 1,095 checks. Filter an array by index for every list of length 0–6 over {1, 2, 3}, plus a seven-node example and signed extremes.

### 328 · Odd Even Linked List

[Problem](https://leetcode.com/problems/odd-even-linked-list/) · [Implementation](src/odd_even.rt) · [Specification](specs/OddEven.antt) · [Invariants](proofs/Invariants/ChainsLoops.antt) · [Proof](proofs/Chains.antt)

Move pairs into two reversed chains, then restore their order and join them using the original boxes. Any finite chain of i32 values, including the empty chain.

**Claim**  Returns the values at odd one-based positions followed by the values at even positions, preserving order within both groups.

**Proof idea**  Buckets completes each reversed group with the matching positions from the unread suffix. Moving a pair leaves both completed sequences unchanged. A final singleton belongs to the odd group.

**Example**  [2, 1, 3, 5, 6, 4, 7] → [2, 3, 6, 7, 1, 5, 4]

[Oracle](src/check_odd_even.rt) · 1,094 checks. Scatter values to their final array slots for every list of length 0–6 over {−1, 0, 1} and one seven-node list with distinct values.

### 206 · Reverse Linked List

[Problem](https://leetcode.com/problems/reverse-linked-list/) · [Implementation](src/reverse.rt) · [Reversal invariant](proofs/Invariants/ReverseLoops.antt) |

Reverse links in one pass. Exact reverse order on an owned chain.

What must survive overwriting a link? On `[1,2,3]`, preserve the suffix `[2,3]` and move 1 into the reversed prefix.

### 2130 · Maximum Twin Sum of a Linked List

[Problem](https://leetcode.com/problems/maximum-twin-sum-of-a-linked-list/) · [Implementation](src/twin.rt) · [Specification](specs/Twin.antt) · [Invariants](proofs/Invariants/ChainsLoops.antt) · [Proof](proofs/Chains.antt)

Reverse the first half with `split_middle`, then scan both chains outward from the center and track the largest i64 sum. Even lengths 2–100,000 with any i32 values, including negatives.

**Claim**  Some pair at indices i and n−1−i attains the result, and every twin sum is at most the result.

**Proof idea**  Facing connects each remaining pair to its original index. Champions carries a maximizing index for the visited pairs. The initial sentinel is possible only before the first pair, so the final result must be attained.

**Example**  [4, 2, 2, 3] → 7

[Oracle](src/check_twin.rt) · 823 checks. Scan mirrored array entries from the ends for all lengths 2, 4 and 6 over {−1, 2, 5}, plus four cases covering signed extremes, a tie and an outer winner.

## Binary Tree - DFS

### 104 · Maximum Depth of Binary Tree

[Problem](https://leetcode.com/problems/maximum-depth-of-binary-tree/) · [Implementation](src/depth.rt) · [Specification](specs/Depth.antt) · [Invariants](proofs/Invariants/TreeLoops.antt) · [Proof](proofs/Tree.antt)

Visit both subtrees and add one to the larger depth. Binary trees with i32 values and fewer than 2⁶⁴ nodes.

**Claim**  The result is the maximum number of nodes on a root-to-leaf path, or zero for an empty tree.

**Proof idea**  The Path constructors require a positive child length. This prevents a missing child from ending a path at an internal node. The reaches lemma selects an actual leaf and bounded covers every rival path.

**Example**  [3, 9, 20, null, null, 15, 7] has depth 3.

[Oracle](src/check_depth.rt) · 677 checks. Read the level of the last occupied array slot for every binary tree shape of depth at most four.

### 872 · Leaf-Similar Trees

[Problem](https://leetcode.com/problems/leaf-similar-trees/) · [Implementation](src/leaves.rt) · [Specification](specs/Leaves.antt) · [Invariants](proofs/Invariants/PathsLoops.antt) · [Proof](proofs/Paths.antt)

Append leaf labels to two buffers in left-to-right depth-first order, then compare the buffers. Binary trees with signed 32-bit labels, including empty trees.

**Claim**  The result is true exactly when the leaf sequences agree, including order and repetitions.

**Proof idea**  The order clause on collect preserves any existing prefix. After processing the left child, `append_assoc` makes that prefix available to the right child.

**Example**  [1,2,3] and [9,7,3,null,2] both have leaves [2,3], so the result is true.

[Oracle](src/check_leaves.rt) · 363 checks. Compare sentinel-prefixed binary encodings for all 361 ordered pairs of binary-labeled trees up to two levels. Add a pair with unequal depths and a negative leaf, then a pair that differs only at its third leaf.

### 1448 · Count Good Nodes in Binary Tree

[Problem](https://leetcode.com/problems/count-good-nodes-in-binary-tree/) · [Implementation](src/good.rt) · [Specification](specs/Good.antt) · [Invariants](proofs/Invariants/TreeLoops.antt) · [Proof](proofs/Tree.antt)

Pass the running maximum down each branch and count ties as good. Binary trees with i32 values and fewer than 2⁶⁴ nodes, including the empty tree.

**Claim**  Count exactly those nodes whose value is at least every ancestor value, including the root by vacuity.

**Proof idea**  Represents proves that comparing any value to one maximum is equivalent to comparing it to every ancestor. The `raise_max` and `keep_max` lemmas maintain that equivalence when descending.

**Example**  [3, 1, 4, 3, null, 1, 5] has 4 good nodes. The second 3 ties the root.

[Oracle](src/check_good.rt) · 7,205 checks. Walk from each occupied slot back through every ancestor. Cover all trees of depth at most three over −1, 0 and 1, plus a tree containing both i32 extremes.

### 437 · Path Sum III

[Problem](https://leetcode.com/problems/path-sum-iii/) · [Implementation](src/pathsum.rt) · [Specification](specs/PathSum.antt) · [Invariants](proofs/Invariants/PathsLoops.antt) · [Proof](proofs/Paths.antt)

Count prefix sums on the active branch in a hash map and restore each count on return. Expected linear time. At most 1,000 nodes with signed 32-bit labels and target. Prefix sums use 64 bits.

**Claim**  Count every nonempty downward path whose labels sum to the target, with each start and end counted separately.

**Proof idea**  `add_start` proves that inserting one prefix adds exactly the paths starting at the current node. The restore clause keeps the left branch’s counts out of the right branch.

**Example**  [0,0,0] with target 0 gives 5 paths, three singletons and two edges.

[Oracle](src/check_pathsum.rt) · 50,429 checks. Walk upward from every endpoint on all 7,204 trees up to three levels labeled −1, 0 or 1. Test targets −3 through 3 and add a path that sums to 2³².

### 1372 · Longest ZigZag Path in a Binary Tree

[Problem](https://leetcode.com/problems/longest-zigzag-path-in-a-binary-tree/) · [Implementation](src/zigzag.rt) · [Specification](specs/Zigzag.antt) · [Invariants](proofs/Invariants/TreeLoops.antt) · [Proof](proofs/Tree.antt)

Compute the longest left-first and right-first paths at each node and the best path anywhere below or at that node. Binary trees with i32 values and fewer than 2⁶⁴ nodes.

**Claim**  The result is the maximum edge count of a downward path with alternating directions, or zero for an empty tree.

**Proof idea**  Rooted records which direction must come next. Anywhere permits a start in either subtree. The attain lemma selects a witness with `choose_feasible` and bound rules out longer paths.

**Example**  A chain going left, left, right, left, right has a longest ZigZag of 4 edges starting at the root’s child.

[Oracle](src/check_zigzag.rt) · 678 checks. Read successive direction bits upward from each endpoint for all shapes of depth at most four, plus a longer chain whose optimum starts below the root.

### 236 · Lowest Common Ancestor of a Binary Tree

[Problem](https://leetcode.com/problems/lowest-common-ancestor-of-a-binary-tree/) · [Implementation](src/ancestor.rt) · [Specification](specs/Ancestor.antt) · [Invariants](proofs/Invariants/PathsLoops.antt) · [Proof](proofs/Paths.antt)

In one postorder traversal, return two presence flags and a candidate ancestor. Stop once one child contains both labels. Unique signed 32-bit labels identify nodes. A node can be its own ancestor.

**Claim**  Return the lowest common ancestor’s label if both queries occur, or None if either is absent.

**Proof idea**  Lowest records the descent to a subtree containing both queries. Missing on each child rules out every proper descendant as a common ancestor.

**Example**  In [3,5,1,6,2], queries 5 and 2 give 5.

[Oracle](src/check_ancestor.rt) · 1,274 checks. Climb parent indices until they meet for all 49 ordered queries on each of 26 tree shapes up to three levels. Include missing and identical queries.

## Binary Tree - BFS

### 199 · Binary Tree Right Side View

[Problem](https://leetcode.com/problems/binary-tree-right-side-view/) · [Implementation](src/right.rt) · [Specification](specs/Right.antt) · [Invariants](proofs/Invariants/LevelsLoops.antt) · [Proof](proofs/Levels.antt)

Traverse left before right and overwrite one slot per depth. O(n) time and O(h) space including recursion. Boxed binary trees of i32 values with fewer than 2⁶⁴ nodes, including empty trees. Values widen to i128.

**Claim**  The result contains exactly one value per occupied level, in depth order. Each value ends that level’s left-to-right list.

**Proof idea**  Fold tracks both occupancy and contents. The join lemma concatenates each left row before its right row, so the final overwrite leaves the rightmost node even when its sibling subtree is deeper.

**Example**  [1, 2, 3, null, 5] gives [1, 3, 5].

[Oracle](src/check_right.rt) · 7,205 checks. Read heap slots from the right on all nonempty trees of height at most three over −1, 0, 1. Also check the empty tree and an i32 boundary case.

### 1161 · Maximum Level Sum of a Binary Tree

[Problem](https://leetcode.com/problems/maximum-level-sum-of-a-binary-tree/) · [Implementation](src/level.rt) · [Specification](specs/Level.antt) · [Invariants](proofs/Invariants/LevelsLoops.antt) · [Proof](proofs/Levels.antt)

Add into one i128 slot per depth, then scan for strict improvements. O(n) time and O(h) space including recursion. Nonempty boxed binary trees of i32 values with fewer than 2⁶⁴ nodes.

**Claim**  The returned one-based level has the greatest signed sum of all occupied levels and is the smallest level achieving it.

**Proof idea**  Reuse Fold with addition. Best bounds all sums seen and strictly bounds every earlier sum, giving First (Wins t) even on all-negative trees or tied levels.

**Example**  [−3, −1, −1, −2] gives level 2. The sums are −3, −2, −2.

[Oracle](src/check_level.rt) · 7,204 checks. Compare the three horizontal sums directly on all nonempty trees of height at most three over −1, 0, 1, plus an i32 overflow boundary case.

## Binary Search Tree

### 700 · Search in a Binary Search Tree

[Problem](https://leetcode.com/problems/search-in-a-binary-search-tree/) · [Implementation](src/bst.rt) · [Specification](specs/Bst.antt) · [Invariants](proofs/Invariants/BstLoops.antt)

Compare the key at each node and follow one child. Borrow the matching subtree in O(h) time for height h. Strict binary search trees with signed 32-bit keys, including the empty tree.

**Claim**  The result is the complete subtree rooted at the key, or Empty exactly when the key is absent.

**Proof idea**  At records the entire subtree at a matching node. Ordered rules out a match in the skipped child, so a failed recursive search proves absence from the whole tree.

**Example**  Searching [4,2,7,1,3] for 2 returns [2,1,3].

[Oracle](src/check_bst.rt) · 27,342 checks. Scan both branches without using order and compare every node of the returned subtree. Try seven probes for each insertion sequence of length 0 through 5 over five keys including both i32 limits.

### 450 · Delete Node in a BST

[Problem](https://leetcode.com/problems/delete-node-in-a-bst/) · [Implementation](src/delete.rt) · [Specification](specs/Delete.antt) · [Invariants](proofs/Invariants/BstLoops.antt)

Find the key and attach its right subtree after the rightmost node of its left subtree. Reuse the boxes along the path in O(h) time for height h. Strict binary search trees with signed 32-bit keys, including the empty tree.

**Claim**  The output remains strictly ordered and contains exactly the original keys other than the target. An absent target leaves the tree unchanged.

**Proof idea**  Before says every left key precedes every right key. Joined uses that separation to preserve order and both directions of membership as the right spine is rebuilt.

**Example**  Deleting 3 from [5,3,6,2,4,null,7] yields [5,2,6,null,4,null,7].

[Oracle](src/check_delete.rt) · 27,342 checks. Split the expected sorted set around each output node and check that empty children cover no remaining keys. Compare full shapes for misses. Try seven probes per insertion sequence of length 0 through 5 over five keys.

## Graphs - DFS

### 841 · Keys and Rooms

[Problem](https://leetcode.com/problems/keys-and-rooms/) · [Implementation](src/rooms.rt) · [Queue closure](specs/Rooms.antt) |

Mark on enqueue. Paths from room 0 to every room, or a witness with no such path.

What turns an unseen room into an unreachable one? `[[1],[2],[]]` needs the second queue entry to reach room 2.

### 547 · Number of Provinces

[Problem](https://leetcode.com/problems/number-of-provinces/) · [Implementation](src/provinces.rt) · [Specification](specs/Provinces.antt) · [Invariants](proofs/Invariants/ComponentsLoops.antt) · [Proof](proofs/Components.antt)

Quick-find relabels the larger representative on each successful union. At most n−1 full relabelings keep the matrix scan O(n²). At most 200 rows. A nonzero entry for an in-range city gives an undirected edge. Missing entries are absent.

**Claim**  The result counts exactly the least-numbered cities of the connected components.

**Proof idea**  Labels connects each city to a representative no larger than itself. The closed lemma lifts equality on scanned edges to entire paths, so Tally counts exactly one leader per component.

**Example**  [[1,1,0],[1,1,0],[0,0,1]] gives 2.

[Oracle](src/check_provinces.rt) · 66 checks. Warshall closure on all 64 undirected graphs with four cities, plus zero cities and 200 isolated cities.

### 1466 · Reorder Routes to Make All Paths Lead to the City Zero

[Problem](https://leetcode.com/problems/reorder-routes-to-make-all-paths-lead-to-the-city-zero/) · [Implementation](src/routes.rt) · [Specification](specs/Routes.antt) · [Invariants](proofs/Invariants/ComponentsLoops.antt) · [Proof](proofs/Components.antt)

Breadth-first search from city zero counts outward roads on first discovery. Each road is scanned twice. 1 to 50,000 cities. Encode u → v by (v, 1) in row u and (u, 0) in row v. Tree requires connectivity and every road to be a bridge.

**Claim**  On a tree the count is the attainable minimum number of road reversals that let every city drive to zero.

**Proof idea**  Erasing flags reuses the Rooms queue proof. Built constructs a flip plan. The forced lemma reads any rival route backwards to its first entry into a city, and `unique_entry` uses the bridge property to identify the same road.

**Example**  Roads 0 → 1, 2 → 1 and 2 → 3 give 2. Reverse 0 → 1 and 2 → 3.

[Oracle](src/check_routes.rt) · 130 checks. Enumerate reversal subsets and relax directed reachability on all 128 oriented four-city trees, plus a singleton and an outward chain of 50,000 cities.

### 399 · Evaluate Division

[Problem](https://leetcode.com/problems/evaluate-division/) · [Implementation](src/division.rt) · [Specification](specs/Division.antt) · [Invariants](proofs/Invariants/DivisionLoops.antt) · [Proof](proofs/Division.antt)

DFS scans equations in both directions and appends exact ratio factors on return. One query on variable IDs 0–39. Each equation supplies a positive u64 numerator and denominator. Invalid edges are ignored. The empty product is one.

**Claim**  Some carries a path whose positive product equals the queried ratio for every consistent positive integer assignment. None rules out a path from a known source. For a successful query, `scaled_answer` bounds the error of truncating the path product to any positive integer scale by less than one unit at that scale.

**Proof idea**  Scan closes each newly marked vertex except the active one. On failure, blocked follows any proposed path through the closed set to a contradiction. On success, certify multiplies cross-product equalities along the path.

**Example**  Given a/b = 2/3 and c/b = 5/7, a/c returns [(7,5), (2,3)], whose product is 14/15.

[Oracle](src/check_division.rt) · 16,389 checks. All 512 directed graphs on three variables, two assignments and 16 queries each. Check connectivity in at most two hops and compare products by cross multiplication. A branching example also checks the factors in reverse path order. Five more queries cover cycles, disjoint components, invalid edges and a 20-edge reciprocal chain.

## Graphs - BFS

### 1926 · Nearest Exit from Entrance in Maze

[Problem](https://leetcode.com/problems/nearest-exit-from-entrance-in-maze/) · [Implementation](src/maze.rt) · [Specification](specs/Maze.antt) · [Invariants](proofs/Invariants/MazeLoops.antt) · [Proof](proofs/Grid.antt)

Run the shared grid BFS and take the smallest positive label on an open boundary cell. Row-major grid of up to 10,000 cells and 1 to 100 columns. Mark the entrance 2, open cells 1 and walls 0.

**Claim**  For Some(s), the proof exhibits a route of length s to an exit and shows that no escape is shorter. None rules out every escape route.

**Proof idea**  Grid.Sound gives a route for each positive label. The `last_leg` lemma discards any prefix before the final entrance visit, so Grid.Shortest bounds even routes that revisit the entrance. Nearest tracks the best reachable exit in the scanned prefix.

**Example**  With three columns, rows [0, 0, 0], [2, 1, 1], [0, 0, 0] give Some(2). The entrance lies on the border and cannot count as an exit.

[Oracle](src/check_maze.rt) · 2,310 checks. Synchronous reachability on all 2,304 single-entrance 3×3 boards, plus six cases including a seven-step detour and a full 100×100 grid.

### 994 · Rotting Oranges

[Problem](https://leetcode.com/problems/rotting-oranges/) · [Implementation](src/grid.rt) · [Walks](specs/Grid.antt) · [invariant](proofs/Invariants/MazeLoops.antt#L24) |

Multi-source BFS. Earliest minute all fresh cells are reached, or no such minute exists.

How do queue order and the edges already scanned bound the time of every path? `[[2,1,1,2]]` finishes in one minute. `[[0,2],[1,0]]` is impossible.

## Heap / Priority Queue

### 215 · Kth Largest Element in an Array

[Problem](https://leetcode.com/problems/kth-largest-element-in-an-array/) · [Implementation](src/kth.rt) · [Specification](specs/Kth.antt) · [Invariants](proofs/Invariants/SelectionLoops.antt) · [Proof](proofs/Selection.antt)

Partition the slice in place with `select_nth_unstable` at index n − k. Nonempty i32 slices and one-based ranks 1 through n.

**Claim**  The result is an occurrence in a permutation of the input. All entries on its left are at most the result, and exactly k − 1 entries on its right are at least the result.

**Proof idea**  Rank uses the partition itself as a witness. Permᴰ preserves multiplicity and the weak inequalities allow equal values on both sides of the selected occurrence.

**Example**  [3, 2, 1, 5, 6, 4] with k = 2 returns 5.

[Oracle](src/check_kth.rt) · 6,022 checks. Check the partition and match each occurrence to the original. Count entries strictly greater than and at least as large as the answer in the original input. Check all ranks of every array of length 1 through 6 over −1, 0, 1, all ranks of an array with repeated i32 extrema, and the example.

### 2336 · Smallest Number in Infinite Set

[Problem](https://leetcode.com/problems/smallest-number-in-infinite-set/) · [Implementation](src/infinite.rt) · [Specification](specs/Infinite.antt) · [Invariants](proofs/Invariants/SelectionLoops.antt) · [Proof](proofs/Selection.antt)

Track removals in a growing byte vector. Scan from a cursor on pop and rewind it in constant time when restoring an earlier value. Positive usize arguments. The model includes all positive integers beyond the stored prefix.

**Claim**  The set starts with every positive integer. Pop returns and removes its least member. Add-back makes the requested number present. Both preserve membership of every other number and maintain the cursor invariant.

**Proof idea**  Skipped rules out every positive integer through the cursor. At the end of the stored prefix, Present supplies the implicit next member. First combines these facts to justify the pop.

**Example**  Pop twice, add 1 back twice, then pop twice more. The four pops return 1, 2, 1, 3.

[Oracle](src/check_infinite.rt) · 4,097 checks. Replay each candidate’s last operation on all six-step traces of pop and add-back of 1, 2 or 3, then check four more pops per trace. A long trace covers 1,000 consecutive pops, duplicate restores, and adding usize::MAX.

### 2542 · Maximum Subsequence Score

[Problem](https://leetcode.com/problems/maximum-subsequence-score/) · [Implementation](src/score.rt) · [Specification](specs/Score.antt) · [Invariants](proofs/Invariants/RankingLoops.antt) · [Proof](proofs/Ranking.antt)

Sort pairs by decreasing second value. Score each pair with the largest k − 1 previous contributions, then evict the smallest contribution from the heap. A mutable slice of paired u32 values and 1 ≤ k ≤ n. The score uses u128.

**Claim**  The result is attained by k distinct input positions and bounds every such sum times minimum. Sorting preserves the input pairs with multiplicities.

**Proof idea**  Tracks matches every shorter selection with a heap selection of at least its sum. If it used the evicted minimum, augment replaces it with an omitted survivor. The next pair fixes the multiplier.

**Example**  For [(1, 2), (3, 1), (3, 3), (2, 4)] and k = 3, indices 0, 2 and 3 give (1 + 3 + 2) × 2 = 12.

[Oracle](src/check_score.rt) · 18,557 checks. Enumerate all index subsets before sorting for every length 1 through 5 over five pairs and every k, plus the example and a maximal-value case. Check decreasing multiplier order with ties and match distinct source occurrences.

### 2462 · Total Cost to Hire K Workers

[Problem](https://leetcode.com/problems/total-cost-to-hire-k-workers/) · [Implementation](src/hire.rt) · [Specification](specs/Hire.antt) · [Invariants](proofs/Invariants/RankingLoops.antt) · [Proof](proofs/Ranking.antt)

Keep both candidate windows in one heap ordered by cost then original index. Expose the next worker on the chosen side while the middle is nonempty. At most 2³² − 1 u32 costs, 1 ≤ candidates ≤ n and 0 ≤ k ≤ n. The total uses u64.

**Claim**  The result is the total for k legal hires. Each session takes the cheapest eligible worker, breaking ties at the smallest remaining index.

**Proof idea**  Sessions records the eligible indices and the untouched interval. Expose adds one neighbour only while that interval is nonempty. Original indices preserve relative order after deletion, so winner resolves ties correctly.

**Example**  For [2, 0, 4, 2], k = 2 and candidates = 1, the left 2 wins the tie and exposes 0. The total is 2.

[Oracle](src/check_hire.rt) · 33,901 checks. Scan both ends of the remaining row and compact after each hire. Test all ternary rows of length 1 through 6, all positive k and window sizes, and four edge cases.

## Binary Search

### 374 · Guess Number Higher or Lower

[Problem](https://leetcode.com/problems/guess-number-higher-or-lower/) · [Implementation](src/guess.rt) · [Specification](specs/Guess.antt) · [Invariants](proofs/Invariants/OrderLoops.antt) · [Proof](proofs/Order.antt)

Query a simulated judge at the midpoint and keep the half containing the hidden number. u32 upper limit n and hidden number in [1, n].

**Claim**  The answer equals the hidden number and uses at most ⌈log₂ n⌉ in-range queries. Each judge call increments the counter once. For n > 1 the reported count must be positive.

**Proof idea**  Budget tracks gaps between candidates. The halve lemma keeps (hi − lo) × 2^calls below n, so the last nonempty gap pays for the last query.

**Example**  For n = 10 and pick = 6 the judge sees 5, 8, 7 and 6. The result is (6, 4).

[Oracle](src/check_guess.rt) · 8,259 checks. Compare with every hidden number for n from 1 through 128 and three picks at u32::MAX. Count the bits in n − 1 to check the query budget. Check the exact count for powers of two and for the example.

### 2300 · Successful Pairs of Spells and Potions

[Problem](https://leetcode.com/problems/successful-pairs-of-spells-and-potions/) · [Implementation](src/spells.rt) · [Specification](specs/Spells.antt) · [Invariants](proofs/Invariants/OrderLoops.antt) · [Proof](proofs/Order.antt)

Sort potions in place once and binary search for each spell’s first successful product. u32 strengths and a u64 threshold, including zeros and empty inputs.

**Claim**  Each entry counts all successful potion occurrences in the original input, in spell order.

**Proof idea**  Partition excludes hits before lo and proves every entry from hi succeeds. At convergence `suffix_count` turns the remaining suffix length into a direct count, and `count_moves` transports it across sorting.

**Example**  Spells [5, 1, 3], potions [2, 1, 2, 4] and threshold 6 give [3, 0, 3].

[Oracle](src/check_spells.rt) · 3,754 checks. Scan all products directly for every potion list of length 0 to 4 over 0 to 3 and thresholds 0 to 10, plus empty spells and extreme products. Rank the original potions to check the sorted slice, including duplicates.

### 162 · Find Peak Element

[Problem](https://leetcode.com/problems/find-peak-element/) · [Implementation](src/peak.rt) · [Inward slopes](specs/Peak.antt) |

Binary search on slopes. A strict local peak for a nonempty array with unequal neighbors.

Can the search discard a higher peak? `[5,1,2,3]` can return 3. The peak at 0 is higher.

### 875 · Koko Eating Bananas

[Problem](https://leetcode.com/problems/koko-eating-bananas/) · [Implementation](src/koko.rt) · [Schedules](specs/Koko.antt) |

Binary search on rate. Minimum positive speed over legal allocations of hours.

Why round separately for each pile? `[3,3]` in 3 hours needs rate 3. Rate 2 takes 4 hours.

## Backtracking

### 17 · Letter Combinations of a Phone Number

[Problem](https://leetcode.com/problems/letter-combinations-of-a-phone-number/) · [Implementation](src/letters.rt) · [Specification](specs/Letters.antt) · [Invariants](proofs/Invariants/EnumerationLoops.antt) · [Proof](proofs/Enumeration.antt)

Scan for invalid digits before enumerating any prefixes. Traverse keypad letters in order, extending one prefix and copying it only at leaves. Byte slices with ASCII digits 2 through 9. Words are lowercase ASCII byte vectors. For valid input the output grows exponentially. The exhaustive tests cover the judge’s length limit of four.

**Claim**  The output equals the ordered Cartesian product of the keypad groups. Empty input and inputs with an invalid digit give no words.

**Proof idea**  The loop invariant joins the words already emitted to the unvisited blocks. `emit_block` splits off the next letter’s entire block and `undo_push` restores the prefix for its siblings.

**Example**  23 gives ad, ae, af, bd, be, bf, cd, ce, cf.

[Oracle](src/check_letters.rt) · 4,685 checks. Check the count and decode every output index in mixed radix on all 4,681 valid strings of length 0 through 4 and four invalid inputs, including a long valid prefix followed by 0.

### 216 · Combination Sum III

[Problem](https://leetcode.com/problems/combination-sum-iii/) · [Implementation](src/combinations.rt) · [Specification](specs/Combinations.antt) · [Invariants](proofs/Invariants/EnumerationLoops.antt) · [Proof](proofs/Enumeration.antt)

Take or skip each digit in increasing order, passing the remaining count and sum down the search tree. Any usize pair k and n. Zero slots and zero sum give one empty row.

**Claim**  The rows equal the power set of digits 1 through 9 filtered by size k and sum n, in lexicographic order.

**Proof idea**  `pruning_exact` connects the budgeted search to the full power set. `select_take` proves that a discarded branch contains no qualifying row, and `undo_push` preserves the prefix for the skip branch.

**Example**  k = 3 and n = 9 give [1, 2, 6], [1, 3, 5], [2, 3, 4].

[Oracle](src/check_combinations.rt) · 671 checks. Scan all 512 subset masks in descending order, comparing each matching row for every k from 0 through 10 and n from 0 through 60.

## DP - 1D

### 1137 · N-th Tribonacci Number

[Problem](https://leetcode.com/problems/n-th-tribonacci-number/) · [Implementation](src/tribonacci.rt) · [Specification](specs/Tribonacci.antt) · [Invariants](proofs/Invariants/RecurrencesLoops.antt) · [Proof](proofs/Recurrences.antt)

Shift three consecutive terms in O(n) time and O(1) space. 0 ≤ n ≤ 37.

**Claim**  Return the exact nth term of the Tribonacci sequence starting at 0, 1, 1.

**Proof idea**  Triple ties the registers to indices i through i + 2. The slide lemma shifts that window, while advance proves their sum can at most double, keeping it below the u64 limit.

**Example**  n = 4 gives 4.

[Oracle](src/check_tribonacci.rt) · 38 checks. Tabulate every term using the difference of successive equations, T(k) = 2T(k−1) − T(k−4) for k ≥ 4.

### 746 · Min Cost Climbing Stairs

[Problem](https://leetcode.com/problems/min-cost-climbing-stairs/) · [Implementation](src/stairs.rt) · [Last jump](specs/Stairs.antt) |

Two rolling costs. Least total paid by any legal climb to the top.

When does a jump incur its cost? `[10,15,20]` costs 15 by starting at step 1.

### 198 · House Robber

[Problem](https://leetcode.com/problems/house-robber/) · [Implementation](src/rob.rt) · [Selections](specs/Rob.antt) · [invariant](proofs/Invariants.antt#L173) |

Two rolling totals. An attainable maximum over every legal selection of houses.

Why does a bound on both prefixes cover every legal selection? `[2,1,1,2]` gives 4. Neither parity achieves it.

### 790 · Domino and Tromino Tiling

[Problem](https://leetcode.com/problems/domino-and-tromino-tiling/) · [Implementation](src/tiling.rt) · [Specification](specs/Tiling.antt) · [Invariants](proofs/Invariants/RecurrencesLoops.antt) · [Proof](proofs/Recurrences.antt)

Keep three residues in O(n) time and O(1) space. 0 ≤ n ≤ 1000, including the empty board.

**Claim**  Return the number of completions of an empty 2 × n board under the four column masks for dominoes and L trominoes, modulo 1,000,000,007.

**Proof idea**  The eliminate lemma removes partial column states to derive F(i + 3) = 2F(i + 2) + F(i). The shift proof then applies the shared slide lemma to residues.

**Example**  A 2 × 3 board has 5 tilings.

[Oracle](src/check_tiling.rt) · 1,001 checks. For each width, sum over possible last blocks without an internal vertical cut. Widths 1 and 2 have one form each and every larger width has two.

## DP - Multidimensional

### 62 · Unique Paths

[Problem](https://leetcode.com/problems/unique-paths/) · [Implementation](src/paths.rt) · [Specification](specs/Paths.antt) · [Invariants](proofs/Invariants/RecurrencesLoops.antt) · [Proof](proofs/Recurrences.antt)

Multiply and divide along the shorter dimension in O(min(m, n)) time and O(1) space. 1 ≤ m, n ≤ 100. The problem guarantees at most 2,000,000,000 paths.

**Claim**  Count paths moving only down or right, capped at 2,000,000,001. The count is exact throughout the promised answer range.

**Proof idea**  Split paths by their last move. The balance identity yields `next_count` and proves the division is exact. The monotone lemma justifies returning early once the count exceeds the promised maximum.

**Example**  A 3 × 7 grid has 28 paths.

[Oracle](src/check_paths.rt) · 10,000 checks. Fill a capped Pascal row by addition for every rectangle through 100 × 100.

### 1143 · Longest Common Subsequence

[Problem](https://leetcode.com/problems/longest-common-subsequence/) · [Implementation](src/lcs.rt) · [Diagonal bound](specs/Lcs.antt) |

One rolling row. Maximum length over all increasing chains of equal byte pairs.

Why save the old diagonal before overwriting a cell? `a` and `aa` share only one matched position.

### 714 · Best Time to Buy and Sell Stock with Transaction Fee

[Problem](https://leetcode.com/problems/best-time-to-buy-and-sell-stock-with-transaction-fee/) · [Implementation](src/stock.rt) · [Ledgers](specs/Stock.antt) |

Cash and holding balances. Maximum profit over completed trades, charging one fee per sale.

Can a loss become an attainable zero by rounding? Buy at 3 and sell at 2 with fee 1. The trade loses 2. Skipping it earns 0.

### 72 · Edit Distance

[Problem](https://leetcode.com/problems/edit-distance/) · [Implementation](src/edit.rt) · [Specification](specs/Edit.antt) · [Invariants](proofs/Invariants/EditLoops.antt) · [Proof](proofs/Edit.antt)

Roll one row of prefix distances and save the old diagonal before overwriting each cell. Two byte slices, including empty inputs. Insertions, deletions and substitutions each cost one.

**Claim**  The returned cost is attained by an edit script and is at most the cost of every script.

**Proof idea**  Remove the last column of any competing script in `last_column`. Its prefix must cost at least the optimum above, to the left or on the diagonal. `edit_cell` extends an optimal prefix to attain the minimum, and Rows.`move_boundary` preserves both halves of the row.

**Example**  horse → ros costs 3. Replace h with r, delete the second r and delete e

[Oracle](src/check_edit.rt) · 964 checks. Enumerate all equal-size pairs of position subsets and count unpaired bytes plus mismatches for all 961 pairs of binary words through length four and two byte cases. Also check horse to ros.

## Bit Manipulation

### 338 · Counting Bits

[Problem](https://leetcode.com/problems/counting-bits/) · [Implementation](src/bits.rt) · [Specification](specs/Bits.antt) · [Invariants](proofs/Invariants/BitsLoops.antt) · [Proof](proofs/Bits.antt)

Fill the table in order. Reuse the count at half the index and add the low bit. Any u32 limit on the 64-bit target.

**Claim**  The table has n + 1 entries. Each entry counts the set bits of its index.

**Proof idea**  The library sums bits from the top. shifted peels off the low bit instead. halve uses the 32-bit bound to show that the extra high bit after division is zero.

**Example**  For n = 5 the table is [0, 1, 1, 2, 1, 2].

[Oracle](src/check_bits.rt) · 130 checks. Compare every entry with `count_ones` for all limits from 0 through 128 and for 100000.

### 136 · Single Number

[Problem](https://leetcode.com/problems/single-number/) · [Implementation](src/single.rt) · [Specification](specs/Single.antt) · [Invariants](proofs/Invariants/BitsLoops.antt) · [Proof](proofs/Bits.antt)

XOR the signed words in one pass using a single accumulator. Any i32 slice, including negative values and both signed extremes.

**Claim**  The result equals the XOR of the entire input. In every permutation of one leftover value and any number of equal pairs, it equals the leftover value.

**Proof idea**  The accumulator XOR the remaining suffix equals the original parity. Perm.foldr-eq groups equal values without sorting at runtime. cancel removes each pair before the signed conversion.

**Example**  [4, −7, 4, 2, 2] returns −7.

[Oracle](src/check_single.rt) · 114 checks. Count frequencies on all 111 arrays of length at most five over −1, 0 and 1 with one singleton and all other values occurring twice. Add two cases with signed extremes and a triple of −1s.

### 1318 · Minimum Flips to Make a OR b Equal to c

[Problem](https://leetcode.com/problems/minimum-flips-to-make-a-or-b-equal-to-c/) · [Implementation](src/flips.rt) · [Specification](specs/Flips.antt) · [Invariants](proofs/Invariants/BitsLoops.antt) · [Proof](proofs/Bits.antt)

Count mismatching OR bits, then count a second flip wherever both inputs must clear a one. Any three u32 words, including zero.

**Claim**  The result is the least Hamming distance summed over both inputs among all replacement pairs whose OR equals the target.

**Proof idea**  `local_bound` prices one column against any legal replacement. `local_plan` matches that bound by keeping every permitted one and filling missing ones in the second word. Induction adds the costs into IsMinimum.

**Example**  For a = 2, b = 6 and c = 5, clear bit 1 in both words and set bit 0 in one word for a total of 3 flips.

[Oracle](src/check_flips.rt) · 515 checks. For each three-bit input triple, enumerate all 64 output pairs and measure changes by division. Check three full-width edge cases.

## Trie

### 208 · Implement Trie (Prefix Tree)

[Problem](https://leetcode.com/problems/implement-trie-prefix-tree/) · [Implementation](src/trie.rt) · [Specification](specs/Trie.antt) · [Invariants](proofs/Invariants/TrieLoops.antt) · [Proof](proofs/Trie.antt)

Store outgoing edges as sibling chains, with a terminal marker for complete words. Follow a matching edge or try its sibling without consuming a byte. Arbitrary byte strings, including empty strings and duplicate insertions.

**Claim**  A new trie rejects all queries. After inserting a word, each exact or prefix query succeeds precisely when it succeeded before or the inserted word matches that query.

**Proof idea**  Added quantifies over all future queries. The singleton lemma handles a fresh suffix, and added uses induction on the old trie to preserve every earlier answer.

**Example**  Insert apple. Searching for app returns false and asking for prefix app returns true. Insert app and both words are now found.

[Oracle](src/check_trie.rt) · 50,643 checks. Compare both query modes against a flat dictionary for every ordered triple of binary words of length at most three and every such query, plus empty-state and high-byte cases.

### 1268 · Search Suggestions System

[Problem](https://leetcode.com/problems/search-suggestions-system/) · [Implementation](src/suggestions.rt) · [Specification](specs/Suggestions.antt) · [Invariants](proofs/Invariants/TrieLoops.antt) · [Proof](proofs/Trie.antt)

Sort the product references once. Filter all surviving products by the next byte and return the first three survivors for each prefix. Byte strings ordered by unsigned bytes. An empty query gives no rows. Repeated products retain their multiplicity.

**Claim**  The catalog becomes a lexicographically sorted permutation. Every nonempty search prefix gets exactly its first three matching products, or all matches if fewer exist.

**Proof idea**  The extend lemma reduces matching a longer prefix to one byte test on an existing match. The refine lemma lifts it to a stable filter over the entire catalog. Only the displayed row is truncated.

**Example**  For ad, ac, ab, aa and the query ad, the first row is aa, ab, ac and the second row is ad.

[Oracle](src/check_suggestions.rt) · 3,841 checks. Rank the original products to check the sorted catalog. Rank each match by counting smaller matches in the unsorted catalog. Check every subset of eight products against all binary queries of length at most three, plus a duplicate and high-byte case.

## Intervals

### 435 · Non-overlapping Intervals

[Problem](https://leetcode.com/problems/non-overlapping-intervals/) · [Implementation](src/intervals.rt) · [Exchange](specs/Intervals.antt) |

Sort by finish time and scan. Minimum removals on the original input and a sorted permutation in memory.

Why can the first choice replace a competitor's first choice? `[(1,3),(1,2),(2,3)]` keeps the last two, which touch.

### 452 · Minimum Number of Arrows to Burst Balloons

[Problem](https://leetcode.com/problems/minimum-number-of-arrows-to-burst-balloons/) · [Implementation](src/arrows.rt) · [Specification](specs/Arrows.antt) · [Invariants](proofs/Invariants/OrderLoops.antt) · [Proof](proofs/Order.antt)

Sort by right endpoint and shoot there whenever the previous shot misses. Closed i32 intervals, including points. Reversed endpoints denote empty intervals and are ignored.

**Claim**  The shot count is the minimum over all lists of integer positions covering the original intervals. Sorting preserves every occurrence.

**Proof idea**  The lower lemma removes one shot from any competing cover. That shot hits the earliest ending interval, so it cannot reach any interval still needed after the greedy shot.

**Example**  [[2, 3], [1, 2], [5, 7]] needs two shots, at 2 and 7.

[Oracle](src/check_arrows.rt) · 9,332 checks. Try every subset of right endpoints on every list of up to five intervals over {-1, 0, 1}, plus an extreme case with a reversed interval. Check the resulting sorted permutation with the same oracle as interval scheduling.

## Monotonic Stack

### 739 · Daily Temperatures

[Problem](https://leetcode.com/problems/daily-temperatures/) · [Implementation](src/daily.rt) · [Pending days](specs/Daily.antt) · [invariant](proofs/Invariants.antt#L187) |

Monotone stack. First strictly warmer day for every index, or zero delay if absent. At most n pops.

What excludes all earlier warmer days? How many pops can the nested loop perform? `[70,70,71]` gives `[2,1,0]`.

### 901 · Online Stock Span

[Problem](https://leetcode.com/problems/online-stock-span/) · [Implementation](src/span.rt) · [Specification](specs/Span.antt) · [Invariants](proofs/Invariants/SpanLoops.antt) · [Proof](proofs/Span.antt)

Keep a stack of day indices with strictly decreasing prices. Pop prices no higher than today's, then measure back to the surviving top. Any u32 price, up to 2³² calls per StockSpanner.

**Claim**  Each call returns the longest consecutive suffix priced at most today's quote, including today. Cumulative pops plus stack height equals the number of calls.

**Proof idea**  State gives each day a later or equal representative with at least its price. During trimming only higher prices need representatives. In optimal, this excludes any hidden blocker inside the suffix, and the surviving top rules out every longer one.

**Example**  [9, 3, 6, 6, 2, 7, 1, 9] → [1, 1, 2, 3, 1, 5, 1, 8]

[Oracle](src/check_span.rt) · 3,284 checks. Count backward on every call for all ternary histories through length 7 and four edge cases, including 9,999 pops in one call.
