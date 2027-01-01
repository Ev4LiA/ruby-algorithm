module Contest
  module Year2026
    module November
      class Contest529
        # Count Dominant Elements
        # @param {Integer[]} nums
        # @return {Integer}
        def count_dominant(nums)
          n = nums.size
          ans = 0

          n.times do |i|
            left = i > 0 ? nums[i - 1] : nil
            right = i + 1 < n ? nums[i + 1] : nil
            neighbors = [left, right].compact
            ans += 1 if neighbors.empty? || nums[i] * neighbors.size >= neighbors.sum
          end

          ans
        end

        # Minimum Cost to Make All Elements Equal
        # @param {Integer[]} nums
        # @return {Integer}
        def minimum_cost(nums)
          n = nums.size
          ans = Float::INFINITY
          i = 0

          while i < n
            j = i
            j += 1 while j + 1 < n && nums[j + 1] == nums[i]

            # Spreading a block [i, j] left needs pivot i, right needs pivot j, and a
            # pivot must be strictly inside the array. Every element outside the block
            # is rewritten once, each at cost nums[i].
            left_ok = i == 0 || i < n - 1
            right_ok = j == n - 1 || j > 0
            ans = [ans, nums[i] * (i + n - 1 - j)].min if left_ok && right_ok

            i = j + 1
          end

          ans
        end

        # Minimum Activation Time
        # @param {Integer} n
        # @param {Integer[][]} edges
        # @param {Integer[]} required_signals
        # @return {Integer[]}
        def minimum_time(n, edges, required_signals)
          adj = Array.new(n) { [] }
          edges.each { |u, v, d| adj[u] << [v, d] }

          active = Array.new(n, -1)
          received = Array.new(n, 0)
          heap = MinHeap.new

          # Node 0 activates at 0 and fires its edges no matter what it requires.
          active[0] = 0
          adj[0].each { |v, d| heap.push([d, v]) }

          # Signals arrive in non-decreasing time order, so the arrival that brings a
          # node to its requirement is the earliest possible activation time.
          until heap.empty?
            time, v = heap.pop
            next if active[v] != -1

            received[v] += 1
            next if received[v] < required_signals[v]

            active[v] = time
            adj[v].each { |w, d| heap.push([time + d, w]) }
          end

          active
        end

        # Binary min-heap ordered by the first element of each [time, node] entry.
        class MinHeap
          def initialize
            @data = []
          end

          def empty?
            @data.empty?
          end

          def push(item)
            @data << item
            idx = @data.size - 1
            while idx > 0
              parent = (idx - 1) / 2
              break if @data[parent][0] <= @data[idx][0]

              @data[parent], @data[idx] = @data[idx], @data[parent]
              idx = parent
            end
          end

          def pop
            top = @data[0]
            last = @data.pop
            unless @data.empty?
              @data[0] = last
              idx = 0
              loop do
                left = idx * 2 + 1
                right = left + 1
                break if left >= @data.size

                smallest = right < @data.size && @data[right][0] < @data[left][0] ? right : left
                break if @data[idx][0] <= @data[smallest][0]

                @data[idx], @data[smallest] = @data[smallest], @data[idx]
                idx = smallest
              end
            end
            top
          end
        end
      end
    end
  end
end
