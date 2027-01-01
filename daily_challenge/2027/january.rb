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
    end
  end
end
