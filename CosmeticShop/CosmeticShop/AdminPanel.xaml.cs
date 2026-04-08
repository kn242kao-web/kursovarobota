using System;
using System.Data;
using System.Data.SqlClient;
using System.Windows;
using System.Windows.Controls;

namespace CosmeticShop
{
    public partial class AdminPanel : Window
    {
        public AdminPanel()
        {
            InitializeComponent();
            LoadAdminData();
            LoadExtraData();
        }

        private void LoadAdminData()
        {
            DatabaseHelper db = new DatabaseHelper();
            using (SqlConnection conn = db.GetConnection())
            {
                try
                {
                    conn.Open();
                    string query = @"SELECT p.*, c.NameCategory 
                                   FROM Products p 
                                   JOIN Categories c ON p.Category_id = c.Category_id";
                    SqlDataAdapter da = new SqlDataAdapter(query, conn);
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    AdminProductsGrid.ItemsSource = dt.DefaultView;

                    SqlDataAdapter daPost = new SqlDataAdapter("SELECT NamePostach FROM Postachalnik", conn);
                    DataTable dtPost = new DataTable();
                    daPost.Fill(dtPost);
                    PostachCombo.ItemsSource = dtPost.DefaultView;
                    PostachCombo.DisplayMemberPath = "NamePostach";
                }
                catch (Exception ex) { MessageBox.Show("Помилка завантаження товарів: " + ex.Message); }
            }
        }

        private void LoadExtraData()
        {
            DatabaseHelper db = new DatabaseHelper();
            using (SqlConnection conn = db.GetConnection())
            {
                try
                {
                    conn.Open();
                    SqlDataAdapter daCust = new SqlDataAdapter("SELECT * FROM Customers", conn);
                    DataTable dtCust = new DataTable();
                    daCust.Fill(dtCust);
                    CustomersGrid.ItemsSource = dtCust.DefaultView;

                    string ordQuery = @"SELECT o.Order_id, c.FNameCustomer, p.NameProduct, o.QuantityOrder, o.DateOfReceiptOrder 
                                      FROM Orders o 
                                      JOIN Customers c ON o.Customer_id = c.Customer_id
                                      JOIN Products p ON o.Product_id = p.Product_id";
                    SqlDataAdapter daOrd = new SqlDataAdapter(ordQuery, conn);
                    DataTable dtOrd = new DataTable();
                    daOrd.Fill(dtOrd);
                    OrdersGrid.ItemsSource = dtOrd.DefaultView;

                    SqlDataAdapter daCat = new SqlDataAdapter("SELECT * FROM Categories", conn);
                    DataTable dtCat = new DataTable();
                    daCat.Fill(dtCat);
                    CategoriesGrid.ItemsSource = dtCat.DefaultView;

                    SqlDataAdapter daSupp = new SqlDataAdapter("SELECT * FROM Postachalnik", conn);
                    DataTable dtSupp = new DataTable();
                    daSupp.Fill(dtSupp);
                    SuppliersGrid.ItemsSource = dtSupp.DefaultView;
                }
                catch (Exception ex) { Console.WriteLine(ex.Message); }
            }
        }

        private void PeriodReport_Click(object sender, RoutedEventArgs e)
        {
            if (DateFrom.SelectedDate == null || DateTo.SelectedDate == null)
            {
                MessageBox.Show("Оберіть період!");
                return;
            }
            string query = @"SELECT o.DateOrder, p.NameProduct, o.QuantityOrder, 
                             (o.QuantityOrder * p.PriceProduct) as 'Загальна вартість'
                             FROM Orders o JOIN Products p ON o.Product_id = p.Product_id
                             WHERE o.DateOrder BETWEEN @d1 AND @d2";
            ExecuteQuery(query, new SqlParameter("@d1", DateFrom.SelectedDate), new SqlParameter("@d2", DateTo.SelectedDate));
        }

        private void ProductStats_Click(object sender, RoutedEventArgs e)
        {
            string query = @"SELECT p.NameProduct as 'Назва товару', 
                             SUM(o.QuantityOrder) as 'Продано одиниць', 
                             SUM(o.QuantityOrder * p.PriceProduct) as 'Загальний прибуток (грн)'
                             FROM Products p 
                             LEFT JOIN Orders o ON p.Product_id = o.Product_id 
                             GROUP BY p.NameProduct";
            ExecuteQuery(query);
        }

        private void TopCustomers_Click(object sender, RoutedEventArgs e)
        {
            string query = @"SELECT TOP 10 c.FNameCustomer as 'Клієнт', 
                             SUM(o.QuantityOrder * p.PriceProduct) as 'Сума покупок'
                             FROM Customers c 
                             JOIN Orders o ON c.Customer_id = o.Customer_id
                             JOIN Products p ON o.Product_id = p.Product_id
                             GROUP BY c.FNameCustomer ORDER BY [Сума покупок] DESC";
            ExecuteQuery(query);
        }

        

        private void ExecuteQuery(string query, params SqlParameter[] p)
        {
            DatabaseHelper db = new DatabaseHelper();
            using (SqlConnection conn = db.GetConnection())
            {
                try
                {
                    SqlCommand cmd = new SqlCommand(query, conn);
                    if (p != null) cmd.Parameters.AddRange(p);
                    SqlDataAdapter da = new SqlDataAdapter(cmd);
                    DataTable dt = new DataTable();
                    da.Fill(dt);
                    ReportsGrid.ItemsSource = dt.DefaultView;
                }
                catch (Exception ex) { MessageBox.Show("Помилка звіту: " + ex.Message); }
            }
        }

        private void AddProduct_Click(object sender, RoutedEventArgs e)
        {
            AddProductWindow addWin = new AddProductWindow();
            if (addWin.ShowDialog() == true) LoadAdminData();
        }

        private void DeleteProduct_Click(object sender, RoutedEventArgs e)
        {
            if (AdminProductsGrid.SelectedItem is DataRowView row)
            {
                if (MessageBox.Show("Видалити цей товар?", "Видалення", MessageBoxButton.YesNo) == MessageBoxResult.Yes)
                {
                    DatabaseHelper db = new DatabaseHelper();
                    using (SqlConnection conn = db.GetConnection())
                    {
                        conn.Open();
                        SqlCommand cmd = new SqlCommand("DELETE FROM Products WHERE Product_id = @id", conn);
                        cmd.Parameters.AddWithValue("@id", row["Product_id"]);
                        cmd.ExecuteNonQuery();
                    }
                    LoadAdminData();
                }
            }
        }

        private void Exit_Click(object sender, RoutedEventArgs e) => this.Close();
        private void Reset_Click(object sender, RoutedEventArgs e) => LoadAdminData();
        private void Filter_Changed(object sender, SelectionChangedEventArgs e) {  }
    }
}