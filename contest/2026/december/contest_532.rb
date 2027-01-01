module Contest
  module Year2026
    module December
      class Contest532
        # Q1. Longest Good Subsequence
        # @param {Integer[]} nums
        # @return {Integer}
        def max_good_subsequence(nums)
          n = nums.size
          # Sieve every possible index gap once; gaps are bounded by n - 1.
          is_prime = Array.new(n, false)
          (2...n).each { |v| is_prime[v] = true }
          (2...n).each do |p|
            next unless is_prime[p]

            (p * p...n).step(p) { |m| is_prime[m] = false }
          end

          # dp[i] = length of the longest good subsequence ending exactly at i.
          # A predecessor j is usable only when i - j is prime, so dp[i] is 1 (just
          # nums[i]) or one more than the best such j.
          dp = Array.new(n, 1)
          best = 1

          (1...n).each do |i|
            (0...i).each do |j|
              next unless is_prime[i - j]

              dp[i] = dp[j] + 1 if dp[j] + 1 > dp[i]
            end
            best = dp[i] if dp[i] > best
          end

          best
        end

        # Q2. Count Pairs with Equal Digit Sum at Distance >= d
        # @param {Integer[]} nums
        # @param {Integer} d
        # @return {Integer}
        def count_valid_pairs(nums, d)
          n = nums.size
          # Sweeping j left to right, the eligible left partners are exactly the
          # indices 0..j-d, so only one index joins the histogram per step: index
          # j-d. Every earlier match found there also satisfies j' - i >= d, so the
          # counts never need to be pruned.
          digit_sum = ->(v) { v.digits.sum }
          counts = Hash.new(0)
          pairs = 0

          n.times do |j|
            k = j - d
            counts[digit_sum.call(nums[k])] += 1 if k >= 0

            pairs += counts[digit_sum.call(nums[j])]
          end

          pairs
        end

        # Q3. Longest Good Subsequence on Prime Value Gaps
        # @param {Integer[]} nums
        # @return {Integer}
        def longest_good_subsequence(nums)
          n = nums.size
          limit = nums.max - nums.min
          sieve = prime_table(limit)

          # dp[i] = longest good subsequence ending exactly at index i, since a
          # predecessor j is allowed only when |nums[i] - nums[j]| is prime.
          dp = Array.new(n, 1)
          best = 1

          (1...n).each do |i|
            (0...i).each do |j|
              gap = nums[i] - nums[j]
              gap = -gap if gap.negative?
              next unless gap == 2 || (gap > 2 && gap.odd? && sieve.getbyte((gap - 1) >> 1) == 1)

              dp[i] = dp[j] + 1 if dp[j] + 1 > dp[i]
            end
            best = dp[i] if dp[i] > best
          end

          best
        end

        private

        # Byte string slot k holds 1 when the odd value 2k + 1 is prime; the single
        # even prime, 2, is special cased at the lookup. Even gaps are skipped, so
        # the full 10^7 value range needs only ~5 MB and half the marking work.
        # Primality does not depend on the input, so a wide table is kept between
        # calls and a narrower range simply reuses it.
        def prime_table(limit)
          @prime_limit ||= -1
          return @prime_table if limit <= @prime_limit

          sieve = "\x01".b * (limit / 2 + 1)
          sieve.setbyte(0, 0) # 1 is not prime
          v = 3
          while v * v <= limit
            if sieve.getbyte((v - 1) >> 1) == 1
              m = v * v
              step = v * 2
              while m <= limit
                sieve.setbyte((m - 1) >> 1, 0)
                m += step
              end
            end
            v += 2
          end

          @prime_limit = limit
          @prime_table = sieve
        end
      end
    end
  end
end
