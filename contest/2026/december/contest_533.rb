module Contest
  module Year2026
    module December
      class Contest533
        # Q1. Total Score of Word
        # @param {String} word
        # @param {String} chars
        # @param {Integer[]} limits
        # @return {Integer}
        def word_score(word, chars, limits)
          # Each character in chars is unique, so map it straight to its cap.
          caps = {}
          chars.each_char.with_index { |c, i| caps[c] = limits[i] }

          # Tally the word once, then take the smaller of the count and its cap.
          # Characters absent from caps contribute 0.
          counts = Hash.new(0)
          word.each_char { |c| counts[c] += 1 if caps.key?(c) }

          counts.sum do |c, count|
            cap = caps[c]
            count < cap ? count : cap
          end
        end

        # Q2. Sum of Extremum Ratios of All Subarrays
        # @param {Integer[]} nums
        # @return {Integer}
        def sum_extremum_ratios(nums)
          # Since mn <= mx, floor(mn / mx) is 1 only when mn == mx and 0 otherwise.
          # So each subarray scores exactly when all its elements are equal, i.e. it
          # lies inside a maximal run of identical values. A run of length L holds
          # L * (L + 1) / 2 subarrays.
          total = 0
          run = 1

          (1...nums.size).each do |i|
            if nums[i] == nums[i - 1]
              run += 1
            else
              total += run * (run + 1) / 2
              run = 1
            end
          end

          total + (run * (run + 1) / 2)
        end

        # Q3. Count Good Arrays
        # @param {Integer[]} nums
        # @return {Integer}
        def count_good_arrays(nums)
          # dp[v] = number of good prefixes ending in value v. A value v at the
          # next index may follow only v-1, v or v+1, so each new entry is the sum
          # of those three neighbours, restricted to v <= nums[i].
          mod = 1_000_000_007
          max_val = 100
          dp = Array.new(max_val + 2, 0)
          v = 1
          while v <= nums[0]
            dp[v] = 1
            v += 1
          end

          i = 1
          while i < nums.size
            m = nums[i]
            ndp = Array.new(max_val + 2, 0)
            v = 1
            while v <= m
              ndp[v] = (dp[v - 1] + dp[v] + dp[v + 1]) % mod
              v += 1
            end
            dp = ndp
            i += 1
          end

          ans = 0
          v = 1
          while v <= nums[-1]
            ans += dp[v]
            v += 1
          end
          ans % mod
        end

        # Q4. Sum of Subarray Extremum Ratios IV
        # @param {Integer[]} nums
        # @return {Integer}
        def sum_extremum_ratios_iv(nums)
          n = nums.size
          max_value = nums.max
          inf = max_value + 1
          # 1-based with value-infinity sentinels at 0 and n + 1, so the monotone
          # stacks and binary-lifting tables never need nil checks.
          a = Array.new(n + 2)
          a[0] = inf
          a[n + 1] = inf
          i = 1
          while i <= n
            a[i] = nums[i - 1]
            i += 1
          end

          # For each i, the maximal interval [lmin[i], rmin[i]] in which a[i] is the
          # unique minimum: bounded by the nearest strictly smaller elements.
          lmin = Array.new(n + 2)
          rmin = Array.new(n + 2)
          stack = []
          i = 1
          while i <= n
            stack.pop while !stack.empty? && a[stack[-1]] > a[i]
            lmin[i] = stack.empty? ? 1 : stack[-1] + 1
            stack << i
            i += 1
          end
          stack.clear
          i = n
          while i >= 1
            stack.pop while !stack.empty? && a[stack[-1]] > a[i]
            rmin[i] = stack.empty? ? n : stack[-1] - 1
            stack << i
            i -= 1
          end

          # pge[i] = nearest position left of i with a larger value; nge[i] = same
          # on the right. Following either chain visits strictly increasing values,
          # so binary lifting can find the nearest blocker with value > threshold.
          pge = Array.new(n + 2, 0)
          nge = Array.new(n + 2, n + 1)
          stack.clear
          i = 1
          while i <= n
            stack.pop while !stack.empty? && a[stack[-1]] < a[i]
            pge[i] = stack.empty? ? 0 : stack[-1]
            stack << i
            i += 1
          end
          stack.clear
          i = n
          while i >= 1
            stack.pop while !stack.empty? && a[stack[-1]] < a[i]
            nge[i] = stack.empty? ? n + 1 : stack[-1]
            stack << i
            i -= 1
          end

          levels = n.bit_length
          up_l = [pge]
          up_r = [nge]
          k = 1
          while k < levels
            prev_l = up_l[-1]
            prev_r = up_r[-1]
            cur_l = Array.new(n + 2)
            cur_r = Array.new(n + 2)
            j = 0
            while j <= n + 1
              cur_l[j] = prev_l[prev_l[j]]
              cur_r[j] = prev_r[prev_r[j]]
              j += 1
            end
            up_l << cur_l
            up_r << cur_r
            k += 1
          end

          # Every subarray is counted at its unique minimum i, inside [lmin, rmin].
          # For a threshold T, the subarrays containing i with all values <= T are
          # exactly those inside the component of values <= T around i, clamped to
          # the minimum interval. Grouping by quotient j = floor(max / a[i]):
          # max in [j*a[i], (j+1)*a[i] - 1] contributes j per subarray.
          total = 0
          i = 1
          while i <= n
            v = a[i]
            li = lmin[i]
            ri = rmin[i]
            count_below = 0
            multiple = v
            j = 1
            while multiple <= max_value
              limit = multiple + v - 1
              limit = max_value if limit > max_value

              left = i
              right = i
              k = levels - 1
              while k >= 0
                u = up_l[k][left]
                left = u if a[u] <= limit
                u = up_r[k][right]
                right = u if a[u] <= limit
                k -= 1
              end

              lc = pge[left] + 1
              rc = nge[right] - 1
              lc = li if lc < li
              rc = ri if rc > ri
              count_now = (i - lc + 1) * (rc - i + 1)

              total += j * (count_now - count_below)
              count_below = count_now

              multiple += v
              j += 1
            end
            i += 1
          end

          total
        end
      end
    end
  end
end
