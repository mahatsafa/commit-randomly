using System;

namespace BookkeepingTool
{
    class Program
    {
        static void Main(string[] args)
        {
            // Create a single sample transaction
            var transaction = new Transaction(
                DateTime.Now,
                "Initial entry",
                100.00m
            );

            // Print transaction details
            Console.WriteLine($"Date: {transaction.Date}");
            Console.WriteLine($"Description: {transaction.Description}");
            Console.WriteLine($"Amount: {transaction.Amount}");
        }
    }
}
