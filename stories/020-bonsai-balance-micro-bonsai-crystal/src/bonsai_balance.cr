require "./models/transaction"
require "./models/bonsai"
require "csv"

def usage
  puts "Usage: cat transactions.csv | crystal run src/bonsai_balance.cr"
  exit 1
end

# Parse CSV from STDIN: expect header row, columns: date,amount,description,category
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

puts "Final Bonsai Balance: #{bonsai.balance}"
puts "Transactions:"
bonsai.transactions.each do |tx|
  puts "#{tx.date} | #{tx.amount} | #{tx.description} | #{tx.category}"
end
