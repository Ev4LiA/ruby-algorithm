class December2026
  # 3561. Resulting String After Adjacent Removals
  # @param {String} s
  # @return {String}
  def resulting_string(s)
    stack = []
    s.each_byte do |c|
      if !stack.empty? && ((d = (stack[-1] - c).abs) == 1 || d == 25)
        stack.pop
      else
        stack << c
      end
    end
    stack.pack("C*")
  end

  # 2097. Valid Arrangement of Pairs
  # @param {Integer[][]} pairs
  # @return {Integer[][]}
  def valid_arrangement(pairs)
    graph = Hash.new { |h, k| h[k] = [] }
    degree = Hash.new(0) # out-degree minus in-degree

    pairs.each do |a, b|
      graph[a] << b
      degree[a] += 1
      degree[b] -= 1
    end

    # Start at the node with one more outgoing edge than incoming, if there is one
    start = pairs[0][0]
    degree.each do |node, d|
      if d == 1
        start = node
        break
      end
    end

    # Iterative Hierholzer's (no recursion, so deep inputs can't overflow the stack)
    stack = [start]
    path = []
    until stack.empty?
      node = stack.last
      if graph[node].empty?
        path << stack.pop
      else
        stack << graph[node].pop
      end
    end

    path.reverse.each_cons(2).to_a
  end
end
