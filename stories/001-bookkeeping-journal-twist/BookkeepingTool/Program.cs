using System;
using System.Collections.Generic;
using System.IO;
using System.Text.Json;

namespace BookkeepingTool
{
    public class Ledger
    {
        private readonly List<Transaction> _transactions;
        private static readonly string FilePath = Path.Combine(AppContext.BaseDirectory, "ledger.json");

        public Ledger()
        {
            if (File.Exists(FilePath))
            {
                try
                {
                    var json = File.ReadAllText(FilePath);
                    _transactions = JsonSerializer.Deserialize<List<Transaction>>(json) ?? new List<Transaction>();
                }
                catch
                {
                    _transactions = new List<Transaction>();
                }
            }
            else
            {
                _transactions = new List<Transaction>();
            }
        }

        public void Add(Transaction transaction)
        {
            _transactions.Add(transaction);
            Save();
        }

        public IEnumerable<Transaction> GetAll() => _transactions;

        public decimal GetBalance()
        {
            decimal sum = 0m;
            foreach (var t in _transactions)
                sum += t.Amount;
            return sum;
        }

        private void Save()
        {
            var options = new JsonSerializerOptions { WriteIndented = true };
            var json = JsonSerializer.Serialize(_transactions, options);
            File.WriteAllText(FilePath, json);
        }
    }

    class Program
    {
        static void Main(string[] args)
        {
            var ledger = new Ledger();

            // Add a new transaction; this will be persisted to ledger.json
            ledger.Add(new Transaction(DateTime.Now, "Persisted entry", 150.00m));

            Console.WriteLine("All transactions:");
            foreach (var t in ledger.GetAll())
            {
                Console.WriteLine($"{t.Date:d} | {t.Description} | {t.Amount:C}");
            }

            Console.WriteLine($"Current balance: {ledger.GetBalance():C}");
        }
    }
}
