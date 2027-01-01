module DailyChallenge
  module Year2026
    class December
      # 3561. Resulting String After Adjacent Removals
      # @param {String} s
      # @return {String}
      def resulting_string(s)
        stack = []
        s.each_byte do |c|
          if !stack.empty? && ((d = (stack[-1] - c).abs) == 1 || d == 25)
            stack.pop
          else
            stack << c
          end
        end
        stack.pack("C*")
      end

      # 2097. Valid Arrangement of Pairs
      # @param {Integer[][]} pairs
      # @return {Integer[][]}
      def valid_arrangement(pairs)
        graph = Hash.new { |h, k| h[k] = [] }
        degree = Hash.new(0) # out-degree minus in-degree

        pairs.each do |a, b|
          graph[a] << b
          degree[a] += 1
          degree[b] -= 1
        end

        # Start at the node with one more outgoing edge than incoming, if there is one
        start = pairs[0][0]
        degree.each do |node, d|
          if d == 1
            start = node
            break
          end
        end

        # Iterative Hierholzer's (no recursion, so deep inputs can't overflow the stack)
        stack = [start]
        path = []
        until stack.empty?
          node = stack.last
          if graph[node].empty?
            path << stack.pop
          else
            stack << graph[node].pop
          end
        end

        path.reverse.each_cons(2).to_a
      end

      # 1844. Replace All Digits with Characters
      # @param {String} s
      # @return {String}
      def replace_digits(s)
        (1...s.length).step(2) do |i|
          s[i] = (s[i - 1].ord + s[i].to_i).chr
        end
        s
      end

      # 2088. Count Fertile Pyramids in a Land
      # @param {Integer[][]} grid
      # @return {Integer}
      def count_pyramids(grid)
        n = grid[0].size

        # prev[j] = tallest pyramid whose apex is at column j of the previously processed row
        count = lambda do |rows|
          total = 0
          prev = Array.new(n, 0)
          rows.each do |row|
            cur = Array.new(n, 0)
            n.times do |j|
              next if row[j] == 0

              cur[j] = if j > 0 && j < n - 1
                         [prev[j - 1], prev[j], prev[j + 1]].min + 1
                       else
                         1
                       end
              total += cur[j] - 1 # an apex of height h gives h-1 pyramids (h ≥ 2)
            end
            prev = cur
          end
          total
        end

        # Pyramids grow downward, so build them from the bottom row up.
        # Inverse pyramids grow upward, so build them from the top row down.
        count.call(grid.reverse) + count.call(grid)
      end

      # 3738. Longest Non-Decreasing Subarray After Replacing at Most One Element
      # @param {Integer[]} nums
      # @return {Integer}
      def longest_subarray(nums)
        n = nums.size
        ans = 1
        pre = 0
        l = 0
        while l < n
          r = l
          r += 1 while r + 1 < n && nums[r] <= nums[r + 1]
          len = r - l + 1
          ans = [ans, [n, len + 1].min].max # extend by 1
          if l > 0 && (pre == 1 || len == 1 ||
                       nums[l - 2] <= nums[l] ||          # change X
                       nums[l - 1] <= nums[l + 1])        # change Y
            ans = [ans, pre + len].max                    # merge two pieces
          end
          pre = len # remember the previous piece's length
          l = r + 1
        end
        ans
      end

      # 1961. Check If String Is a Prefix of Array
      # @param {String} s
      # @param {String[]} words
      # @return {Boolean}
      def is_prefix_string(s, words)
        prefix = +""
        words.each do |word|
          prefix << word
          return true if prefix == s
          return false if prefix.size >= s.size
        end
        false
      end

      # 2104. Sum of Subarray Ranges
      # @param {Integer[]} nums
      # @return {Integer}
      def sub_array_ranges(nums)
        n = nums.size
        ans = 0

        # Sum of subarray minimums (subtract)
        stack = []
        (0..n).each do |right|
          while !stack.empty? && (right == n || nums[stack.last] >= nums[right])
            mid = stack.pop
            left = stack.empty? ? -1 : stack.last
            ans -= nums[mid] * (right - mid) * (mid - left)
          end
          stack << right
        end

        # Sum of subarray maximums (add)
        stack = []
        (0..n).each do |right|
          while !stack.empty? && (right == n || nums[stack.last] <= nums[right])
            mid = stack.pop
            left = stack.empty? ? -1 : stack.last
            ans += nums[mid] * (right - mid) * (mid - left)
          end
          stack << right
        end

        ans
      end

      # 2060. Check if an Original String Exists Given Two Encoded Strings
      # @param {String} s1
      # @param {String} s2
      # @return {Boolean}
      def possibly_equals(s1, s2)
        n = s1.size
        m = s2.size
        memo = {}
        digit = ->(c) { c && c >= "1" && c <= "9" }

        dfs = lambda do |i, j, diff|
          key = (((i * 41) + j) * 2001) + diff + 1000
          return memo[key] if memo.key?(key)

          res = false
          if i == n && j == m
            res = diff.zero?
          elsif i < n && digit.call(s1[i])
            # expand a number in s1 (s1 gets ahead)
            val = 0
            k = i
            while k < n && digit.call(s1[k]) && !res
              val = (val * 10) + s1[k].to_i
              k += 1
              res = dfs.call(k, j, diff + val)
            end
          elsif j < m && digit.call(s2[j])
            # expand a number in s2 (s2 gets ahead)
            val = 0
            k = j
            while k < m && digit.call(s2[k]) && !res
              val = (val * 10) + s2[k].to_i
              k += 1
              res = dfs.call(i, k, diff - val)
            end
          elsif diff > 0
            # s1 has wildcards pending; s2's letter matches one
            res = j < m && dfs.call(i, j + 1, diff - 1)
          elsif diff < 0
            res = i < n && dfs.call(i + 1, j, diff + 1)
          else
            res = i < n && j < m && s1[i] == s2[j] && dfs.call(i + 1, j + 1, 0)
          end

          memo[key] = res
        end

        dfs.call(0, 0, 0)
      end

      # 3545. Minimum Deletions for At Most K Distinct Characters
      # @param {String} s
      # @param {Integer} k
      # @return {Integer}
      def min_deletion(s, k)
        counts = s.chars.tally.values.sort
        extra = counts.size - k
        extra <= 0 ? 0 : counts.first(extra).sum
      end

      # 2262. Total Appeal of A String
      # @param {String} s
      # @return {Integer}
      def appeal_sum(s)
        last = Array.new(26, -1)
        n = s.length
        ans = 0
        s.each_byte.with_index do |b, i|
          c = b - 97
          ans += (i - last[c]) * (n - i)
          last[c] = i
        end
        ans
      end

      # 319. Bulb Switcher
      # @param {Integer} n
      # @return {Integer}
      def bulb_switch(n)
        Math.sqrt(n).floor
      end

      # 672. Bulb Switcher II
      # @param {Integer} n
      # @param {Integer} presses
      # @return {Integer}
      def flip_lights(n, presses)
        return 1 if presses == 0
        return 2 if n == 1
        return presses == 1 ? 3 : 4 if n == 2
        return 4 if presses == 1
        return 7 if presses == 2

        8
      end

      # 3894. Traffic Signal Color
      # @param {Integer} timer
      # @return {String}
      def traffic_signal(timer)
        if timer.zero?
          "Green"
        elsif timer == 30
          "Orange"
        elsif timer > 30 && timer <= 90
          "Red"
        else
          "Invalid"
        end
      end

      # 3530. Maximum Profit from Valid Topological Order in DAG
      # @param {Integer} n
      # @param {Integer[][]} edges
      # @param {Integer[]} score
      # @return {Integer}
      def max_profit(n, edges, score)
        pre = Array.new(n, 0)
        edges.each { |u, v| pre[v] |= 1 << u }

        size = 1 << n
        full = size - 1
        f = Array.new(size, -1)
        f[0] = 0
        pc = Array.new(size, 0) # popcount table

        s = 0
        while s < size
          pc[s] = pc[s >> 1] + (s & 1) if s > 0
          cur = f[s]
          if cur >= 0
            pos = pc[s] + 1
            avail = full ^ s
            while avail > 0
              low = avail & -avail
              avail ^= low
              v = low.bit_length - 1
              p = pre[v]
              next unless (s & p) == p

              t = s | low
              val = cur + (pos * score[v])
              f[t] = val if val > f[t]
            end
          end
          s += 1
        end

        f[full]
      end

      # 2053. Kth Distinct String in an Array
      # @param {String[]} arr
      # @param {Integer} k
      # @return {String}
      def kth_distinct(arr, k)
        counts = arr.tally
        distinct = arr.select { |s| counts[s] == 1 }
        distinct[k - 1] || ""
      end
    end
  end
end
