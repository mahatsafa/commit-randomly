require "./models/transaction"
require "./models/bonsai"
require "./ascii_bonsai"
require "csv"

def usage
  puts "Usage: cat transactions.csv | crystal run src/bonsai_balance.cr"
  exit 1
end

bonsai = Bonsai.new

if STDIN.tty?
  usage
end

CSV.new(STDIN, headers: true).each do |row|
  begin
    transaction = Transaction.from_csv_row(row)
    bonsai.add_transaction(transaction)
  rescue ex : Exception
    STDERR.puts "Skipping malformed row: #{ex.message}"
  end
end

# --- Bonsai streak simulation ---

# Build a per-day debit/credit summary: date -> {credit, debit}
require "set"

by_day = {} of Time::Span => {credit: Float64, debit: Float64}
bonsai.transactions.each do |tx|
  day = tx.date.at_beginning_of_day - Time::Epoch
  entry = by_day[day]? || {credit: 0.0, debit: 0.0}
  if tx.type == Transaction::Type::Credit
    entry = {credit: entry[:credit] + tx.amount, debit: entry[:debit]}
  else
    entry = {credit: entry[:credit], debit: entry[:debit] + tx.amount.abs}
  end
  by_day[day] = entry
end

# Sort days
sorted_days = by_day.keys.sort

# Classify each day as :credit, :debit, or :neutral
day_types = [] of Symbol
sorted_days.each do |day|
  v = by_day[day]
  if v[:credit] > v[:debit]
    day_types << :credit
  elsif v[:debit] > v[:credit]
    day_types << :debit
  else
    day_types << :neutral
  end
end

# Look for current streak at the end
streak_type = nil
streak_len = 0

if day_types.size > 0
  streak_type = day_types.last
  i = day_types.size - 1
  while i >= 0 && day_types[i] == streak_type
    streak_len += 1
    i -= 1
  end
end

# Pick growth mode and print streak info
growth_mode = AsciiBonsai::GrowthMode::Normal
case streak_type
when :credit
  if streak_len >= 3
    growth_mode = AsciiBonsai::GrowthMode::Growth
  elsif streak_len == 2
    growth_mode = AsciiBonsai::GrowthMode::Neutral
  else
    growth_mode = AsciiBonsai::GrowthMode::Normal
  end
when :debit
  if streak_len >= 3
    growth_mode = AsciiBonsai::GrowthMode::Decay
  elsif streak_len == 2
    growth_mode = AsciiBonsai::GrowthMode::Neutral
  else
    growth_mode = AsciiBonsai::GrowthMode::Normal
  end
when :neutral
    growth_mode = AsciiBonsai::GrowthMode::Neutral
end

puts AsciiBonsai.render(bonsai.health, growth_mode)
puts ""
puts "Final Bonsai Balance: #{bonsai.balance}"
puts "Final Bonsai Health:  #{bonsai.health} / 100"
if streak_type
  puts "Recent Day Streak: #{streak_type.to_s.capitalize} x #{streak_len} (Bonsai #{growth_mode})"
end
puts "Transactions:"
bonsai.transactions.each do |tx|
  kind = tx.type == Transaction::Type::Credit ? "CREDIT" : "DEBIT "
  puts "#{tx.date} | #{("%7.2f" % tx.amount)} | #{kind} | #{tx.description} | #{tx.category}"
end
