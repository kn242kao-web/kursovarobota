using System;
using System.Data.SqlClient;
using System.Windows;
using Microsoft.VisualBasic; 

namespace CosmeticShop
{
    public partial class ProfileWindow : Window
    {
        public ProfileWindow()
        {
            InitializeComponent();
            LoadUserData();
        }
        private void LoadUserData()
        {
            DatabaseHelper db = new DatabaseHelper();
            using (SqlConnection conn = db.GetConnection())
            {
                try
                {
                    conn.Open();
                    string query = "SELECT FNameCustomer, EmailCustomer FROM Customers WHERE Customer_id = 1";
                    SqlCommand cmd = new SqlCommand(query, conn);
                    SqlDataReader reader = cmd.ExecuteReader();

                    if (reader.Read())
                    {
                        UserName.Text = reader["FNameCustomer"].ToString();
                        UserEmail.Text = reader["EmailCustomer"].ToString();

                        AdminBtn.Visibility = Visibility.Visible;
                    }
                }
                catch (Exception ex) { MessageBox.Show("Помилка завантаження: " + ex.Message); }
            }
        }

        private void AdminBtn_Click(object sender, RoutedEventArgs e)
        {
            string secretPassword = "1234";

            string input = Interaction.InputBox("Введіть пароль для доступу до панелі персоналу:", "Перевірка доступу", "");

            if (input == secretPassword)
            {
                MessageBox.Show("Доступ дозволено! ✅");
                AdminPanel adminWin = new AdminPanel(); 
                adminWin.Show();
                this.Close();
            }
            else if (input != "") 
            {
                MessageBox.Show("Невірний пароль! ❌");
            }
        }

        private void Edit_Click(object sender, RoutedEventArgs e)
        {
            EditProfileWindow editWin = new EditProfileWindow(UserName.Text, UserEmail.Text);
            editWin.Owner = this;
            if (editWin.ShowDialog() == true)
            {
                LoadUserData(); 
            }
        }

        private void Logout_Click(object sender, RoutedEventArgs e)
        {
            this.Close();
        }
    }
}