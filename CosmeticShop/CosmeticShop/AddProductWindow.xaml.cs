using System;
using System.Data;
using System.Data.SqlClient;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;

namespace CosmeticShop
{
    public partial class AddProductWindow : Window
    {
        public AddProductWindow()
        {
            InitializeComponent();
            LoadLists();
        }

        private void LoadLists()
        {
            DatabaseHelper db = new DatabaseHelper();
            using (SqlConnection conn = db.GetConnection())
            {
                conn.Open();
                SqlDataAdapter daCat = new SqlDataAdapter("SELECT Category_id, NameCategory FROM Categories", conn);
                DataTable dtCat = new DataTable();
                daCat.Fill(dtCat);
                CategoryCombo.ItemsSource = dtCat.DefaultView;

                SqlDataAdapter daPost = new SqlDataAdapter("SELECT NamePostach FROM Postachalnik", conn);
                DataTable dtPost = new DataTable();
                daPost.Fill(dtPost);
                PostachCombo.ItemsSource = dtPost.DefaultView;
                PostachCombo.DisplayMemberPath = "NamePostach";
                PostachCombo.SelectedValuePath = "NamePostach";
            }
        }
        private void Input_GotFocus(object sender, RoutedEventArgs e)
        {
            TextBox tb = sender as TextBox;
            if (tb.Text.Contains("Введіть") || tb.Text == "0")
            {
                tb.Text = "";
                tb.Foreground = Brushes.Black;
            }
        }

        private void Input_LostFocus(object sender, RoutedEventArgs e)
        {
            TextBox tb = sender as TextBox;
            if (string.IsNullOrWhiteSpace(tb.Text))
            {
                tb.Foreground = Brushes.Gray;
                if (tb.Name == "NameInput") tb.Text = "Введіть назву товару";
            }
        }

        private void SaveBtn_Click(object sender, RoutedEventArgs e)
        {
            try
            {
                DatabaseHelper db = new DatabaseHelper();
                using (SqlConnection conn = db.GetConnection())
                {
                    conn.Open();
                    string q = @"INSERT INTO Products 
                        (NameProduct, DescriptionProduct, PriceProduct, StockQuantityProduct,
                         ImagePath, Rating, Category_id, NamePostProduct, Brand_id)
                        VALUES (@name, @desc, @price, @stock, @img, @rating, @cat, @post, 1)";

                    SqlCommand cmd = new SqlCommand(q, conn);
                    cmd.Parameters.AddWithValue("@name", NameInput.Text);
                    cmd.Parameters.AddWithValue("@desc", DescInput.Text);
                    cmd.Parameters.AddWithValue("@price", decimal.Parse(PriceInput.Text));
                    cmd.Parameters.AddWithValue("@stock", int.Parse(StockInput.Text));
                    cmd.Parameters.AddWithValue("@img", UrlInput.Text);
                    cmd.Parameters.AddWithValue("@rating", int.Parse(RatingInput.Text));
                    cmd.Parameters.AddWithValue("@cat", CategoryCombo.SelectedValue);
                    cmd.Parameters.AddWithValue("@post", PostachCombo.SelectedValue);

                    cmd.ExecuteNonQuery();
                }
                MessageBox.Show("Збережено успішно!");
                this.DialogResult = true;
            }
            catch (Exception ex) { MessageBox.Show("Помилка: " + ex.Message); }
        }

        private void CancelBtn_Click(object sender, RoutedEventArgs e) => this.Close();
    }
}



