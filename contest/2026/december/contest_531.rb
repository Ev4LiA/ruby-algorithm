module Contest
  module Year2026
    module December
      class Contest531
        # Q1. Apply Updates After K Steps
        # @param {Integer[]} nums
        # @param {Integer} k
        # @return {Integer[]}
        def updated_nums(nums, k)
          n = nums.size

          k.times do
            # Every change must be derived from the untouched nums of this step, so
            # the deltas are collected first and applied only after the full scan.
            updated = nums.dup

            n.times do |i|
              updated[i] += 1 if i > 0 && nums[i] > nums[i - 1]
              updated[i] -= 1 if i < n - 1 && nums[i] <= nums[i + 1]
            end

            nums = updated
          end

          nums
        end

        # Q2. Minimum Steps to Reach Target Through Open Sides
        # Bit 0 = Up (1), bit 1 = Right (2), bit 2 = Down (4), bit 3 = Left (8).
        # @param {Integer[][]} grid
        # @param {Integer[]} target
        # @return {Integer}
        def min_steps(grid, target)
          m = grid.size
          n = grid[0].size
          # Every move costs exactly 1, so a multi-source BFS from all entrances
          # yields the shortest distance for each reachable cell.
          dist = Array.new(m) { Array.new(n, -1) }
          queue = []

          (0...m).each do |r|
            (0...n).each do |c|
              mask = grid[r][c]
              entrance = (r.zero? && mask & 1 != 0) ||
                         (c == n - 1 && mask & 2 != 0) ||
                         (r == m - 1 && mask & 4 != 0) ||
                         (c.zero? && mask & 8 != 0)
              next unless entrance

              dist[r][c] = 1
              queue << [r, c]
            end
          end

          # [d_row, d_col, bit_of_the_side_travelled, bit_of_the_opposite_side]
          moves = [[-1, 0, 1, 4], [0, 1, 2, 8], [1, 0, 4, 1], [0, -1, 8, 2]]

          head = 0
          while head < queue.size
            r, c = queue[head]
            head += 1
            step = dist[r][c]

            moves.each do |dr, dc, out_bit, in_bit|
              next if grid[r][c] & out_bit == 0

              nr = r + dr
              nc = c + dc
              next if nr.negative? || nr >= m || nc.negative? || nc >= n
              next unless grid[nr][nc] & in_bit != 0
              next if dist[nr][nc] != -1

              dist[nr][nc] = step + 1
              queue << [nr, nc]
            end
          end

          dist[target[0]][target[1]]
        end

        # Q3. Minimum Operations to Make Array Palindromic
        # @param {Integer[]} nums
        # @return {Integer}
        def min_operations(nums)
          n = nums.size
          # Replacing x by y fuses those two values into one group permanently, so a
          # mirrored pair (i, n-1-i) forces its two values into the same group and
          # exactly one operation performs one such fusion. Groups are therefore the
          # connected components of the pair graph, and a component of size s needs
          # s - 1 fusions, so counting successful unions gives the answer directly.
          parent = {}

          find = lambda do |v|
            parent[v] ||= v
            root = v
            root = parent[root] while parent[root] != root
            while parent[v] != root # path compression keeps later finds near O(1)
              parent[v], v = root, parent[v]
            end
            root
          end

          ops = 0
          (0...n / 2).each do |i|
            a = nums[i]
            b = nums[n - 1 - i]
            next if a == b

            root_a = find.call(a)
            root_b = find.call(b)
            next if root_a == root_b

            parent[root_a] = root_b
            ops += 1
          end

          ops
        end
      end
    end
  end
end
