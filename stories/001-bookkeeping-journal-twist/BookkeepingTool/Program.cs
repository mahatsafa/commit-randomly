using System;
using System.Collections.Generic;

namespace BookkeepingTool
{
    public class Ledger
    {
        private readonly List<Transaction> _transactions = new();

        public void Add(Transaction transaction)
        {
            _transactions.Add(transaction);
        }

        public IEnumerable<Transaction> GetAll()
        {
            return _transactions;
        }

        public decimal GetBalance()
        {
            decimal sum = 0m;
            foreach (var t in _transactions)
                sum += t.Amount;
            return sum;
        }
    }

    class Program
    {
        static void Main(string[] args)
        {
            var ledger = new Ledger();

            ledger.Add(new Transaction(DateTime.Now, "Initial entry", 100.00m));
            ledger.Add(new Transaction(DateTime.Now.AddDays(1), "Office supplies", -25.50m));
            ledger.Add(new Transaction(DateTime.Now.AddDays(2), "Client payment", 200.00m));

            Console.WriteLine("All transactions:");
            foreach (var t in ledger.GetAll())
            {
                Console.WriteLine($"{t.Date:d} | {t.Description} | {t.Amount:C}");
            }

            Console.WriteLine($"Current balance: {ledger.GetBalance():C}");
        }
    }
}
