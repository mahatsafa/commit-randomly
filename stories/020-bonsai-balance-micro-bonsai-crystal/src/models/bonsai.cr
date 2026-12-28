require "./transaction"

class Bonsai
  getter transactions : Array(Transaction)
  getter balance : Float64

  def initialize
    @transactions = [] of Transaction
    @balance = 0.0
  end

  def add_transaction(tx : Transaction)
    @transactions << tx
    @balance += tx.amount
  end
end
