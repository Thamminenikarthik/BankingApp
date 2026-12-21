
package DAO_Interfaces.Implementation;

import DAO_Interfaces.TransactionDAOInterface;
import JDBC.JdbcConnection;
import Model.Transaction;

import java.math.BigDecimal;
import java.security.SecureRandom;
import java.sql.*;
import java.util.*;

public class TransactionDAO_Implementation implements TransactionDAOInterface {

    private static final SecureRandom random = new SecureRandom();

    // --------------------------------------------------
    // MAP RESULTSET TO TRANSACTION OBJECT
    // --------------------------------------------------

    private Transaction map(ResultSet r) throws SQLException {

        Transaction t = new Transaction();

        t.setTransactionId(r.getLong("transaction_id"));
        t.setAccountId(r.getInt("account_id"));

        long transferId = r.getLong("transfer_id");
        t.setTransferId(r.wasNull() ? null : transferId);

        t.setType(r.getString("transaction_type"));
        t.setDirection(r.getString("transaction_direction"));

        t.setAmount(r.getBigDecimal("amount"));
        t.setBalanceBefore(r.getBigDecimal("balance_before"));
        t.setBalanceAfter(r.getBigDecimal("balance_after"));

        t.setReferenceId(r.getString("reference_id"));
        t.setDescription(r.getString("description"));

        Timestamp ts = r.getTimestamp("created_at");

        if (ts != null) {
            t.setCreatedAt(ts.toLocalDateTime());
        }

        return t;
    }


    // --------------------------------------------------
    // CREATE TRANSACTION
    // --------------------------------------------------

    @Override
    public long createTransaction(Transaction t) {

        String query = """
            INSERT INTO transactions
            (account_id, transfer_id, transaction_type,
             transaction_direction, amount, balance_before,
             balance_after, reference_id, description)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            """;

        try (Connection con = JdbcConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(
                     query, Statement.RETURN_GENERATED_KEYS)) {

            ps.setInt(1, t.getAccountId());

            if (t.getTransferId() == null) {
                ps.setNull(2, Types.BIGINT);
            } else {
                ps.setLong(2, t.getTransferId());
            }

            ps.setString(3, t.getType());
            ps.setString(4, t.getDirection());
            ps.setBigDecimal(5, t.getAmount());
            ps.setBigDecimal(6, t.getBalanceBefore());
            ps.setBigDecimal(7, t.getBalanceAfter());
            ps.setString(8, t.getReferenceId());
            ps.setString(9, t.getDescription());

            if (ps.executeUpdate() == 1) {

                try (ResultSet rs = ps.getGeneratedKeys()) {

                    if (rs.next()) {
                        return rs.getLong(1);
                    }
                }
            }

        } catch (SQLException e) {
            System.out.println("Create transaction: " + e.getMessage());
        }

        return 0;
    }


    // --------------------------------------------------
    // FIND TRANSACTION BY ID
    // --------------------------------------------------

    @Override
    public Transaction findById(long transactionId) {

        String query =
                "SELECT * FROM transactions WHERE transaction_id = ?";

        try (Connection con = JdbcConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {

            ps.setLong(1, transactionId);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {
                    return map(rs);
                }
            }

        } catch (SQLException e) {
            System.out.println("Find transaction: " + e.getMessage());
        }

        return null;
    }


    // --------------------------------------------------
    // FIND TRANSACTIONS BY ACCOUNT ID
    // --------------------------------------------------

    @Override
    public List<Transaction> findByAccountId(int accountId) {

        String query = """
            SELECT * FROM transactions
            WHERE account_id = ?
            ORDER BY created_at DESC, transaction_id DESC
            """;

        return list(query, accountId, null);
    }


    // --------------------------------------------------
    // FIND TRANSACTIONS BY REFERENCE ID
    // --------------------------------------------------

    @Override
    public List<Transaction> findByReferenceId(String referenceId) {

        String query = """
            SELECT * FROM transactions
            WHERE reference_id = ?
            ORDER BY created_at DESC, transaction_id DESC
            """;

        return list(query, 0, referenceId);
    }


