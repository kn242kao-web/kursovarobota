using System.Data.SqlClient;

namespace CosmeticShop
{
    public class DatabaseHelper
    {
        private string connectionString = @"Server=.;Database=cosmetics_store;Trusted_Connection=True;";

        public SqlConnection GetConnection()
        {
            return new SqlConnection(connectionString);
        }
    }
}