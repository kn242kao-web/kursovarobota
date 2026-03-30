public class CartItem
{
    public int Product_id { get; set; }
    public string NameProduct { get; set; }
    public decimal PriceProduct { get; set; }
    public int Quantity { get; set; }
    public string ImagePath { get; set; } 
    public decimal TotalLine => PriceProduct * Quantity; 
}