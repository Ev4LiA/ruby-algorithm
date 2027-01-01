module Biweekly
  class Contest198
    # @param {Integer[]} nums
    # @return {Float}
    def extremum_ratio_sum(nums)
      total = 0.0
      n = nums.length

      # n <= 100, so enumerate every subarray while extending its right end and
      # carry the running max/min instead of rescanning each slice.
      (0...n).each do |left|
        mx = mn = nums[left]
        (left...n).each do |right|
          v = nums[right]
          mx = v if v > mx
          mn = v if v < mn
          total += mx / mn.to_f
        end
      end

      total
    end

    # Q2. Count Valid Subarrays
    # @param {Integer[]} nums
    # @return {Integer}
    def count_valid_subarrays(nums)
      seen = {}
      count = 0

      # A valid subarray's equal endpoints must be consecutive occurrences of
      # that value: any same value in between would make it occur 3+ times.
      # Each consecutive occurrence pair is exactly one valid subarray, so a
      # number that has appeared before adds one to the total.
      nums.each do |num|
        if seen[num]
          count += 1
        else
          seen[num] = true
        end
      end

      count
    end

    # Q3. Maximum Score With Switching and Decay Penalties I
    # @param {Integer[][]} events
    # @param {Integer[][]} transition_cost
    # @param {Integer[]} decay
    # @return {Integer}
    def max_score(events, transition_cost, decay)
      n = events.length
      neg_inf = -(10**18)

      # dp[s][len] = best score up to the previous step in state s with a run
      # of `len` consecutive steps of s. A stay from run length `len` pays
      # decay[s] * len, which is exactly the `k` from the statement.
      dp = Array.new(3) { Array.new(n + 1, neg_inf) }
      3.times { |s| dp[s][1] = events[0][s] }

      (1...n).each do |i|
        next_dp = Array.new(3) { Array.new(n + 1, neg_inf) }
        best_by_state = dp.map(&:max)

        3.times do |s|
          # Staying in s extends the run; the decay penalty grows with len.
          (1..i).each do |len|
            cur = dp[s][len]
            next if cur == neg_inf

            score = cur + events[i][s] - decay[s] * len
            next_dp[s][len + 1] = score if score > next_dp[s][len + 1]
          end

          # Switching resets the run to length 1 and pays transitionCost once,
          # so only the best previous run length for state s matters.
          best = best_by_state[s]
          next if best == neg_inf

          3.times do |t|
            next if t == s

            score = best + events[i][t] - transition_cost[s][t]
            next_dp[t][1] = score if score > next_dp[t][1]
          end
        end

        dp = next_dp
      end

      dp.map(&:max).max
    end
  end
end
