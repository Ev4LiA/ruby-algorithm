module Biweekly
  class Contest197
    # Q1. Time Needed to Receive Candy
    # @param {Integer} num_adults
    # @param {Integer} num_children
    # @return {Integer}
    def time_needed_to_receive_candy(num_adults, num_children)
      adults = num_adults
      children = num_children + 1 # num_children children ahead of Bob, plus Bob himself
      served_children = 0
      time = 0

      loop do
        # Each bag: 4 candies to adults, 8 to children; a queue's unused share
        # is handed to the other queue, so take the max of what it needs.
        adults_take = [adults, 4].min
        children_take = [children - served_children, 8 + (4 - adults_take)].min

        adults -= adults_take
        served_children += children_take

        # Bob is the last child, so he gets his candy once every child is served.
        return time if served_children >= children

        time += 5
      end
    end

    # Q2. Decrypt Message
    # @param {String} s
    # @return {String}
    def decrypt(s)
      s.split(" ").map do |token|
        word, key = token.split("#")
        shift = key.to_i % 26

        # Ruby's % on negative integers already wraps into [0, 25], so no extra +26.
        word.bytes.map { |b| ((b - 97 - shift) % 26) + 97 }.pack("C*")
      end.join(" ")
    end

    # Q3. Rearrange Array to Avoid Prefix Sum k
    # @param {Integer[]} nums
    # @param {Integer} k
    # @return {Integer[]}
    def rearrange_to_avoid_prefix_sum(nums, k)
      a = nums.sort
      total = a.sum

      return a if total < k # every prefix sum is at most total
      return [] if total == k # the whole-array prefix is always k

      # total > k: sorted prefix sums strictly increase, so at most one can hit k.
      sum = 0
      hit = a.index { |v| (sum += v) == k }
      return a if hit.nil?

      x = a[hit]
      # Any later element larger than a[hit] works: prefixes before `hit` stay
      # below k, while every prefix from `hit` on gains (a[j] - x) > 0 and so
      # jumps past k; prefixes after j are untouched. total > k guarantees a
      # later element exists.
      if (j = (hit + 1...a.length).find { |t| a[t] != x })
        a[hit], a[j] = a[j], a[hit]
        return a
      end

      # a[hit..] are all x. If the whole array is x, every arrangement has
      # prefix sums x, 2x, ..., so k = i * x is unavoidable.
      return [] if a[0] == x

      # Otherwise move the smallest element to the end: the strict prefix sums
      # stay below k, and the x-tail yields k + m*x - a[0], never k because
      # 0 < a[0] < x.
      [a[1..], a[0]].flatten
    end
  end
end
