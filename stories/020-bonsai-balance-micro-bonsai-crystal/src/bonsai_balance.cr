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

puts AsciiBonsai.render(bonsai.health)
puts ""
puts "Final Bonsai Balance: #{bonsai.balance}"
puts "Final Bonsai Health:  #{bonsai.health} / 100"
puts "Transactions:"
bonsai.transactions.each do |tx|
  kind = tx.type == Transaction::Type::Credit ? "CREDIT" : "DEBIT "
  puts "#{tx.date} | #{("%7.2f" % tx.amount)} | #{kind} | #{tx.description} | #{tx.category}"
end
