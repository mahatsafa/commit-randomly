using System;
using System.Collections.Generic;
using System.Linq;

namespace BookkeepingTool
{
    public static class Report
    {
        public static void PrintTreasureReport(IEnumerable<Treasure> treasures)
        {
            var grouped = treasures
                .GroupBy(t => t.Name)
                .Select(g => new
                {
                    Name = g.Key,
                    Quantity = g.Sum(t => t.Quantity),
                    TotalValue = g.Sum(t => t.Value)
                })
                .OrderBy(x => x.Name)
                .ToList();

            if (!grouped.Any())
            {
                Console.WriteLine("(No treasure found)");
                return;
            }

            // Format: left-justified name, right-justified quantity and value
            const int nameWidth = 20;
            const int qtyWidth = 8;
            const int valWidth = 15;

            string header = $"{PadRight("Name", nameWidth)}{PadLeft("Qty", qtyWidth)}{PadLeft("Total Value", valWidth)}";
            Console.WriteLine(header);
            Console.WriteLine(new string('-', nameWidth + qtyWidth + valWidth));

            foreach (var item in grouped)
            {
                Console.WriteLine($"{PadRight(item.Name, nameWidth)}{PadLeft(item.Quantity.ToString(), qtyWidth)}{PadLeft(item.TotalValue.ToString("C"), valWidth)}");
            }
        }

        private static string PadRight(string s, int w)
        {
            if (s.Length >= w) return s.Substring(0, w);
            return s.PadRight(w);
        }

        private static string PadLeft(string s, int w)
        {
            if (s.Length >= w) return s.Substring(0, w);
            return s.PadLeft(w);
        }
    }
}
