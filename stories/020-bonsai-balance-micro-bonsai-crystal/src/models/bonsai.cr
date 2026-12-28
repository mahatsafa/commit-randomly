require "./transaction"

class Bonsai
  getter transactions : Array(Transaction)
  getter balance : Float64
  getter health : Int32

  # health: starts at 50; 0 = dead stick, 100 = thriving
  def initialize
    @transactions = [] of Transaction
    @balance = 0.0
    @health = 50
  end

  def add_transaction(tx : Transaction)
    @transactions << tx
    @balance += tx.amount
    adjust_health(tx)
  end

  private def adjust_health(tx : Transaction)
    case tx.type
    when Transaction::Type::Credit
      delta = tx.amount.abs < 1.0 ? 1 : (tx.amount.abs / 10).to_i
      @health += delta
    when Transaction::Type::Debit
      delta = tx.amount.abs < 1.0 ? 1 : (tx.amount.abs / 10).to_i
      @health -= delta
    end
    @health = Math.max(0, Math.min(100, @health))
  end
end
