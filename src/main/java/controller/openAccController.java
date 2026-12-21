
package controller;

import java.io.IOException;
import java.math.BigDecimal;
import java.security.SecureRandom;
import java.util.List;

import DAO_Interfaces.AccountDAOInterface;
import DAO_Interfaces.Implementation.AccountDAO_Implementation;

import Model.Account;
import Model.Customer;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/openAccController")
public class openAccController extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private static final int MAX_ACCOUNTS_PER_CUSTOMER = 2;

    private static final SecureRandom secureRandom = new SecureRandom();

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        // 1. Check customer session
        Customer customer = (session != null)
                ? (Customer) session.getAttribute("customer")
                : null;

        if (customer == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // 2. Get frontend parameters
        String accountType = request.getParameter("account_type");
        String depositValue = request.getParameter("initial_deposit");
        String transactionPin = request.getParameter("transaction_pin");

        // 3. Validate required fields
        if (accountType == null || depositValue == null ||
            transactionPin == null ||
            accountType.isBlank() ||
            depositValue.isBlank() ||
            transactionPin.isBlank()) {

            session.setAttribute("errorMessage",
                    "Please fill in all required fields.");

            response.sendRedirect(
                    request.getContextPath() + "/open-account.jsp");
            return;
        }

        // 4. Validate account type
        if (!accountType.equalsIgnoreCase("SAVINGS") &&
            !accountType.equalsIgnoreCase("CURRENT")) {

            session.setAttribute("errorMessage",
                    "Invalid account type.");

            response.sendRedirect(
                    request.getContextPath() + "/open-account.jsp");
            return;
        }

        // 5. Convert deposit amount to BigDecimal
        BigDecimal initialBalance;

        try {
            initialBalance = new BigDecimal(depositValue.trim());

            if (initialBalance.compareTo(BigDecimal.ZERO) < 0 ||
                initialBalance.scale() > 2) {

                throw new NumberFormatException();
            }

        } catch (NumberFormatException e) {

            session.setAttribute("errorMessage",
                    "Please enter a valid deposit amount.");

            response.sendRedirect(
                    request.getContextPath() + "/open-account.jsp");
            return;
        }

        // 6. Validate transaction PIN
        if (!transactionPin.matches("\\d{4,6}")) {

            session.setAttribute("errorMessage",
                    "Transaction PIN must contain 4 to 6 digits.");

            response.sendRedirect(
                    request.getContextPath() + "/open-account.jsp");
            return;
        }

        // 7. Initialize DAO
        AccountDAOInterface accountDAO =
                new AccountDAO_Implementation();

        // 8. Fetch existing customer accounts
        List<Account> existingAccounts =
                accountDAO.findByCustomerId(customer.getCustomerId());

        if (existingAccounts == null) {
            session.setAttribute("errorMessage",
                    "Unable to retrieve your existing accounts.");

            response.sendRedirect(
                    request.getContextPath() + "/open-account.jsp");
            return;
        }

        // 9. Check maximum account limit
        if (existingAccounts.size() >= MAX_ACCOUNTS_PER_CUSTOMER) {

            session.setAttribute("errorMessage",
                    "You already have the maximum of "
                    + MAX_ACCOUNTS_PER_CUSTOMER
                    + " accounts.");

            response.sendRedirect(
                    request.getContextPath() + "/open-account.jsp");
            return;
        }

        // 10. Check duplicate account type
        for (Account existing : existingAccounts) {

            if (accountType.equalsIgnoreCase(
                    existing.getAccountType())) {

                session.setAttribute("errorMessage",
                        "You already have a " + accountType
                        + " account.");

                response.sendRedirect(
                        request.getContextPath() + "/open-account.jsp");
                return;
            }
        }

        // 11. Generate unique account number
        String accountNumber;

        do {
            long randomNumber =
                    secureRandom.nextLong(10000000L, 99999999L);

            accountNumber = "ACTN" + randomNumber;

        } while (accountDAO.findByAccountNumber(accountNumber));

        // 12. Create Account object
        Account account = new Account();

        account.setCustomerId(customer.getCustomerId());
        account.setAccountNumber(accountNumber);
        account.setAccountType(accountType.toUpperCase());
        account.setBalance(initialBalance);
        account.setTransactionPin(transactionPin);

        // 13. Save account
        try {

            int accountId = accountDAO.createAccount(account);

            if (accountId > 0) {

                session.setAttribute("successMessage",
                        "Account created successfully!");

                session.setAttribute("newAccountNumber",
                        accountNumber);

                response.sendRedirect(
                        request.getContextPath() + "/accountsController");
                return;
            }

            session.setAttribute("errorMessage",
                    "Unable to create account. Please try again.");

            response.sendRedirect(
                    request.getContextPath() + "/open-account.jsp");

        } catch (Exception e) {

            getServletContext().log("Account creation failed", e);

            session.setAttribute("errorMessage",
                    "Account creation failed. Please try again.");

            response.sendRedirect(
                    request.getContextPath() + "/open-account.jsp");
        }
    }
}
