module Contest
  module Year2026
    module December
      class Contest534
        # Q1. Maximum Reachable Level
        # @param {Integer} x
        # @param {Integer} fast_rate
        # @param {Integer} slow_rate
        # @param {Integer} t
        # @return {Integer}
        def max_level(x, fast_rate, slow_rate, t)
          # Only levels up to 100 exist, so walk the transitions: cost switches
          # from fast_rate to slow_rate once the current level reaches 70.
          level = x
          while level < 100
            cost = level < 70 ? fast_rate : slow_rate
            break if t < cost
            t -= cost
            level += 1
          end
          level
        end

        # Q2. Minimum Permutation Difference
        # @param {String} s
        # @param {String} t
        # @return {Integer}
        def min_permutation_difference(s, t)
          # For a single character, pairing its occurrences in sorted order is
          # optimal: if a1 < a2 and b1 > b2, then |a1 - b1| + |a2 - b2| <=
          # |a1 - b2| + |a2 - b1|, so crossing pairs can never beat order-preserving
          # ones. Scanning left to right leaves each position list already sorted.
          s_pos = Array.new(26) { [] }
          t_pos = Array.new(26) { [] }

          s.each_char.with_index { |c, i| s_pos[c.ord - 97] << i }
          t.each_char.with_index { |c, i| t_pos[c.ord - 97] << i }

          total = 0
          26.times do |c|
            a = s_pos[c]
            b = t_pos[c]
            a.each_index { |k| total += (a[k] - b[k]).abs }
          end
          total
        end

        # Q3. Number of Subarrays With Bitwise AND Equal to GCD I
        # @param {Integer[]} nums
        # @return {Integer}
        def count_subarrays_with_and_equal_gcd(nums)
          # Compress subarrays ending at the current index into runs of starts that
          # share a value: extending a subarray can only clear bits of AND or take a
          # divisor for GCD, so each list is strictly decreasing in value and has
          # O(log V) entries. Both lists cover the same starts shortest-to-longest,
          # so walk them together and count the overlap where the values agree.
          total = 0
          and_states = []
          gcd_states = []

          nums.each do |x|
            next_and = [[x, 1]]
            and_states.each do |val, count|
              nv = val & x
              if next_and[-1][0] == nv
                next_and[-1][1] += count
              else
                next_and << [nv, count]
              end
            end
            and_states = next_and

            next_gcd = [[x, 1]]
            gcd_states.each do |val, count|
              nv = val.gcd(x)
              if next_gcd[-1][0] == nv
                next_gcd[-1][1] += count
              else
                next_gcd << [nv, count]
              end
            end
            gcd_states = next_gcd

            ai = 0
            gi = 0
            a_rem = and_states[0][1]
            g_rem = gcd_states[0][1]
            while ai < and_states.size && gi < gcd_states.size
              take = a_rem < g_rem ? a_rem : g_rem
              total += take if and_states[ai][0] == gcd_states[gi][0]
              a_rem -= take
              g_rem -= take
              if a_rem == 0
                ai += 1
                a_rem = ai < and_states.size ? and_states[ai][1] : 0
              end
              if g_rem == 0
                gi += 1
                g_rem = gi < gcd_states.size ? gcd_states[gi][1] : 0
              end
            end
          end

          total
        end

        # Q4. Number of Subarrays With Bitwise AND Equal to GCD II
        # @param {Integer[]} nums
        # @param {Integer[][]} queries
        # @return {Integer[]}
        def count_subarrays_with_and_equal_gcd_ii(nums, queries)
          n = nums.size
          # Bucket each query by its right end so a left-to-right sweep over ends
          # sees every good subarray that can belong to it.
          by_r = Array.new(n) { [] }
          queries.each_with_index { |qr, i| by_r[qr[1]] << [qr[0], i] }

          # Two Fenwick trees give range add + prefix sum over start indices, so we
          # can activate all good subarrays ending at j as +1 over their start range.
          bit1 = Array.new(n + 1, 0)
          bit2 = Array.new(n + 1, 0)
          ans = Array.new(queries.size, 0)

          total = 0
          and_states = []
          gcd_states = []

          j = 0
          while j < n
            x = nums[j]

            next_and = [[x, 1]]
            and_states.each do |val, count|
              nv = val & x
              last = next_and[-1]
              if last[0] == nv
                last[1] += count
              else
                next_and << [nv, count]
              end
            end
            and_states = next_and

            next_gcd = [[x, 1]]
            gcd_states.each do |val, count|
              nv = val.gcd(x)
              last = next_gcd[-1]
              if last[0] == nv
                last[1] += count
              else
                next_gcd << [nv, count]
              end
            end
            gcd_states = next_gcd

            # Both state lists cover starts j, j-1, ..., 0 in that order, so the
            # overlap walk yields contiguous start runs. Matching adjacent runs are
            # merged before one Fenwick range update.
            ai = 0
            gi = 0
            a_rem = and_states[0][1]
            g_rem = gcd_states[0][1]
            cur_hi = j
            run_lo = -1
            run_hi = -1

            while ai < and_states.size && gi < gcd_states.size
              take = a_rem < g_rem ? a_rem : g_rem
              piece_hi = cur_hi
              piece_lo = cur_hi - take + 1
              if and_states[ai][0] == gcd_states[gi][0]
                total += take
                if run_lo == -1
                  run_lo = piece_lo
                  run_hi = piece_hi
                else
                  run_lo = piece_lo
                end
              elsif run_lo != -1
                add_bit_range(bit1, bit2, n, run_lo, run_hi)
                run_lo = -1
              end

              cur_hi -= take
              a_rem -= take
              g_rem -= take
              if a_rem == 0
                ai += 1
                a_rem = ai < and_states.size ? and_states[ai][1] : 0
              end
              if g_rem == 0
                gi += 1
                g_rem = gi < gcd_states.size ? gcd_states[gi][1] : 0
              end
            end
            add_bit_range(bit1, bit2, n, run_lo, run_hi) if run_lo != -1

            by_r[j].each do |l, idx|
              pref = l == 0 ? 0 : bit_prefix_sum(bit1, bit2, l - 1)
              ans[idx] = total - pref
            end

            j += 1
          end

          ans
        end

        private

        # Add +1 to every start in [lo, hi] using the range-add / prefix-sum pair.
        def add_bit_range(bit1, bit2, n, lo, hi)
          bit_add(bit1, n, lo + 1, 1)
          bit_add(bit1, n, hi + 2, -1)
          bit_add(bit2, n, lo + 1, lo)
          bit_add(bit2, n, hi + 2, -(hi + 1))
        end

        # Sum of current values at indices 0..x.
        def bit_prefix_sum(bit1, bit2, x)
          p = x + 1
          p * bit_sum(bit1, p) - bit_sum(bit2, p)
        end

        def bit_add(bit, n, idx, delta)
          while idx <= n
            bit[idx] += delta
            idx += idx & -idx
          end
        end

        def bit_sum(bit, idx)
          s = 0
          while idx > 0
            s += bit[idx]
            idx -= idx & -idx
          end
          s
        end
      end
    end
  end
end
