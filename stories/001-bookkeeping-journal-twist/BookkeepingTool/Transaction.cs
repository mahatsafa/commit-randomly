using System;

namespace BookkeepingTool
{
    public class Transaction
    {
        public DateTime Date { get; }
        public string Description { get; }
        public decimal Amount { get; }

        public Transaction(DateTime date, string description, decimal amount)
        {
            Date = date;
            Description = description;
            Amount = amount;
        }
    }
}
