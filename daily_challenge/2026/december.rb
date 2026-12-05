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
end
