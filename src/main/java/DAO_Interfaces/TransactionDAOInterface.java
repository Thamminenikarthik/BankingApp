
package DAO_Interfaces;

import Model.Transaction;

import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.List;

public interface TransactionDAOInterface {

    long createTransaction(Transaction transaction);

    Transaction findById(long transactionId);

    List<Transaction> findByAccountId(int accountId);

    List<Transaction> findByReferenceId(String referenceId);

    List<Transaction> findRecentByAccountId(int accountId, int limit);

    boolean transfer(int senderAccountId, int receiverAccountId, BigDecimal amount);

    boolean deposit(Transaction transact) throws SQLException;

    boolean withdraw(int accountId, BigDecimal amount,
                     String referenceId, String description);

    String generateReferenceId() throws SQLException;
}
