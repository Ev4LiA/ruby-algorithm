module DailyChallenge
  module Year2026
    class August
      # 486. Predict the Winner
      # @param {Integer[]} nums
      # @return {Boolean}
      def predict_the_winner(nums)
        n = nums.size
        # dp[i][j] = the max score difference (current player - opponent)
        # achievable on the subarray nums[i..j]
        dp = Array.new(n) { Array.new(n, 0) }

        # base case: single element -> current player takes it
        (0...n).each { |i| dp[i][i] = nums[i] }

        # build up by increasing subarray length
        (1...n).each do |len|
          (0...(n - len)).each do |i|
            j = i + len
            take_left  = nums[i] - dp[i + 1][j]
            take_right = nums[j] - dp[i][j - 1]
            dp[i][j] = [take_left, take_right].max
          end
        end

        dp[0][n - 1] >= 0
      end

      # 877. Stone Game
      # @param {Integer[]} piles
      # @return {Boolean}
      def stone_game(piles)
        n = piles.length
        # dp[i][j] = max score difference (current player - other) for piles[i..j]
        dp = Array.new(n) { Array.new(n, 0) }

        # base case: single pile — current player takes it
        (0...n).each { |i| dp[i][i] = piles[i] }

        # build up by interval length
        (2..n).each do |len|
          (0..n - len).each do |i|
            j = i + len - 1
            take_left  = piles[i] - dp[i + 1][j]
            take_right = piles[j] - dp[i][j - 1]
            dp[i][j] = [take_left, take_right].max
          end
        end

        dp[0][n - 1] > 0
      end

      # 1406. Stone Game III
      # @param {Integer[]} stone_value
      # @return {String}
      def stone_game_iii(stone_value)
        n = stone_value.size
        # dp[i] = best score difference (current player - opponent)
        # achievable starting from index i, playing optimally.
        dp = Array.new(n + 1, 0)

        (n - 1).downto(0) do |i|
          take = 0
          best = -Float::INFINITY
          # Take 1, 2, or 3 stones from the front of the remaining row.
          (0..2).each do |k|
            break if i + k >= n

            take += stone_value[i + k]
            # Current gain minus the best the opponent can then achieve.
            best = [best, take - dp[i + k + 1]].max
          end
          dp[i] = best
        end

        if dp[0].positive?
          "Alice"
        elsif dp[0].negative?
          "Bob"
        else
          "Tie"
        end
      end

      # 3731. Find Missing Elements
      # @param {Integer[]} nums
      # @return {Integer[]}
      def find_missing_elements(nums)
        present = nums.to_set
        (nums.min..nums.max).reject { |n| present.include?(n) }
      end

      # 3310. Remove Methods From Project
      # @param {Integer} n
      # @param {Integer} k
      # @param {Integer[][]} invocations
      # @return {Integer[]}
      def remaining_methods(n, k, invocations)
        # Build adjacency list
        adj = Array.new(n) { [] }
        invocations.each { |a, b| adj[a] << b }

        # DFS from k to mark all suspicious methods
        suspicious = Array.new(n, false)
        stack = [k]
        suspicious[k] = true
        until stack.empty?
          node = stack.pop
          adj[node].each do |nxt|
            unless suspicious[nxt]
              suspicious[nxt] = true
              stack << nxt
            end
          end
        end

        # If any non-suspicious method invokes a suspicious one, we can't remove the group
        invocations.each do |a, b|
          return (0...n).to_a if !suspicious[a] && suspicious[b]
        end

        # Otherwise return all non-suspicious methods
        (0...n).reject { |i| suspicious[i] }
      end

      # 3345. Smallest Divisible Digit Product I
      # @param {Integer} n
      # @param {Integer} t
      # @return {Integer}
      def smallest_number(n, t)
        num = n
        loop do
          product = num.digits.reduce(:*)
          return num if product % t == 0

          num += 1
        end
      end

      # 1510. Stone Game IV
      # @param {Integer} n
      # @return {Boolean}
      def winner_square_game(n)
        # dp[i] = true if the player to move wins with i stones remaining
        dp = Array.new(n + 1, false)

        (1..n).each do |i|
          k = 1
          while k * k <= i
            # If any move leaves the opponent in a losing state, current player wins
            unless dp[i - (k * k)]
              dp[i] = true
              break
            end
            k += 1
          end
        end

        dp[n]
      end

      # 2996. Smallest Missing Integer Greater Than Sequential Prefix Sum
      # @param {Integer[]} nums
      # @return {Integer}
      def missing_integer(nums)
        # Sum the longest sequential prefix
        sum = nums[0]
        (1...nums.length).each do |i|
          break unless nums[i] == nums[i - 1] + 1

          sum += nums[i]
        end

        # Find the smallest missing integer >= sum
        seen = nums.to_set
        x = sum
        x += 1 while seen.include?(x)
        x
      end

      # Length of Longest Subarray With at Most K Frequency
      # @param {Integer[]} nums
      # @param {Integer} k
      # @return {Integer}
      def max_subarray_length(nums, k)
        freq = Hash.new(0)
        left = 0
        best = 0

        nums.each_with_index do |num, right|
          freq[num] += 1

          # Shrink from the left while this element breaks the "good" condition
          while freq[num] > k
            freq[nums[left]] -= 1
            left += 1
          end

          best = [best, right - left + 1].max
        end

        best
      end

      # 3702. Longest Subsequence With Non-Zero Bitwise XOR
      # @param {Integer[]} nums
      # @return {Integer}
      def longest_subsequence(nums)
        total = nums.reduce(0, :^)

        # If the XOR of the whole array is non-zero, take everything.
        return nums.length if total != 0

        # XOR is zero. If there's at least one non-zero element, drop one
        # to break the cancellation -> length n - 1. Otherwise all zeros -> 0.
        nums.any? { |x| x != 0 } ? nums.length - 1 : 0
      end

      # 2029. Stone Game IX
      # @param {Integer[]} stones
      # @return {Boolean}
      def stone_game_ix(stones)
        # Only remainders mod 3 matter
        cnt = [0, 0, 0]
        stones.each { |s| cnt[s % 3] += 1 }

        c0 = cnt[0]
        c1 = cnt[1]
        c2 = cnt[2]

        # If there are no 1s and no 2s, Alice can't make a legal first move
        # that avoids losing later — she loses.
        return false if c1 == 0 && c2 == 0

        if c0.even?
          # Zeros act as "pass"/parity flips that cancel out in pairs.
          # Alice wins unless both counts are zero (handled) — she wins
          # if there's at least one 1 and one 2.
          c1 >= 1 && c2 >= 1
        else
          # Odd number of zeros effectively swaps whose "turn parity" it is.
          # Alice wins only if the counts differ by more than 2.
          (c1 - c2).abs > 2
        end
      end

      # 1563. Stone Game V
      # @param {Integer[]} stone_value
      # @return {Integer}
      def stone_game_v(stone_value)
        n = stone_value.length
        @f = Array.new(n) { Array.new(n, 0) }
        dfs(stone_value, 0, n - 1)
      end

      def dfs(stone_value, left, right)
        return 0 if left == right
        return @f[left][right] if @f[left][right] != 0

        sum = 0
        (left..right).each { |i| sum += stone_value[i] }

        suml = 0
        (left...right).each do |i|
          suml += stone_value[i]
          sumr = sum - suml

          @f[left][right] = if suml < sumr
                              [@f[left][right], dfs(stone_value, left, i) + suml].max
                            elsif suml > sumr
                              [@f[left][right], dfs(stone_value, i + 1, right) + sumr].max
                            else
                              [
                                @f[left][right],
                                [dfs(stone_value, left, i), dfs(stone_value, i + 1, right)].max + suml
                              ].max
                            end
        end

        @f[left][right]
      end

      # 3471. Find the Largest Almost Missing Integer
      # @param {Integer[]} nums
      # @param {Integer} k
      # @return {Integer}
      def largest_integer(nums, k)
        n = nums.length
        counts = Hash.new(0)
        nums.each { |x| counts[x] += 1 }

        # k == n: the whole array is the only subarray, so every distinct
        # value appears in exactly one subarray. Answer is the max element.
        return nums.max if k == n

        if k == 1
          # Each element is its own subarray of size 1. A value is "almost
          # missing" iff it occurs exactly once in nums.
          best = -1
          counts.each { |val, c| best = val if c == 1 && val > best }
          return best
        end

        # 1 < k < n: only the first and last elements can appear in exactly
        # one window (the leftmost/rightmost). Any interior value spans at
        # least two windows. Each endpoint qualifies only if it's unique.
        best = -1
        first = nums[0]
        last = nums[n - 1]
        best = first if counts[first] == 1 && first > best
        best = last  if counts[last]  == 1 && last  > best
        best
      end

      # 1386. Cinema Seat Allocation
      # @param {Integer} n
      # @param {Integer[][]} reserved_seats
      # @return {Integer}
      def max_number_of_families(n, reserved_seats)
        # For each row that has any reservation, track which of seats 2..9
        # are taken using a bitmask. Seats 1 and 10 never matter.
        rows = Hash.new(0)
        reserved_seats.each do |row, seat|
          rows[row] |= (1 << seat) if seat >= 2 && seat <= 9
        end

        # Three candidate blocks (bits set for the seats each occupies):
        left   = (1 << 2) | (1 << 3) | (1 << 4) | (1 << 5)  # seats 2-5
        middle = (1 << 4) | (1 << 5) | (1 << 6) | (1 << 7)  # seats 4-7
        right  = (1 << 6) | (1 << 7) | (1 << 8) | (1 << 9)  # seats 6-9

        # Untouched rows can each seat 2 groups (2-5 and 6-9).
        count = (n - rows.size) * 2

        rows.each_value do |mask|
          if (mask & left).zero? && (mask & right).zero?
            count += 2               # both outer blocks fit
          elsif (mask & left).zero? || (mask & middle).zero? || (mask & right).zero?
            count += 1               # exactly one block fits
          end
          # otherwise 0 groups for this row
        end

        count
      end

      # 3069. Distribute Elements Into Two Arrays I
      # @param {Integer[]} nums
      # @return {Integer[]}
      def result_array(nums)
        arr1 = [nums[0]]
        arr2 = [nums[1]]

        (2...nums.length).each do |i|
          if arr1.last > arr2.last
            arr1 << nums[i]
          else
            arr2 << nums[i]
          end
        end

        arr1 + arr2
      end

      # 3116. Kth Smallest Amount With Single Denomination Combination
      # @param {Integer[]} coins
      # @param {Integer} k
      # @return {Integer}
      def find_kth_smallest(coins, k)
        n = coins.length

        # Precompute, for every non-empty subset, the LCM of its coins
        # and the sign (+ for odd-sized subsets, - for even) per inclusion-exclusion.
        terms = []
        (1...(1 << n)).each do |mask|
          lcm = 1
          bits = 0
          n.times do |i|
            next if mask[i].zero?

            bits += 1
            lcm = lcm.lcm(coins[i])
          end
          sign = bits.odd? ? 1 : -1
          terms << [lcm, sign]
        end

        # Count distinct amounts in [1, x] reachable by any single denomination.
        count_upto = lambda do |x|
          total = 0
          terms.each { |lcm, sign| total += sign * (x / lcm) }
          total
        end

        # Binary search for the smallest x with count_upto(x) >= k.
        lo = 1
        hi = coins.min * k # safe upper bound: k-th multiple of the smallest coin
        while lo < hi
          mid = (lo + hi) / 2
          if count_upto.call(mid) >= k
            hi = mid
          else
            lo = mid + 1
          end
        end
        lo
      end

      # 3622. Check Divisibility by Digit Sum and Product
      # @param {Integer} n
      # @return {Boolean}
      def check_divisibility(n)
        digits = n.digits          # e.g. 99 -> [9, 9]
        sum = digits.sum           # digit sum
        product = digits.reduce(:*) # digit product
        n % (sum + product) == 0
      end

      # 1927. Sum Game
      # @param {String} num
      # @return {Boolean}
      def sum_game(num)
        n = num.length
        half = n / 2

        s1 = s2 = 0   # digit sums of each half
        q1 = q2 = 0   # count of '?' in each half

        num.each_char.with_index do |c, i|
          if c == "?"
            i < half ? (q1 += 1) : (q2 += 1)
          else
            i < half ? (s1 += c.to_i) : (s2 += c.to_i)
          end
        end

        # Odd total of '?' -> Alice always gets the last move and can break equality.
        return true if (q1 + q2).odd?

        # Even total: Bob wins iff he can force equality, which happens exactly when
        # the sum gap equals 9/2 per surplus '?'. 2*(s1 - s2) == 9*(q2 - q1).
        2 * (s1 - s2) != 9 * (q2 - q1)
      end

      # 3718. Smallest Missing Multiple of K
      # @param {Integer[]} nums
      # @param {Integer} k
      # @return {Integer}
      def missing_multiple(nums, k)
        seen = nums.to_set
        m = k
        m += k while seen.include?(m)
        m
      end

      # 2904. Shortest and Lexicographically Smallest Beautiful String
      # @param {String} s
      # @param {Integer} k
      # @return {String}
      def shortest_beautiful_substring(s, k)
        n = s.length
        best = ""

        (0...n).each do |i|
          next if s[i] != "1" # shortest beautiful window must start on a '1'

          ones = 0
          (i...n).each do |j|
            ones += 1 if s[j] == "1"
            next unless ones == k

            cand = s[i..j]
            # keep the shortest; on ties, the lexicographically smallest
            if best.empty? || cand.length < best.length ||
               (cand.length == best.length && cand < best)
              best = cand
            end
            break # any longer window from i has more 1's, so stop
          end
        end

        best
      end

      # 3720. Lexicographically Smallest Permutation Greater Than Target
      # @param {String} s
      # @param {String} target
      # @return {String}
      def lex_greater_permutation(s, target)
        n = s.length
        base = "a".ord
        freq = Array.new(26, 0)
        s.each_char { |ch| freq[ch.ord - base] += 1 }

        # Walk left-to-right matching target exactly, and record the LATEST
        # position where a character strictly greater than target[i] is still
        # available. Breaking as late as possible keeps the result closest to
        # target, which makes it the smallest permutation that still exceeds it.
        work = freq.dup
        best = -1
        (0...n).each do |i|
          t = target[i].ord - base
          best = i if ((t + 1)...26).any? { |c| work[c] > 0 }
          break if work[t] == 0 # can't keep matching target here

          work[t] -= 1
        end

        return "" if best == -1

        # Rebuild: copy target[0...best], place the smallest char > target[best],
        # then dump the remaining characters in ascending order.
        avail = freq.dup
        result = []
        (0...best).each do |i|
          avail[target[i].ord - base] -= 1
          result << target[i]
        end

        t = target[best].ord - base
        bump = ((t + 1)...26).find { |c| avail[c] > 0 }
        avail[bump] -= 1
        result << (base + bump).chr

        (0...26).each { |c| avail[c].times { result << (base + c).chr } }
        result.join
      end

      # 3734. Lexicographically Smallest Palindromic Permutation Greater Than Target
      # @param {String} s
      # @param {String} target
      # @return {String}
      def lex_palindromic_permutation(s, target)
        n = s.length
        cnt = Array.new(26, 0)
        s.each_char { |ch| cnt[ch.ord - 97] += 1 }

        # Feasibility: even length -> no odd counts; odd length -> exactly one.
        odd = cnt.count(&:odd?)
        return "" if (n.even? && odd != 0) || (n.odd? && odd != 1)

        mid  = ""
        half = Array.new(26, 0)
        (0...26).each do |i|
          half[i] = cnt[i] / 2
          mid = (i + 97).chr if cnt[i].odd?
        end

        h  = n / 2
        t1 = target[0, h] # target's first half
        build = ->(fh) { fh + mid + fh.reverse } # first half -> full palindrome

        # Step 1: first half exactly == t1 (only if the multiset allows it).
        t1_cnt = Array.new(26, 0)
        t1.each_char { |ch| t1_cnt[ch.ord - 97] += 1 }
        if t1_cnt == half
          cand = build.call(t1)
          return cand if cand > target
        end

        # Step 2: smallest arrangement of the half-multiset strictly greater than t1.
        # Match t1 as long as possible; remember the LATEST spot we can place a
        # bigger char, then fill the rest ascending.
        avail     = half.dup
        best_bump = nil
        prefix    = +""

        (0...h).each do |i|
          ti = t1[i].ord - 97
          bigger = ((ti + 1)...26).find { |c| avail[c] > 0 }
          if bigger
            rem = avail.dup
            rem[bigger] -= 1
            best_bump = [prefix + (bigger + 97).chr, rem]
          end
          break if avail[ti] == 0 # can't stay tight any further

          avail[ti] -= 1
          prefix << t1[i]
        end

        return "" if best_bump.nil?

        pre, rem = best_bump
        tail = (0...26).flat_map { |c| [(c + 97).chr] * rem[c] }.join
        build.call(pre + tail)
      end

      # 2948. Make Lexicographically Smallest Array by Swapping Elements
      # @param {Integer[]} nums
      # @param {Integer} limit
      # @return {Integer[]}
      def lexicographically_smallest_array(nums, limit)
        n = nums.length
        return nums if n <= 1

        # Pair each value with its original index
        paired = nums.each_with_index.map { |val, idx| [val, idx] }
        # Sort by value
        paired.sort_by! { |val, _idx| val }

        # We'll walk through the sorted values and create groups where
        # consecutive values differ by <= limit.
        i = 0
        while i < n
          j = i
          # Expand current group while consecutive diffs are <= limit
          j += 1 while j + 1 < n && (paired[j + 1][0] - paired[j][0] <= limit)

          # Now [i..j] is a group of values that can be fully permuted.
          # Collect original indices and group values.
          indices = paired[i..j].map { |val, idx| idx }.sort
          values  = paired[i..j].map { |val, idx| val }.sort

          # Place smallest values at smallest indices to minimize lexicographically.
          (0...indices.length).each do |k|
            nums[indices[k]] = values[k]
          end

          i = j + 1
        end

        nums
      end

      # 2091. Removing Minimum and Maximum From Array
      # @param {Integer[]} nums
      # @return {Integer}
      def minimum_deletions(nums)
        n = nums.length
        i = nums.index(nums.min)  # position of minimum
        j = nums.index(nums.max)  # position of maximum

        lo, hi = [i, j].minmax

        # Three scenarios:
        both_front = hi + 1                # delete both from the front
        both_back  = n - lo                # delete both from the back
        split      = (lo + 1) + (n - hi)   # smaller from front, larger from back

        [both_front, both_back, split].min
      end

      # 2058. Find the Minimum and Maximum Number of Nodes Between Critical Points
      # Definition for singly-linked list.
      # class ListNode
      #     attr_accessor :val, :next
      #     def initialize(val = 0, _next = nil)
      #         @val = val
      #         @next = _next
      #     end
      # end

      # @param {ListNode} head
      # @return {Integer[]}
      def nodes_between_critical_points(head)
        result = [-1, -1]

        # Initialize minimum distance to the maximum possible value
        min_distance = Float::INFINITY

        # Pointers to track the previous node, current node, and indices
        previous_node = head
        current_node = head.next
        current_index = 1
        previous_critical_index = 0
        first_critical_index = 0

        while current_node.next
          # Check if the current node is a local maxima or minima
          if (current_node.val < previous_node.val &&
              current_node.val < current_node.next.val) ||
             (current_node.val > previous_node.val &&
              current_node.val > current_node.next.val)
            # If this is the first critical point found
            if previous_critical_index == 0
              previous_critical_index = current_index
              first_critical_index = current_index
            else
              # Calculate the minimum distance between critical points
              min_distance = [min_distance, current_index - previous_critical_index].min
              previous_critical_index = current_index
            end
          end

          # Move to the next node and update indices
          current_index += 1
          previous_node = current_node
          current_node = current_node.next
        end

        # If at least two critical points were found
        if min_distance != Float::INFINITY
          max_distance = previous_critical_index - first_critical_index
          result = [min_distance, max_distance]
        end

        result
      end
    end
  end
end
