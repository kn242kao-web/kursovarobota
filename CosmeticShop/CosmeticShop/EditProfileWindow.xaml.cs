using System.Data.SqlClient;
using System.Windows;

namespace CosmeticShop
{
    public partial class EditProfileWindow : Window
    {
        public EditProfileWindow(string name, string email)
        {
            InitializeComponent();
            NameInput.Text = name;
            EmailInput.Text = email;
        }

        private void Save_Click(object sender, RoutedEventArgs e)
        {
            DatabaseHelper db = new DatabaseHelper();
            using (SqlConnection conn = db.GetConnection())
            {
                try
                {
                    conn.Open();
                    string query = @"UPDATE Customers 
                            SET FNameCustomer = @name, 
                                EmailCustomer = @email 
                            WHERE Customer_id = 1"; 

                    SqlCommand cmd = new SqlCommand(query, conn);
                    cmd.Parameters.AddWithValue("@name", NameInput.Text);
                    cmd.Parameters.AddWithValue("@email", EmailInput.Text);

                    cmd.ExecuteNonQuery();

                    MessageBox.Show("Дані успішно збережено! ✅");
                    this.DialogResult = true;
                    this.Close();
                }
                catch (Exception ex) { MessageBox.Show("Помилка БД: " + ex.Message); }
            }
        }
    }
}