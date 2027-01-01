require "debug"

module DailyChallenge
  class October2025
    # 1518. Water Bottles
    # @param {Integer} num_bottles
    # @param {Integer} num_exchange
    # @return {Integer}
    def num_water_bottles(num_bottles, num_exchange)
      res = num_bottles
      while num_bottles >= num_exchange
        res += num_bottles / num_exchange
        num_bottles = (num_bottles / num_exchange) + (num_bottles % num_exchange)
      end
      res
    end

    # 3100. Water Bottles II
    # @param {Integer} num_bottles
    # @param {Integer} num_exchange
    # @return {Integer}
    def max_bottles_drunk(num_bottles, num_exchange)
      res = num_bottles
      while num_bottles >= num_exchange
        res += 1
        num_bottles = num_bottles - num_exchange + 1
        num_exchange += 1
      end
      res
    end

    # 11. Container With Most Water
    # @param {Integer[]} height
    # @return {Integer}
    def max_area(height)
      l = 0
      r = height.length - 1
      max_area = 0
      while l < r
        max_area = [max_area, (r - l) * [height[l], height[r]].min].max
        if height[l] < height[r]
          l += 1
        else
          r -= 1
        end
      end
      max_area
    end

    # 417. Pacific Atlantic Water Flow
    # @param {Integer[][]} heights
    # @return {Integer[][]}
    def pacific_atlantic(heights)
      rows = heights.length
      cols = heights[0].length
      pacific_visited = []
      atlantic_visited = []
      pacific_queue = []
      atlantic_queue = []

      (0...rows).each do |row|
        (0...cols).each do |col|
          # Pacific Ocean (top and left edge)
          if row.zero? || col.zero?
            pacific_visited << [row, col]
            pacific_queue << [row, col]
          end

          # Atlatic Ocean (bottom and right edge)
          if row == rows - 1 || col == cols - 1
            atlantic_visited << [row, col]
            atlantic_queue << [row, col]
          end
        end
      end

      bfs = lambda do |queue, visited|
        until queue.empty?
          row, col = queue.shift
          directions = [[0, 1], [1, 0], [0, -1], [-1, 0]]
          directions.each do |dr, dc|
            new_row = row + dr
            new_col = col + dc
            next if new_row.negative? || new_row >= rows || new_col.negative? || new_col >= cols
            next if heights[new_row][new_col] < heights[row][col]
            next if visited.include?([new_row, new_col])

            visited << [new_row, new_col]
            queue << [new_row, new_col]
          end
        end
      end

      bfs.call(pacific_queue, pacific_visited)
      bfs.call(atlantic_queue, atlantic_visited)

      pacific_visited & atlantic_visited
    end

    # 778. Swim in Rising Water
    # @param {Integer[][]} grid
    def swim_in_water(grid)
      m = grid.length
      n = grid[0].length

      # Should use priority queue
      pq = []
      directions = [[0, 1], [1, 0], [0, -1], [-1, 0]]
      seen = Set.new

      pq << [grid[0][0], 0, 0]

      until pq.empty?
        pq.sort_by! { |a| a[0] }
        max_d, r, c = pq.shift

        key = "#{r},#{c}"
        next if seen.include?(key)

        seen.add(key)

        return max_d if r == m - 1 && c == n - 1

        directions.each do |dir|
          nr = r + dir[0]
          nc = c + dir[1]
          if nr >= 0 && nr < m && nc >= 0 && nc < n && !seen.include?("#{nr},#{nc}")
            new_d = [max_d, grid[nr][nc]].max
            pq << [new_d, nr, nc]
          end
        end
      end

      -1
    end

    # 1488. Avoid Flood in The City
    # @param {Integer[]} rains
    # @return {Integer[]}
    def avoid_flood(rains)
      n = rains.length
      ans = Array.new(n, 1)
      last_rain = {}
      dry_days = []

      rains.each_with_index do |rain, i|
        if rain.zero?
          dry_days << i
        else
          ans[i] = -1
          if last_rain[rain]
            idx = dry_days.bsearch_index { |d| d > last_rain[rain] }

            return [] if idx.nil?

            dry_day = dry_days.delete_at(idx)
            ans[dry_day] = rain
          end
          last_rain[rain] = i
        end
      end

      ans
    end

    # 3494. Find the Minimum Amount of Time to Brew Potions
    # @param {Integer[]} skill
    # @param {Integer[]} mana
    # @return {Integer}
    def min_time(skill, mana)
      n = skill.length
      time = Array.new(n, 0)

      mana.each do |cost|
        cur_time = 0

        skill.each_with_index do |s, i|
          cur_time = [time[i], cur_time].max + (s * cost)
        end

        time[n - 1] = cur_time
        (n - 2).downto(0) do |j|
          time[j] = time[j + 1] - (skill[j + 1] * cost)
        end
      end

      time[n - 1]
    end

    # 3147. Taking Maximum Energy From the Mystic Dungeon
    # @param {Integer[]} energy
    # @param {Integer} k
    # @return {Integer}
    def maximum_energy(energy, k)
      n = energy.length
      ans = -Float::INFINITY

      (n - k...n).each do |i|
        sum = 0

        j = i
        while j >= 0
          sum += energy[j]
          ans = [ans, sum].max
          j -= k
        end
      end
      ans
    end

    # 3186. Maximum Total Damage With Spell Casting
    # @param {Integer[]} power
    # @return {Integer}
    def maximum_total_damage(power)
      count = power.tally

      keys = count.keys.sort
      n = keys.size
      dp = Array.new(n, 0)
      dp[0] = count[keys[0]] * keys[0]

      binary_search = lambda do |arr, target|
        l = 0
        r = arr.size - 1
        ans = -1
        while l <= r
          mid = (l + r) / 2
          if arr[mid] <= target
            ans = mid
            l = mid + 1
          else
            r = mid - 1
          end
        end

        ans
      end

      (1...n).each do |i|
        take = count[keys[i]] * keys[i]

        # Find the last index that is less than keys[i] - 3
        prev = binary_search.call(keys, keys[i] - 3)
        take += dp[prev] if prev >= 0

        dp[i] = [dp[i - 1], take].max
      end
      dp[n - 1]
    end

    # 3539. Find Sum of Array Product of Magical Sequences
    # @param {Integer} total_count
    # @param {Integer} target_odd
    # @param {Integer[]} numbers
    # @return {Integer}
    def magical_sum(total_count, target_odd, numbers)
      mod = (10**9) + 7
      # Memoization cache
      @memo = {}

      dfs = lambda do |remaining, odd_needed, index, carry|
        # Base cases
        return 0 if remaining < 0 || odd_needed < 0 || remaining + carry.to_s(2).count("1") < odd_needed
        return (odd_needed == carry.to_s(2).count("1") ? 1 : 0) if remaining == 0
        return 0 if index >= numbers.length

        # Check memoization
        key = [remaining, odd_needed, index, carry]
        return @memo[key] if @memo.key?(key)

        ans = 0
        (0..remaining).each do |take|
          # Calculate combinations: C(remaining, take)
          ways = combination(remaining, take) * power_mod(numbers[index], take, mod) % mod
          new_carry = carry + take
          ans += ways * dfs.call(remaining - take, odd_needed - (new_carry % 2), index + 1, new_carry / 2)
          ans %= mod
        end

        @memo[key] = ans
        ans
      end

      dfs.call(total_count, target_odd, 0, 0)
    end

    # Helper method to calculate combinations C(n, k)
    def combination(n, k)
      return 1 if k == 0 || k == n
      return 0 if k > n || k < 0

      # Use the formula: C(n, k) = n! / (k! * (n-k)!)
      # Optimize by calculating C(n, k) = C(n, k-1) * (n-k+1) / k
      result = 1
      k = [k, n - k].min # Take advantage of symmetry

      k.times do |i|
        result = result * (n - i) / (i + 1)
      end

      result
    end

    # Helper method to calculate (base^exp) % mod efficiently
    def power_mod(base, exp, mod)
      result = 1
      base %= mod

      while exp > 0
        result = (result * base) % mod if exp.odd?
        exp >>= 1
        base = (base * base) % mod
      end

      result
    end

    # 1625. Lexicographically Smallest String After Applying Operations
    # @param {String} s
    # @param {Integer} a
    # @param {Integer} b
    # @return {String}
    def find_lex_smallest_string(s, a, b)
      n = s.length
      res = s.dup
      doubled = s + s

      add = lambda do |t, n, a, start|
        min_val = 10
        times = 0

        # Evaluate all possible addition counts 0..9 to find minimal digit at t[start]
        10.times do |i|
          added = (t[start].ord - "0".ord + (i * a)) % 10
          if added < min_val
            min_val = added
            times = i
          end
        end

        # Apply chosen times uniformly across the parity group
        idx = start
        while idx < n
          cur = t[idx].ord - "0".ord
          t[idx] = (((cur + (times * a)) % 10) + "0".ord).chr
          idx += 2
        end
      end

      gcd = lambda do |x, y|
        x = x.abs
        y = y.abs
        x, y = y, x % y while y != 0
        x
      end

      g = gcd.call(b, n)

      # Enumerate rotation positions by steps of gcd(b, n)
      i = 0
      while i < n
        # substring of length n starting at i
        t = doubled[i, n].chars

        # Minimize odd indices first (1-based odd -> 0-based index 1,3,...)
        add.call(t, n, a, 1)

        # If b is odd, we can also affect even positions (0-based index 0,2,...)
        add.call(t, n, a, 0) if b.odd?

        t_str = t.join
        res = t_str if t_str < res

        i += g
      end

      res
    end

    # 2011. Final Value of Variable After Performing Operations
    # @param {String[]} operations
    # @return {Integer}
    def final_value_after_operations(operations)
      res = 0
      operations.each do |op|
        if op.include?("+")
          res += 1
        else
          res -= 1
        end
      end

      res
    end

    # 1716. Calculate Money in Leetcode Bank
    # @param {Integer} n
    # @return {Integer}
    def total_money(n)
      weeks = n / 7
      days = n % 7

      (1..days).sum + (days * weeks) + (weeks * (28 + (28 + ((weeks - 1) * 7))) / 2)
    end

    # 3370. Smallest Number With All Set Bits
    # @param {Integer} n
    # @return {Integer}
    def smallest_number(n)
      res = 1
      res = (res * 2) + 1 while res < n
      res
    end

    # 3228. Maximum Number of Operations to Move Ones to the End
    # # @param {String} s
    # @return {Integer}
    def max_operations(s)
      ones_count = 0
      res = 0
      i = 0

      while i < s.length
        if s[i] == "0"
          i += 1 while i + 1 < s.length && s[i + 1] == "0"
          res += ones_count
        else
          ones_count += 1
        end

        i += 1
      end
      res
    end

    # 2089. Find Target Indices After Sorting Array
    # @param {Integer[]} nums
    # @param {Integer} target
    # @return {Integer[]}
    def target_indices(nums, target)
      res = []
      nums.sort!.each_with_index do |num, i|
        res << i if num == target
      end

      res
    end

    # 3886. Sum of Sortable Integers
    # @param {Integer[]} nums
    # @return {Integer}
    def sortable_integers(nums)
      n = nums.length
      target = nums.sort

      # Collect all divisors of n in O(√n)
      divisors = []
      i = 1
      while i * i <= n
        if n % i == 0
          divisors << i
          divisors << (n / i) if i != n / i
        end
        i += 1
      end

      divisors.sum { |k| sortable?(nums, target, k) ? k : 0 }
    end

    # Can each block of length k be cyclically rotated to match target?
    def sortable?(nums, target, k)
      n = nums.length
      s = 0
      while s < n
        # Find the first decrease in the block; rotate so the element after it comes first
        r = 0
        j = s
        last = s + k - 1
        while j < last
          if nums[j] > nums[j + 1]
            r = j + 1 - s
            break
          end
          j += 1
        end

        # Compare the rotated block with the target block, without slicing
        t = 0
        while t < k
          return false if nums[s + ((r + t) % k)] != target[s + t]

          t += 1
        end

        s += k
      end
      true
    end

    # 3863. Minimum Operations to Sort a String
    # @param {String} s
    # @return {Integer}
    def min_operations(s)
      n = s.length

      # Case 1: already sorted
      return 0 if (0...n - 1).all? { |i| s[i] <= s[i + 1] }

      # Case 2: length 2 and unsorted, so the only allowed sorts are single characters
      return -1 if n == 2

      mn, mx = s.chars.minmax

      # Case 3: smallest is already first, or largest is already last
      return 1 if s[0] == mn || s[-1] == mx

      # Case 5: a smallest or largest character sits in the middle
      mid = s[1...n - 1]
      return 2 if mid.include?(mn) || mid.include?(mx)

      # Case 4: largest appears only at the front and smallest only at the back
      3
    end

    # 3942. Minimum Operations to Sort a Permutation
    # @param {Integer[]} nums
    # @return {Integer}
    def min_operations(nums)
      n = nums.size
      i0 = nums.index(0)

      inc = (0...n).all? { |k| nums[(i0 + k) % n] == k }
      dec = (0...n).all? { |k| nums[(i0 - k) % n] == k }

      candidates = []
      candidates.push(i0, n - i0 + 2) if inc # rotate left i0 times, or reverse + rotate + reverse
      candidates.push(i0 + 2, n - i0) if dec # rotate i0+1 times then reverse, or reverse then rotate
      candidates.empty? ? -1 : candidates.min
    end

    # 3644. Maximum K to Sort a Permutation
    # @param {Integer[]} nums
    # @return {Integer}
    def sort_permutation(nums)
      k = -1                      # in Ruby, -1 has every bit set, so it doesn't change an AND
      nums.each_with_index do |x, i|
        k &= x if x != i          # only AND together elements that are in the wrong place
      end
      k == -1 ? 0 : k             # nothing was misplaced, so the array is already sorted
    end

    # 1254. Number of Closed Island
    # @param {Integer[][]} grid
    # @return {Integer}
    DIRS = [[1, 0], [-1, 0], [0, 1], [0, -1]].freeze

    def closed_island(grid)
      m = grid.size
      n = grid[0].size
      count = 0

      (0...m).each do |i|
        (0...n).each do |j|
          next unless grid[i][j] == 0

          count += 1 if closed?(grid, i, j, m, n)
        end
      end

      count
    end

    def closed?(grid, si, sj, m, n)
      stack = [[si, sj]]
      grid[si][sj] = 1          # mark visited
      closed = true

      until stack.empty?
        x, y = stack.pop
        DIRS.each do |dx, dy|
          r = x + dx
          c = y + dy
          if r < 0 || r >= m || c < 0 || c >= n
            closed = false      # touched the edge, but keep exploring
          elsif grid[r][c].zero?
            grid[r][c] = 1
            stack << [r, c]
          end
        end
      end

      closed
    end

    # 3619. Count Islands With Total Value Divisible by K
    # @param {Integer[][]} grid
    # @param {Integer} k
    # @return {Integer}
    def count_islands(grid, k)
      m = grid.size
      n = grid[0].size
      ans = 0

      (0...m).each do |i|
        (0...n).each do |j|
          if grid[i][j] > 0
            sum = call(grid, i, j, m, n)
            ans += 1 if sum % k == 0
          end
        end
      end

      ans
    end

    def call(grid, si, sj, rows, cols)
      stack = [[si, sj]]
      sum = grid[si][sj]
      grid[si][sj] = 0

      until stack.empty?
        i, j = stack.pop

        DIRS.each do |dx, dy|
          x = i + dx
          y = j + dy

          next if x < 0 || x >= rows || y < 0 || y >= cols

          next unless grid[x][y] > 0

          sum += grid[x][y]
          stack << [x, y]
          grid[x][y] = 0
        end
      end

      sum
    end

    # 3963. Create Grid With Exactly One Path
    # @param {Integer} m
    # @param {Integer} n
    # @return {String[]}
    def create_grid(m, n)
      grid = Array.new(m) { Array.new(n, "#") }

      (0...n).each do |j|
        grid[0][j] = "."
      end

      (0...m).each do |i|
        grid[i][n - 1] = "."
      end

      grid.map(&:join)
    end

    # 3970. Shortest Path With At Most K Consecutive Identical Characters
    # @param {Integer} n
    # @param {Integer[][]} edges
    # @param {String} labels
    # @param {Integer} k
    # @return {Integer}
    def shortest_path(n, edges, labels, k)
      g = Array.new(n) { [] }
      edges.each do |u, v, w|
        g[u] << [v, w]
      end

      inf = (2**31) - 1 # Integer.MAX_VALUE
      dis = Array.new(n) { Array.new(k + 1, inf) }

      # [shortest path length, node index, number of consecutive identical letters at the end]
      pq = MinHeap.new

      dis[0][1] = 0
      pq.push([0, 0, 1])

      until pq.empty?
        d, x, cnt = pq.pop

        next if d > dis[x][cnt]
        return d if x == n - 1

        g[x].each do |y, w|
          new_cnt = labels[x] == labels[y] ? cnt + 1 : 1
          next if new_cnt > k

          nd = d + w
          if nd < dis[y][new_cnt]
            dis[y][new_cnt] = nd
            pq.push([nd, y, new_cnt])
          end
        end
      end

      -1
    end

    # Min-heap ordered by the first element of each entry (stands in for Java's PriorityQueue)
    class MinHeap
      def initialize
        @h = []
      end

      def empty?
        @h.empty?
      end

      def push(item)
        @h << item
        i = @h.size - 1
        while i > 0
          p = (i - 1) / 2
          break if @h[p][0] <= item[0]

          @h[i] = @h[p]
          i = p
        end
        @h[i] = item
      end

      def pop
        top = @h[0]
        last = @h.pop
        return top if @h.empty?

        size = @h.size
        i = 0
        loop do
          l = (2 * i) + 1
          break if l >= size

          r = l + 1
          c = r < size && @h[r][0] < @h[l][0] ? r : l
          break if @h[c][0] >= last[0]

          @h[i] = @h[c]
          i = c
        end
        @h[i] = last
        top
      end
    end
  end
end
