using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Data.SqlClient;
using System.Linq;
using System.Windows;
using System.Windows.Controls;

namespace CosmeticShop
{
    public partial class CartWindow : Window
    {
        private ObservableCollection<CartItem> cart;

        public CartWindow(ObservableCollection<CartItem> cartItems)
        {
            InitializeComponent();
            this.cart = cartItems;
            CartListBox.ItemsSource = cart;
            RefreshUI();
        }

        // Оновлення текстових полів з підрахунками
        private void RefreshUI()
        {
            if (cart == null) return;
            CountText.Text = $"Товарів у кошику: {cart.Count}";
            decimal total = cart.Sum(x => x.PriceProduct * x.Quantity);
            TotalText.Text = total.ToString("N2") + " грн";
        }

        // Кнопка "+"
        private void Increase_Click(object sender, RoutedEventArgs e)
        {
            if (((Button)sender).DataContext is CartItem item)
            {
                item.Quantity++;
                RefreshUI();
                CartListBox.Items.Refresh(); // Оновлюємо відображення у списку
            }
        }

        // Кнопка "-"
        private void Decrease_Click(object sender, RoutedEventArgs e)
        {
            if (((Button)sender).DataContext is CartItem item)
            {
                if (item.Quantity > 1)
                {
                    item.Quantity--;
                    RefreshUI();
                    CartListBox.Items.Refresh();
                }
            }
        }

        // Видалення одного товару
        private void Delete_Click(object sender, RoutedEventArgs e)
        {
            if (((Button)sender).DataContext is CartItem item)
            {
                cart.Remove(item);
                RefreshUI();
            }
        }

        // Очищення всього кошика
        private void Clear_Click(object sender, RoutedEventArgs e)
        {
            if (cart.Count > 0)
            {
                var result = MessageBox.Show("Ви впевнені, що хочете очистити кошик?", "Підтвердження", MessageBoxButton.YesNo, MessageBoxImage.Question);
                if (result == MessageBoxResult.Yes)
                {
                    cart.Clear();
                    RefreshUI();
                }
            }
        }

        // Оформлення замовлення (Робота з БД)
        private void Order_Click(object sender, RoutedEventArgs e)
        {
            if (cart.Count == 0)
            {
                MessageBox.Show("Кошик порожній! Додайте товари перед замовленням.");
                return;
            }

            DatabaseHelper db = new DatabaseHelper();

            try
            {
                using (SqlConnection conn = db.GetConnection())
                {
                    conn.Open();

                    foreach (var item in cart)
                    {
                        string insertOrderQuery = @"INSERT INTO Orders 
                                       (Customer_id, QuantityOrder, Product_id, DateOfReceiptOrder, AdressOrder, DateOrder)
                                       VALUES (@cust, @qty, @prod, @dateReceipt, @addr, @dateOrder)";

                        using (SqlCommand cmd = new SqlCommand(insertOrderQuery, conn))
                        {
                            cmd.Parameters.AddWithValue("@cust", 1); 
                            cmd.Parameters.AddWithValue("@qty", item.Quantity);
                            cmd.Parameters.AddWithValue("@prod", item.Product_id);
                            cmd.Parameters.AddWithValue("@dateReceipt", DateTime.Now.AddDays(3)); 
                            cmd.Parameters.AddWithValue("@addr", "м. Житомир, відділення №1");
                            cmd.Parameters.AddWithValue("@dateOrder", DateTime.Now); 

                            cmd.ExecuteNonQuery();
                        }

                        string updateStockQuery = @"UPDATE Products 
                                                    SET StockQuantityProduct = StockQuantityProduct - @qty 
                                                    WHERE Product_id = @prod";

                        using (SqlCommand updateCmd = new SqlCommand(updateStockQuery, conn))
                        {
                            updateCmd.Parameters.AddWithValue("@qty", item.Quantity);
                            updateCmd.Parameters.AddWithValue("@prod", item.Product_id);
                            updateCmd.ExecuteNonQuery();
                        }
                    }
                }

                MessageBox.Show("Замовлення успішно оформлено! Залишки на складі оновлено. ✅", "Успіх");
                cart.Clear();
                this.Close();
            }
            catch (Exception ex)
            {
                MessageBox.Show("Помилка при оформленні замовлення: " + ex.Message);
            }
        }
    }
}