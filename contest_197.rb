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

  # @param {String} s
  # @return {String}
  def decrypt_message(s); end
end
