module DailyChallenge
  module Year2026
    class November
      # 453. Minimum Moves to Equal Array Elements
      # @param {Integer[]} nums
      # @return {Integer}
      def min_moves(nums)
        nums.sum - (nums.min * nums.size)
      end

      # 462. Minimum Moves to Equal Array Elements II
      # @param {Integer[]} nums
      # @return {Integer}
      def min_moves2(nums)
        nums.sort!
        median = nums[nums.size / 2]
        nums.sum { |x| (x - median).abs }
      end

      # 3736. Minimum Moves to Equal Array Elements III
      # @param {Integer[]} nums
      # @return {Integer}
      def min_moves3(nums)
        max = nums.max
        (max * nums.size) - nums.sum
      end

      # 3505. Minimum Operations to Make Elements Within K Subarrays Equal
      # @param {Integer[]} nums
      # @param {Integer} x
      # @param {Integer} k
      # @return {Integer}
      def min_operations(nums, x, k); end

      # 1385. Find the Distance Value Between Two Arrays
      # @param {Integer[]} arr1
      # @param {Integer[]} arr2
      # @param {Integer} d
      # @return {Integer}
      def find_the_distance_value(arr1, arr2, d)
        arr2 = arr2.sort!
        cnt = 0
        arr1.each do |x|
          p = binary_search(arr2, x)
          ok = true
          ok &&= (arr2[p] - x > d) if p < arr2.length

          ok &&= (x - arr2[p - 1] > d) if p - 1 >= 0 && p - 1 <= arr2.length

          cnt += (ok ? 1 : 0)
        end

        cnt
      end

      def binary_search(arr, target)
        low = 0
        high = arr.size - 1
        return high + 1 if arr[high] < target

        while low < high
          mid = ((high - low) / 2) + low
          if arr[mid] < target
            low = mid + 1
          else
            high = mid
          end
        end
        low
      end

      # 2747. Count Zero Request Servers
      # @param {Integer} n
      # @param {Integer[][]} logs
      # @param {Integer} x
      # @param {Integer[]} queries
      # @return {Integer[]}
      def count_servers(n, logs, x, queries)
        logs.sort_by! { |_, t| t }
        order = (0...queries.size).sort_by { |i| queries[i] }

        cnt = Array.new(n + 1, 0)
        ans = Array.new(queries.size)
        active = 0
        left = right = 0
        m = logs.size

        order.each do |i|
          q = queries[i]

          # Add logs with time <= q
          while right < m && logs[right][1] <= q
            s = logs[right][0]
            active += 1 if cnt[s] == 0
            cnt[s] += 1
            right += 1
          end

          # Remove logs with time < q - x
          while left < right && logs[left][1] < q - x
            s = logs[left][0]
            cnt[s] -= 1
            active -= 1 if cnt[s] == 0
            left += 1
          end

          ans[i] = n - active
        end

        ans
      end

      # 1882. Process Tasks Using Servers
      # @param {Integer[]} servers
      # @param {Integer[]} tasks
      # @return {Integer[]}
      def assign_tasks(servers, tasks)
        n = servers.size
        free = MinHeap.new   # key = weight * n + index
        busy = MinHeap.new   # key = free_time * n + index
        servers.each_with_index { |w, i| free.push((w * n) + i) }

        ans = Array.new(tasks.size)
        time = 0

        tasks.each_with_index do |d, j|
          time = j if time < j

          # If nothing is free, jump ahead to when the next server frees up
          time = busy.top / n if free.empty?

          # Release every server that is free by `time`
          while !busy.empty? && busy.top / n <= time
            i = busy.pop % n
            free.push((servers[i] * n) + i)
          end

          i = free.pop % n
          ans[j] = i
          busy.push(((time + d) * n) + i)
        end

        ans
      end

      # Binary min-heap over plain integers (stands in for Java's PriorityQueue)
      class MinHeap
        def initialize
          @a = []
        end

        def empty?
          @a.empty?
        end

        def top
          @a[0]
        end

        def push(x)
          a = @a
          a << x
          i = a.size - 1
          while i > 0
            p = (i - 1) >> 1
            break if a[p] <= a[i]

            a[p], a[i] = a[i], a[p]
            i = p
          end
        end

        def pop
          a = @a
          top = a[0]
          last = a.pop
          unless a.empty?
            a[0] = last
            i = 0
            n = a.size
            loop do
              l = (2 * i) + 1
              break if l >= n

              r = l + 1
              c = r < n && a[r] < a[l] ? r : l
              break if a[i] <= a[c]

              a[i], a[c] = a[c], a[i]
              i = c
            end
          end
          top
        end
      end

      # 1267. Count Servers that Communicate
      # @param {Integer[][]} grid
      # @return {Integer}
      def count_servers(grid)
        m = grid.size
        n = grid[0].size
        row_count = Array.new(m, 0)
        col_count = Array.new(n, 0)

        # First pass: count servers in each row and column
        grid.each_with_index do |row, i|
          row.each_with_index do |cell, j|
            next if cell.zero?

            row_count[i] += 1
            col_count[j] += 1
          end
        end

        # Second pass: count servers that share a row or column with another server
        count = 0
        grid.each_with_index do |row, i|
          row.each_with_index do |cell, j|
            count += 1 if cell == 1 && (row_count[i] > 1 || col_count[j] > 1)
          end
        end

        count
      end

      # 1606. Find Servers That Handled Most Number of Requests
      # @param {Integer} k
      # @param {Integer[]} arrival
      # @param {Integer[]} load
      # @return {Integer[]}
      def busiest_servers(k, arrival, load)
        count = Array.new(k, 0)
        avail = MinHeap.new
        k.times { |s| avail.push(s) }
        busy = MinHeap.new # stores end_time * k + server

        arrival.each_with_index do |t, i|
          # Free every server whose job has finished by time t
          while !busy.empty? && busy.top / k <= t
            s = busy.pop % k
            # Key = first request index >= i that maps to server s
            avail.push(i + ((s - i) % k))
          end

          next if avail.empty? # all busy, so the request is dropped

          s = avail.pop % k
          count[s] += 1
          busy.push(((t + load[i]) * k) + s)
        end

        mx = count.max
        (0...k).select { |s| count[s] == mx }
      end

      # 3693. Climbing Stairs II
      # @param {Integer} n
      # @param {Integer[]} costs
      # @return {Integer}
      def climb_stairs(n, costs)
        inf = 1 << 60
        a = inf
        b = inf
        c = 0 # dp[j-3], dp[j-2], dp[j-1]; starts with dp[0] = 0

        (1..n).each do |j|
          cur = costs[j - 1] + [c + 1, b + 4, a + 9].min
          a = b
          b = c
          c = cur
        end

        c
      end

      # 3789. Minimum Cost to Acquire Required Items
      # @param {Integer} cost1
      # @param {Integer} cost2
      # @param {Integer} cost_both
      # @param {Integer} need1
      # @param {Integer} need2
      # @return {Integer}
      def minimum_cost(cost1, cost2, cost_both, need1, need2)
        shared = [need1, need2].min

        # Units needed by both types: one type-3 item, or one type-1 plus one type-2
        total = shared * [cost_both, cost1 + cost2].min

        # Units still needed by only one type: a type-3 item can be cheaper than the single item
        total += (need1 - shared) * [cost_both, cost1].min
        total += (need2 - shared) * [cost_both, cost2].min

        total
      end

      # 2243. Calculate Digit Sum of a String
      # @param {String} s
      # @param {Integer} k
      # @return {String}
      def digit_sum(s, k)
        s = s.chars.each_slice(k).map { |group| group.sum(&:to_i) }.join while s.length > k
        s
      end

      # 3331. Find Subtree Sizes After Changes
      # @param {Integer[]} parent
      # @param {String} s
      # @return {Integer[]}
      def find_subtree_sizes(parent, s)
        n = parent.size
        children = Array.new(n) { [] }
        (1...n).each { |i| children[parent[i]] << i }

        chars = s.bytes.map { |b| b - 97 }
        last = Array.new(26, -1)        # nearest ancestor for each letter on the current path
        saved = Array.new(n)            # value of last[c] before entering a node
        new_parent = parent.dup
        order = []                      # preorder of the original tree

        stack = [0]
        until stack.empty?
          node = stack.pop
          if node >= 0
            c = chars[node]
            saved[node] = last[c]
            new_parent[node] = last[c] if node != 0 && last[c] != -1
            last[c] = node
            order << node
            stack << ~node              # exit marker (~node is negative)
            children[node].each { |ch| stack << ch }
          else
            node = ~node
            last[chars[node]] = saved[node] # put back the value from before this node
          end
        end

        size = Array.new(n, 1)
        order.reverse_each { |v| size[new_parent[v]] += size[v] if v != 0 }
        size
      end

      # 2124. Check if All A's Appears Before All B's
      # @param {String} s
      # @return {Boolean}
      def check_string(s)
        !s.include?("ba")
      end
    end
  end
end
