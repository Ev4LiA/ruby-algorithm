module DailyChallenge
  module Year2027
    class January
      # 278. First Bad Version
      # The is_bad_version API is already defined for you.
      # @param {Integer} version
      # @return {boolean} whether the version is bad
      # def is_bad_version(version):

      # @param {Integer} n
      # @return {Integer}
      def first_bad_version(n)
        high = n
        low = 1
        while low < high
          mid = low + ((high - low) / 2)
          if is_bad_version(mid)
            high = mid
          else
            low = mid + 1
          end
        end
        low
      end

      # 1796. Second Largest Digit in a String
      # @param {String} s
      # @return {Integer}
      def second_highest(s)
        first = second = -1
        s.each_char do |c|
          next unless c.between?("0", "9")

          d = c.to_i
          if d > first
            second = first
            first = d
          elsif d < first && d > second
            second = d
          end
        end
        second
      end
    end
  end
end
