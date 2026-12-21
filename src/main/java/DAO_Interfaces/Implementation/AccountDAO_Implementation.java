
package DAO_Interfaces.Implementation;

import DAO_Interfaces.AccountDAOInterface;
import JDBC.JdbcConnection;
import Model.Account;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AccountDAO_Implementation implements AccountDAOInterface {

    // MAP RESULTSET TO ACCOUNT OBJECT

    private Account map(ResultSet r) throws SQLException {

        Account a = new Account();

        a.setAccountId(r.getInt("account_id"));
        a.setCustomerId(r.getInt("customer_id"));
        a.setAccountNumber(r.getString("account_number"));
        a.setAccountType(r.getString("account_type"));
        a.setBalance(r.getBigDecimal("balance"));

        a.setTransactionPin(
                r.getString("transaction_pin_hash")
        );

        Timestamp ts = r.getTimestamp("created_at");

        if (ts != null) {
            a.setCreatedAt(ts.toLocalDateTime());
        }

        return a;
    }

    // CREATE ACCOUNT

    @Override
    public int createAccount(Account a) {

        String query = """
            INSERT INTO accounts
            (customer_id, account_number, account_type,
             balance, transaction_pin_hash)
            VALUES (?, ?, ?, ?, ?)
            """;

        try (Connection con = JdbcConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(
                     query, Statement.RETURN_GENERATED_KEYS)) {

            ps.setInt(1, a.getCustomerId());
            ps.setString(2, a.getAccountNumber());
            ps.setString(3, a.getAccountType());
            ps.setBigDecimal(4, a.getBalance());
            ps.setString(5, a.getTransactionPin());

            if (ps.executeUpdate() == 1) {

                try (ResultSet rs = ps.getGeneratedKeys()) {

                    if (rs.next()) {
                        return rs.getInt(1);
                    }
                }
            }

        } catch (SQLException e) {

            System.out.println(
                    "Create account: " + e.getMessage());
        }

        return 0;
    }

    // GET PLAIN-TEXT TRANSACTION PIN BY ACCOUNT ID

    @Override
    public String getTransactionPin(int accountId) {

        String sql = """
            SELECT transaction_pin_hash
            FROM accounts
            WHERE account_id = ?
            """;

        try (Connection con = JdbcConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, accountId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    return rs.getString("transaction_pin_hash");
                }
            }

        } catch (SQLException e) {

            System.out.println(
                    "Get transaction PIN: " + e.getMessage());
        }

        return null;
    }

    // CHECK CUSTOMER EXISTENCE

    @Override
    public boolean customerIsExist(int customerId) {

        String query = """
            SELECT 1 FROM customers
            WHERE customer_id = ?
            """;

        try (Connection con = JdbcConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {

            ps.setInt(1, customerId);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }

        } catch (SQLException e) {

            System.out.println(
                    "Customer check: " + e.getMessage());
        }

        return false;
    }

    // FIND ACCOUNT BY ID

    @Override
    public Account findById(int accountId) {

        String query = """
            SELECT * FROM accounts
            WHERE account_id = ?
            """;

        return one(query, accountId);
    }

    // FIND ACCOUNT BY ACCOUNT NUMBER

    @Override
    public Account findAccountByNumber(String accountNumber) {

        String query = """
            SELECT * FROM accounts
            WHERE account_number = ?
            """;

        try (Connection con = JdbcConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {

            ps.setString(1, accountNumber.trim());

            try (ResultSet rs = ps.executeQuery()) {

                return rs.next() ? map(rs) : null;
            }

        } catch (SQLException e) {

            System.out.println(
                    "Find account by number: " + e.getMessage());
        }

        return null;
    }

    // CHECK ACCOUNT NUMBER EXISTENCE

    @Override
    public boolean findByAccountNumber(String accountNumber) {

        String query = """
            SELECT 1 FROM accounts
            WHERE account_number = ?
            """;

        try (Connection con = JdbcConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {

            ps.setString(1, accountNumber);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }

        } catch (SQLException e) {

            System.out.println(
                    "Account number check: " + e.getMessage());
        }

        return false;
    }

    // COMMON SINGLE ACCOUNT METHOD

    private Account one(String query, int accountId) {

        try (Connection con = JdbcConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {

            ps.setInt(1, accountId);

            try (ResultSet rs = ps.executeQuery()) {

                return rs.next() ? map(rs) : null;
            }

        } catch (SQLException e) {

            System.out.println(
                    "Find account: " + e.getMessage());
        }

        return null;
    }

    // FIND ACCOUNTS BY CUSTOMER ID

    @Override
    public List<Account> findByCustomerId(int customerId) {

        List<Account> accounts = new ArrayList<>();

        String query = """
            SELECT * FROM accounts
            WHERE customer_id = ?
            ORDER BY account_id
            """;

        try (Connection con = JdbcConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {

            ps.setInt(1, customerId);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    accounts.add(map(rs));
                }
            }

        } catch (SQLException e) {

            System.out.println(
                    "Find customer accounts: " + e.getMessage());
        }

        return accounts;
    }

    // GET ACCOUNT BALANCE

    @Override
    public BigDecimal getBalance(int accountId) {

        String query = """
            SELECT balance FROM accounts
            WHERE account_id = ?
            """;

        try (Connection con = JdbcConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {

            ps.setInt(1, accountId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    return rs.getBigDecimal("balance");
                }
            }

        } catch (SQLException e) {

            System.out.println(
                    "Error retrieving balance: " + e.getMessage());
        }

        return null;
    }
}
