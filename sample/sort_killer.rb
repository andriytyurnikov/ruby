# Builds an input that makes Array#sort slow, then sorts it.
#
#   ruby sort_killer.rb [size]
#
# The block below is the adversary from M. D. McIlroy, "A Killer Adversary for
# Quicksort" (1999).  It decides the value of each element only when the sort
# asks, so that every pivot turns out to be a bad one.  What it decided is then
# an ordinary array of Integers that is just as bad without the block.

def killer(size)
  undecided = size
  value = Array.new(size, undecided)
  decided = -1
  candidate = 0
  (0...size).to_a.sort do |x, y|
    if value[x] == undecided && value[y] == undecided
      value[x == candidate ? x : y] = (decided += 1)
    end
    if value[x] == undecided
      candidate = x
    elsif value[y] == undecided
      candidate = y
    end
    value[x] <=> value[y]
  end
  value
end

def report(name, ary)
  comparisons = 0
  ary.sort {|a, b| comparisons += 1; a <=> b}
  seconds = 3.times.map do
    start = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    ary.sort
    Process.clock_gettime(Process::CLOCK_MONOTONIC) - start
  end.min
  printf("%-7s %12d comparisons %10.1f ms\n", name, comparisons, seconds * 1000)
end

size = (ARGV[0] || 20_000).to_i
puts RUBY_DESCRIPTION
report("random", (0...size).to_a.shuffle(random: Random.new(42)))
report("killer", killer(size))
