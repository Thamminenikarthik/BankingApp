
package DAO_Interfaces;

import Model.Account;

import java.math.BigDecimal;
import java.util.List;

public interface AccountDAOInterface {

    int createAccount(Account account);

    Account findById(int accountId);

    Account findAccountByNumber(String accountNumber);

    BigDecimal getBalance(int accountId);

    boolean findByAccountNumber(String accountNumber);

    List<Account> findByCustomerId(int customerId);

    boolean customerIsExist(int customerId);

	String getTransactionPin(int accountId);
}