    // --------------------------------------------------
    // FIND RECENT TRANSACTIONS
    // --------------------------------------------------

    @Override
    public List<Transaction> findRecentByAccountId(int accountId, int limit) {

        List<Transaction> result = new ArrayList<>();

        if (limit <= 0) {
            return result;
        }

        String query = """
            SELECT * FROM transactions
            WHERE account_id = ?
            ORDER BY created_at DESC, transaction_id DESC
            LIMIT ?
            """;

        try (Connection con = JdbcConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {

            ps.setInt(1, accountId);
            ps.setInt(2, limit);

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    result.add(map(rs));
                }
            }

        } catch (SQLException e) {
            System.out.println("Recent transactions: " + e.getMessage());
        }

        return result;
    }


    // --------------------------------------------------
    // COMMON LIST METHOD
    // --------------------------------------------------

    private List<Transaction> list(String query, int accountId, String referenceId) {

        List<Transaction> result = new ArrayList<>();

        try (Connection con = JdbcConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {

            if (referenceId == null) {
                ps.setInt(1, accountId);
            } else {
                ps.setString(1, referenceId);
            }

            try (ResultSet rs = ps.executeQuery()) {

                while (rs.next()) {
                    result.add(map(rs));
                }
            }

        } catch (SQLException e) {
            System.out.println("Transaction list: " + e.getMessage());
        }

        return result;
    }


    // --------------------------------------------------
    // DEPOSIT
    // --------------------------------------------------

    @Override
    public boolean deposit(Transaction transact) throws SQLException {

        if (transact == null ||
            transact.getAmount() == null ||
            transact.getAmount().signum() <= 0) {

            return false;
        }

        String referenceId = generateReferenceId();

        transact.setType("DEPOSIT");
        transact.setDirection("CREDIT");
        transact.setTransferId(null);
        transact.setReferenceId(referenceId);

        return singleMovement(
                transact.getAccountId(),
                transact.getAmount(),
                referenceId,
                transact.getDescription(),
                true
        );
    }


    // --------------------------------------------------
    // WITHDRAWAL
    // --------------------------------------------------

    @Override
    public boolean withdraw(int accountId, BigDecimal amount,
                            String referenceId, String description) {

        if (amount == null || amount.signum() <= 0) {
            return false;
        }

        try {

            if (referenceId == null || referenceId.isBlank()) {
                referenceId = generateReferenceId();
            }

            return singleMovement(
                    accountId,
                    amount,
                    referenceId,
                    description,
                    false
            );

        } catch (SQLException e) {
            System.out.println("Withdrawal failed: " + e.getMessage());
            return false;
        }
    }


    // --------------------------------------------------
    // COMMON DEPOSIT / WITHDRAWAL METHOD
    // --------------------------------------------------

    private boolean singleMovement(int accountId,
                                   BigDecimal amount,
                                   String referenceId,
                                   String description,
                                   boolean deposit) throws SQLException {

        if (amount == null || amount.signum() <= 0) {
            return false;
        }

        String selectQuery = """
            SELECT balance FROM accounts
            WHERE account_id = ?
            FOR UPDATE
            """;

        String updateQuery = """
            UPDATE accounts SET balance = ?
            WHERE account_id = ?
            """;

        String type = deposit ? "DEPOSIT" : "WITHDRAWAL";
        String direction = deposit ? "CREDIT" : "DEBIT";

        try (Connection con = JdbcConnection.getConnection()) {

            con.setAutoCommit(false);

            try {

                BigDecimal balanceBefore;

                // Lock account row and get current balance
                try (PreparedStatement ps = con.prepareStatement(selectQuery)) {

                    ps.setInt(1, accountId);

                    try (ResultSet rs = ps.executeQuery()) {

                        if (!rs.next()) {
                            con.rollback();
                            return false;
                        }

                        balanceBefore = rs.getBigDecimal("balance");
                    }
                }

                // Check sufficient balance for withdrawal
                if (!deposit && balanceBefore.compareTo(amount) < 0) {
                    con.rollback();
                    return false;
                }

                BigDecimal balanceAfter;

                if (deposit) {
                    balanceAfter = balanceBefore.add(amount);
                } else {
                    balanceAfter = balanceBefore.subtract(amount);
                }

                // Update account balance
                try (PreparedStatement ps = con.prepareStatement(updateQuery)) {

                    ps.setBigDecimal(1, balanceAfter);
                    ps.setInt(2, accountId);

                    if (ps.executeUpdate() != 1) {
                        con.rollback();
                        return false;
                    }
                }

                // Insert transaction history
                Transaction transaction = new Transaction();

                transaction.setAccountId(accountId);
                transaction.setTransferId(null);
                transaction.setType(type);
                transaction.setDirection(direction);
                transaction.setAmount(amount);
                transaction.setBalanceBefore(balanceBefore);
                transaction.setBalanceAfter(balanceAfter);
                transaction.setReferenceId(referenceId);
                transaction.setDescription(description);

                insertTransaction(con, transaction);

                con.commit();
                return true;

            } catch (SQLException e) {

                con.rollback();

                System.out.println("Deposit/Withdrawal failed: " + e.getMessage());

                throw e;
            }

        }
    }


    // --------------------------------------------------
    // TRANSFER
    // --------------------------------------------------

    @Override
    public boolean transfer(int senderAccountId,
                            int receiverAccountId,
                            BigDecimal amount) {

        if (amount == null ||
            amount.signum() <= 0 ||
            senderAccountId == receiverAccountId) {

            return false;
        }

        String referenceId;

        try {
            referenceId = generateReferenceId();
        } catch (SQLException e) {
            System.out.println("Reference generation: " + e.getMessage());
            return false;
        }

        String selectQuery = """
            SELECT account_id, balance FROM accounts
            WHERE account_id IN (?, ?)
            ORDER BY account_id
            FOR UPDATE
            """;

        String updateQuery = """
            UPDATE accounts SET balance = ?
            WHERE account_id = ?
            """;

        try (Connection con = JdbcConnection.getConnection()) {

            con.setAutoCommit(false);

            try {

                Map<Integer, BigDecimal> balances = new HashMap<>();

                // Lock both accounts in a consistent order
                try (PreparedStatement ps = con.prepareStatement(selectQuery)) {

                    ps.setInt(1, senderAccountId);
                    ps.setInt(2, receiverAccountId);

                    try (ResultSet rs = ps.executeQuery()) {

                        while (rs.next()) {
                            balances.put(
                                    rs.getInt("account_id"),
                                    rs.getBigDecimal("balance")
                            );
                        }
                    }
                }

                // Verify both accounts exist
                if (!balances.containsKey(senderAccountId) ||
                    !balances.containsKey(receiverAccountId)) {

                    con.rollback();
                    return false;
                }

                BigDecimal senderBefore = balances.get(senderAccountId);
                BigDecimal receiverBefore = balances.get(receiverAccountId);

                // Verify sender has sufficient balance
                if (senderBefore.compareTo(amount) < 0) {
                    con.rollback();
                    return false;
                }

                BigDecimal senderAfter = senderBefore.subtract(amount);
                BigDecimal receiverAfter = receiverBefore.add(amount);

                // Update sender balance
                try (PreparedStatement ps = con.prepareStatement(updateQuery)) {

                    ps.setBigDecimal(1, senderAfter);
                    ps.setInt(2, senderAccountId);

                    if (ps.executeUpdate() != 1) {
                        con.rollback();
                        return false;
                    }
                }

                // Update receiver balance
                try (PreparedStatement ps = con.prepareStatement(updateQuery)) {

                    ps.setBigDecimal(1, receiverAfter);
                    ps.setInt(2, receiverAccountId);

                    if (ps.executeUpdate() != 1) {
                        con.rollback();
                        return false;
                    }
                }

                // Insert one overall transfer record
                String transferQuery = """
                    INSERT INTO transfers
                    (from_account_id, to_account_id, amount, reference_id)
                    VALUES (?, ?, ?, ?)
                    """;

                long transferId;

                try (PreparedStatement ps = con.prepareStatement(
                        transferQuery, Statement.RETURN_GENERATED_KEYS)) {

                    ps.setInt(1, senderAccountId);
                    ps.setInt(2, receiverAccountId);
                    ps.setBigDecimal(3, amount);
                    ps.setString(4, referenceId);

                    if (ps.executeUpdate() != 1) {
                        con.rollback();
                        return false;
                    }

                    try (ResultSet rs = ps.getGeneratedKeys()) {

                        if (!rs.next()) {
                            con.rollback();
                            return false;
                        }

                        transferId = rs.getLong(1);
                    }
                }

                // Insert sender DEBIT transaction
                Transaction debit = new Transaction();

                debit.setAccountId(senderAccountId);
                debit.setTransferId(transferId);
                debit.setType("TRANSFER");
                debit.setDirection("DEBIT");
                debit.setAmount(amount);
                debit.setBalanceBefore(senderBefore);
                debit.setBalanceAfter(senderAfter);
                debit.setReferenceId(referenceId);
                debit.setDescription("Transfer to account ID " + receiverAccountId);

                insertTransaction(con, debit);

                // Insert receiver CREDIT transaction
                Transaction credit = new Transaction();

                credit.setAccountId(receiverAccountId);
                credit.setTransferId(transferId);
                credit.setType("TRANSFER");
                credit.setDirection("CREDIT");
                credit.setAmount(amount);
                credit.setBalanceBefore(receiverBefore);
                credit.setBalanceAfter(receiverAfter);
                credit.setReferenceId(referenceId);
                credit.setDescription("Transfer from account ID " + senderAccountId);

                insertTransaction(con, credit);

                con.commit();
                return true;

            } catch (SQLException e) {

                con.rollback();

                System.out.println("Transfer failed: " + e.getMessage());

                return false;
            }

        } catch (SQLException e) {

            System.out.println("Transfer connection error: " + e.getMessage());

            return false;
        }
    }


    // --------------------------------------------------
    // INSERT TRANSACTION USING EXISTING CONNECTION
    // --------------------------------------------------

    private void insertTransaction(Connection con, Transaction t)
            throws SQLException {

        String query = """
            INSERT INTO transactions
            (account_id, transfer_id, transaction_type,
             transaction_direction, amount, balance_before,
             balance_after, reference_id, description)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            """;

        try (PreparedStatement ps = con.prepareStatement(query)) {

            ps.setInt(1, t.getAccountId());

            if (t.getTransferId() == null) {
                ps.setNull(2, Types.BIGINT);
            } else {
                ps.setLong(2, t.getTransferId());
            }

            ps.setString(3, t.getType());
            ps.setString(4, t.getDirection());
            ps.setBigDecimal(5, t.getAmount());
            ps.setBigDecimal(6, t.getBalanceBefore());
            ps.setBigDecimal(7, t.getBalanceAfter());
            ps.setString(8, t.getReferenceId());
            ps.setString(9, t.getDescription());

            if (ps.executeUpdate() != 1) {
                throw new SQLException("Transaction history insertion failed.");
            }
        }
    }


    // --------------------------------------------------
    // GENERATE UNIQUE REFERENCE ID
    // --------------------------------------------------

    @Override
    public String generateReferenceId() throws SQLException {

        String referenceId;

        String query = """
            SELECT 1 FROM transactions WHERE reference_id = ?
            UNION ALL
            SELECT 1 FROM transfers WHERE reference_id = ?
            LIMIT 1
            """;

        try (Connection con = JdbcConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {

            while (true) {

                long number = 100_000_000_000L
                        + random.nextLong(900_000_000_000L);

                referenceId = "TXN-" + number;

                ps.setString(1, referenceId);
                ps.setString(2, referenceId);

                try (ResultSet rs = ps.executeQuery()) {

                    if (!rs.next()) {
                        return referenceId;
                    }
                }
            }
        }
    }

}
