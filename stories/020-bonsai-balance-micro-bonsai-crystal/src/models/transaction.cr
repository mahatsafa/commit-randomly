require "time"
require "csv"

class Transaction
  getter date : Time
  getter amount : Float64
  getter description : String
  getter category : String

  def initialize(@date : Time, @amount : Float64, @description : String, @category : String)
  end

  # Expects: date,amount,description,category
  def self.from_csv_row(row : CSV::Row) : Transaction
    date_str = row["date"] || raise "Missing date"
    amount_str = row["amount"] || raise "Missing amount"
    description = row["description"]? || ""
    category = row["category"]? || ""
    date = Time.parse(date_str, "%Y-%m-%d", Time::Location.local)
    amount = amount_str.to_f64
    Transaction.new(date, amount, description, category)
  end
end
