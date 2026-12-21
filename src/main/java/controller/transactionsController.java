
package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.List;

import DAO_Interfaces.TransactionDAOInterface;
import DAO_Interfaces.Implementation.AccountDAO_Implementation;
import DAO_Interfaces.Implementation.TransactionDAO_Implementation;
import Model.Account;
import Model.Customer;
import Model.Transaction;

@WebServlet("/transactionsController")
public class transactionsController extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private final AccountDAO_Implementation accountDAO =
            new AccountDAO_Implementation();

    private final TransactionDAOInterface transactionDAO =
            new TransactionDAO_Implementation();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);

        if (session == null ||
                session.getAttribute("customer") == null) {

            response.sendRedirect(
                    request.getContextPath() + "/login.jsp");
            return;
        }

        Customer customer =
                (Customer) session.getAttribute("customer");

        List<Account> accounts =
                accountDAO.findByCustomerId(customer.getCustomerId());

        request.setAttribute("accounts", accounts);
        request.setAttribute("currentPage", "transactions");

        request.getRequestDispatcher("/transactions.jsp")
               .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        String contextPath = request.getContextPath();

        HttpSession session = request.getSession(false);

        if (session == null ||
                session.getAttribute("customer") == null) {

            response.sendRedirect(contextPath + "/login.jsp");
            return;
        }

        Customer customer =
                (Customer) session.getAttribute("customer");

        String sourceAcc = request.getParameter("source_account");
        String transactionType = request.getParameter("tx_type");
        String amountValue = request.getParameter("amount");
        String description = request.getParameter("description");
        String destinationAcc =
                request.getParameter("destination_account");
        String enteredPin = request.getParameter("pin");

        try {

            // 1. Validate required fields

            if (sourceAcc == null || sourceAcc.isBlank() ||
                    transactionType == null || transactionType.isBlank() ||
                    amountValue == null || amountValue.isBlank() ||
                    enteredPin == null || enteredPin.isBlank()) {

                redirect(response, contextPath, "invalid_input");
                return;
            }

            // 2. Parse source account ID and amount

            int sourceAccountId =
                    Integer.parseInt(sourceAcc.trim());

            BigDecimal amount =
                    new BigDecimal(amountValue.trim());

            if (amount.compareTo(BigDecimal.ZERO) <= 0 ||
                    amount.scale() > 2) {

                redirect(response, contextPath, "invalid_amount");
                return;
            }

            transactionType = transactionType.trim().toUpperCase();

            // 3. Retrieve source account and verify ownership

            List<Account> customerAccounts =
                    accountDAO.findByCustomerId(customer.getCustomerId());

            Account sourceAccount = null;

            for (Account account : customerAccounts) {

                if (account.getAccountId() == sourceAccountId) {
                    sourceAccount = account;
                    break;
                }
            }

            if (sourceAccount == null) {
                redirect(response, contextPath, "unauthorized_account");
                return;
            }

            // 4. Verify plain-text transaction PIN

            String storedPin =
                    accountDAO.getTransactionPin(sourceAccountId);

            if (storedPin == null ||
                    !storedPin.equals(enteredPin.trim())) {

                redirect(response, contextPath, "invalid_pin");
                return;
            }

            // 5. Process transaction

            boolean transactionSuccess = false;

            switch (transactionType) {

                case "DEPOSIT":

                    Transaction deposit = new Transaction();

                    deposit.setAccountId(sourceAccountId);
                    deposit.setTransactionType("DEPOSIT");
                    deposit.setDirection("CREDIT");
                    deposit.setAmount(amount);

                    deposit.setReferenceId(
                            transactionDAO.generateReferenceId());

                    deposit.setDescription(description);

                    transactionSuccess =
                            transactionDAO.deposit(deposit);

                    break;

                case "WITHDRAWAL":

                    transactionSuccess =
                            transactionDAO.withdraw(
                                    sourceAccountId,
                                    amount,
                                    null,
                                    description
                            );

                    break;

                case "TRANSFER":

                    if (destinationAcc == null ||
                            destinationAcc.isBlank()) {

                        redirect(response, contextPath,
                                "missing_destination");
                        return;
                    }

                    // Find recipient using actual account number

                    Account destinationAccount =
                            accountDAO.findAccountByNumber(
                                    destinationAcc.trim());

                    if (destinationAccount == null) {

                        redirect(response, contextPath,
                                "invalid_destination");
                        return;
                    }

                    int destinationAccountId =
                            destinationAccount.getAccountId();

                    if (sourceAccountId == destinationAccountId) {

                        redirect(response, contextPath,
                                "same_account");
                        return;
                    }

                    transactionSuccess =
                            transactionDAO.transfer(
                                    sourceAccountId,
                                    destinationAccountId,
                                    amount
                            );

                    break;

                default:

                    redirect(response, contextPath,
                            "invalid_transaction_type");
                    return;
            }

            // 6. Return transaction result

            if (transactionSuccess) {

                redirect(response, contextPath, "success");

            } else {

                redirect(response, contextPath, "failed");
            }

        } catch (NumberFormatException e) {

            redirect(response, contextPath, "invalid_input");

        } catch (SQLException e) {

            getServletContext().log(
                    "Transaction reference generation failed", e);

            redirect(response, contextPath, "failed");

        } catch (Exception e) {

            getServletContext().log(
                    "Transaction processing failed", e);

            redirect(response, contextPath, "failed");
        }
    }

    private void redirect(HttpServletResponse response,
                          String contextPath,
                          String status) throws IOException {

        response.sendRedirect(
                contextPath + "/transactionsController?status=" + status);
    }
}
