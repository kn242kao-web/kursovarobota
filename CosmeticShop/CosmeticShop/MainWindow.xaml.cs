using System;
using System.Collections.ObjectModel;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace CosmeticShop
{
    public partial class MainWindow : Window
    {
        private ObservableCollection<CartItem> cart = new ObservableCollection<CartItem>();
        private int currentCategory = 0;

        public MainWindow()
        {
            InitializeComponent();
            this.DataContext = cart;
            LoadProducts();
        }

        private void LoadProducts()
        {
            if (ProductsList == null) return; 

            DatabaseHelper db = new DatabaseHelper();
            using (SqlConnection conn = db.GetConnection())
            {
                try
                {
                    conn.Open();
                    string query = @"SELECT p.Product_id, p.NameProduct, p.PriceProduct, p.ImagePath, 
                             ISNULL(AVG(CAST(r.RatingValue AS DECIMAL(10,1))), 0) as Rating 
                             FROM Products p 
                             LEFT JOIN ProductRatings r ON p.Product_id = r.Product_id 
                             WHERE 1=1";

                    if (currentCategory != 0) query += " AND p.Category_id = @cat";
                    if (!string.IsNullOrWhiteSpace(SearchBox.Text)) query += " AND p.NameProduct LIKE @search";

                    query += " GROUP BY p.Product_id, p.NameProduct, p.PriceProduct, p.ImagePath";

                    if (SortCombo != null && SortCombo.SelectedIndex > 0)
                    {
                        switch (SortCombo.SelectedIndex)
                        {
                            case 1: query += " ORDER BY p.NameProduct ASC"; break;
                            case 2: query += " ORDER BY p.PriceProduct DESC"; break;
                            case 3: query += " ORDER BY p.PriceProduct ASC"; break;
                            case 4: query += " ORDER BY Rating DESC"; break;
                        }
                    }

                    SqlCommand cmd = new SqlCommand(query, conn);
                    if (currentCategory != 0) cmd.Parameters.AddWithValue("@cat", currentCategory);
                    if (!string.IsNullOrWhiteSpace(SearchBox.Text)) cmd.Parameters.AddWithValue("@search", "%" + SearchBox.Text + "%");

                    SqlDataAdapter adapter = new SqlDataAdapter(cmd);
                    DataTable table = new DataTable();
                    adapter.Fill(table);
                    ProductsList.ItemsSource = table.DefaultView;
                }
                catch (Exception ex) { MessageBox.Show("Помилка: " + ex.Message); }
            }
        }

        private void OpenCart_Click(object sender, RoutedEventArgs e)
        {
            CartWindow win = new CartWindow(cart);
            win.ShowDialog();
        }

        private void Buy_Click(object sender, RoutedEventArgs e)
        {
            var button = sender as Button;
            var product = button.DataContext as DataRowView;
            if (product == null) return;

            int id = (int)product["Product_id"];
            var existing = cart.FirstOrDefault(x => x.Product_id == id);

            if (existing != null)
            {
                existing.Quantity++;
            }
            else
            {
                cart.Add(new CartItem
                {
                    Product_id = id,
                    NameProduct = product["NameProduct"].ToString(),
                    PriceProduct = Convert.ToDecimal(product["PriceProduct"]),
                    ImagePath = product["ImagePath"].ToString(),
                    Quantity = 1
                });
            }
            CommandManager.InvalidateRequerySuggested();
        }

        
        private void OpenProfile_Click(object sender, RoutedEventArgs e)
        {
            ProfileWindow win = new ProfileWindow();
            win.ShowDialog();
        }

        private void SearchBox_TextChanged(object sender, TextChangedEventArgs e) => LoadProducts();
        private void SortCombo_SelectionChanged(object sender, SelectionChangedEventArgs e) => LoadProducts();
        private void All_Click(object sender, RoutedEventArgs e) { currentCategory = 0; LoadProducts(); }
        private void Skin_Click(object sender, RoutedEventArgs e) { currentCategory = 1; LoadProducts(); }
        private void Decor_Click(object sender, RoutedEventArgs e) { currentCategory = 2; LoadProducts(); }
        private void Hair_Click(object sender, RoutedEventArgs e) { currentCategory = 3; LoadProducts(); }
    }
}