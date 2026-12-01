using System;
using System.Collections.Generic;
using System.IO;
using System.Text.Json;

namespace BookkeepingTool
{
    public class Ledger
    {
        private readonly List<Transaction> _transactions;
        private readonly List<Treasure> _treasures;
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

            _treasures = new List<Treasure>();
            UpdateTreasureInventory();
        }

        public void Add(Transaction transaction)
        {
            _transactions.Add(transaction);
            Save();
            if (IsTreasureTransaction(transaction))
            {
                UpdateTreasureInventory();
            }
        }

        public IEnumerable<Transaction> GetAll() => _transactions;

        public decimal GetBalance()
        {
            decimal sum = 0m;
            foreach (var t in _transactions)
                sum += t.Amount;
            return sum;
        }

        public IEnumerable<Treasure> GetTreasures() => _treasures;

        private void Save()
        {
            var options = new JsonSerializerOptions { WriteIndented = true };
            var json = JsonSerializer.Serialize(_transactions, options);
            File.WriteAllText(FilePath, json);
        }

        private static bool IsTreasureTransaction(Transaction t)
            => t.Description.StartsWith("Treasure:", StringComparison.InvariantCultureIgnoreCase);

        private void UpdateTreasureInventory()
        {
            _treasures.Clear();
            var dict = new Dictionary<string, Treasure>(StringComparer.InvariantCultureIgnoreCase);
            foreach (var t in _transactions)
            {
                if (IsTreasureTransaction(t))
                {
                    // Format: "Treasure:Gold Nugget" or "Treasure:Diamond"
                    var name = t.Description.Substring("Treasure:".Length).Trim();
                    if (string.IsNullOrEmpty(name))
                        continue;

                    if (!dict.TryGetValue(name, out var treasure))
                    {
                        treasure = new Treasure(name, 0, 0);
                        dict[name] = treasure;
                    }
                    // Each transaction = 1 unit
                    treasure.Quantity += 1;
                    treasure.Value += t.Amount;
                }
            }
            _treasures.AddRange(dict.Values);
        }
    }

    class Program
    {
        static void Main(string[] args)
        {
            var ledger = new Ledger();

            // Add a normal transaction
            ledger.Add(new Transaction(DateTime.Now, "Consulting fee", 300.00m));

            // Add a treasure transaction
            ledger.Add(new Transaction(DateTime.Now, "Treasure:Gold Nugget", 1200.00m));
            ledger.Add(new Transaction(DateTime.Now, "Treasure:Diamond", 2500.00m));
            ledger.Add(new Transaction(DateTime.Now, "Treasure:Gold Nugget", 995.00m));

            Console.WriteLine("All transactions:");
            foreach (var t in ledger.GetAll())
            {
                Console.WriteLine($"{t.Date:d} | {t.Description} | {t.Amount:C}");
            }

            Console.WriteLine($"Current balance: {ledger.GetBalance():C}");
            Console.WriteLine();

            Console.WriteLine("Secret treasure inventory (raw):");
            foreach (var treasure in ledger.GetTreasures())
            {
                Console.WriteLine($"- {treasure.Name}: {treasure.Quantity} pcs, total value {treasure.Value:C}");
            }

            Console.WriteLine();
            Console.WriteLine("Treasure Report:");
            Report.PrintTreasureReport(ledger.GetTreasures());
        }
    }
}
