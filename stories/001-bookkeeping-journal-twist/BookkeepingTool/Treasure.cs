namespace BookkeepingTool
{
    public class Treasure
    {
        public string Name { get; }
        public decimal Value { get; set; }
        public int Quantity { get; set; } // How many of this item

        public Treasure(string name, decimal value, int quantity)
        {
            Name = name;
            Value = value;
            Quantity = quantity;
        }
    }
}
