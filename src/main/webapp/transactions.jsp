
<%@ page contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8"
         session="true" %>

<%@ page import="java.util.List" %>
<%@ page import="Model.Account" %>

<%
    request.setAttribute("currentPage", "transactions");

    String status = request.getParameter("status");

    List<Account> accounts =
            (List<Account>) request.getAttribute("accounts");
%>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>MY BANK — Fund Operations</title>

    <link rel="stylesheet"
          href="<%= request.getContextPath() %>/assets/css/mybank.css">
</head>

<body
    data-theme="<%= session.getAttribute("themeMode") != null
        ? session.getAttribute("themeMode") : "light" %>"
    data-context-path="<%= request.getContextPath() %>">

<div class="mb-app">

    <%@ include file="/portalHeader.jsp" %>

    <main class="mb-main">

        <div class="mb-card"
             style="max-width:580px; margin:0 auto; padding:28px;">

            <h1 style="margin:0 0 6px; font-size:22px; font-weight:900;">
                Fund Operations
            </h1>

            <p class="mb-muted"
               style="margin:0 0 18px; font-size:12px;">
                Deposit, withdraw, or transfer funds securely.
            </p>

            <!-- TRANSACTION STATUS -->

            <% if ("success".equals(status)) { %>

                <div class="mb-subtle-box"
                     style="padding:12px; margin-bottom:16px;">

                    <strong>Transaction successful!</strong>

                    <p class="mb-muted">
                        Your transaction has been processed successfully.
                    </p>
                </div>

            <% } else if (status != null) { %>

                <div class="mb-subtle-box"
                     style="padding:12px; margin-bottom:16px;">

                    <strong>Transaction unsuccessful</strong>

                    <p class="mb-muted">

                        <%
                            switch (status) {

                                case "invalid_input":
                                    out.print("Please provide valid transaction details.");
                                    break;

                                case "invalid_amount":
                                    out.print("Enter a valid amount greater than zero with up to two decimal places.");
                                    break;

                                case "unauthorized_account":
                                    out.print("You cannot use this source account.");
                                    break;

                                case "invalid_pin":
                                    out.print("Incorrect transaction PIN. Please try again.");
                                    break;

                                case "missing_destination":
                                    out.print("Please enter the destination account number.");
                                    break;

                                case "invalid_destination":
                                    out.print("Destination account was not found.");
                                    break;

                                case "same_account":
                                    out.print("Source and destination accounts cannot be the same.");
                                    break;

                                case "invalid_transaction_type":
                                    out.print("Invalid transaction type.");
                                    break;

                                default:
                                    out.print("Transaction failed. Please check your balance and try again.");
                                    break;
                            }
                        %>

                    </p>
                </div>

            <% } %>

            <!-- TRANSACTION FORM -->

            <form action="<%= ctx %>/transactionsController"
                  method="post"
                  autocomplete="off">

                <!-- SOURCE ACCOUNT -->

                <div class="mb-field">

                    <label class="mb-label"
                           for="jspTxSourceAccount">
                        Source Account
                    </label>

                    <select id="jspTxSourceAccount"
                            name="source_account"
                            class="mb-input"
                            required>

                        <option value="">
                            -- Select Source Account --
                        </option>

                        <% if (accounts != null) {
                            for (Account account : accounts) { %>

                                <option value="<%= account.getAccountId() %>">

                                    <%= account.getAccountType() %>
                                    — <%= account.getAccountNumber() %>

                                </option>

                        <%  }
                           } %>

                    </select>

                </div>

                <!-- TRANSACTION TYPE AND AMOUNT -->

                <div class="mb-grid-2" style="gap:12px;">

                    <div class="mb-field">

                        <label class="mb-label"
                               for="jspTxType">
                            Operation Type
                        </label>

                        <select id="jspTxType"
                                name="tx_type"
                                onchange="toggleTransferFields(this.value)"
                                class="mb-input"
                                required>

                            <option value="DEPOSIT">
                                DEPOSIT (Credit)
                            </option>

                            <option value="WITHDRAWAL">
                                WITHDRAWAL (Debit)
                            </option>

                            <option value="TRANSFER">
                                TRANSFER (Debit &amp; Credit)
                            </option>

                        </select>

                    </div>

                    <div class="mb-field">

                        <label class="mb-label"
                               for="jspTxAmount">
                            Amount (&#8377;)
                        </label>

                        <input type="number"
                               id="jspTxAmount"
                               name="amount"
                               min="0.01"
                               step="0.01"
                               required
                               placeholder="1000.00"
                               class="mb-input font-mono">

                    </div>

                </div>

                <!-- TRANSFER DESTINATION -->

                <div id="jspTransferFields"
                     class="mb-subtle-box"
                     style="display:none; padding:14px; margin-bottom:14px;">

                    <div style="font-size:12px; font-weight:800; margin-bottom:10px;">
                        Beneficiary Destination Details
                    </div>

                    <div class="mb-field">

                        <label class="mb-label"
                               for="jspDestinationAccount">
                            Destination Account Number
                        </label>

                        <input type="text"
                               id="jspDestinationAccount"
                               name="destination_account"
                               maxlength="30"
                               class="mb-input"
                               placeholder="Enter destination account number">

                        <p class="mb-muted" style="font-size:11px;">
                            Enter the recipient's bank account number.
                        </p>

                    </div>

                </div>

                <!-- DESCRIPTION -->

                <div class="mb-field">

                    <label class="mb-label"
                           for="jspTxDesc">
                        Description / Reference Note
                    </label>

                    <input type="text"
                           id="jspTxDesc"
                           name="description"
                           maxlength="255"
                           placeholder="Enter transaction description"
                           class="mb-input">

                </div>

                <!-- TRANSACTION PIN -->

                <div class="mb-field">

                    <label class="mb-label"
                           for="jspTxPin">
                        Source Account Transaction PIN
                    </label>

                    <input type="password"
                           id="jspTxPin"
                           name="pin"
                           maxlength="6"
                           pattern="[0-9]{4,6}"
                           inputmode="numeric"
                           required
                           placeholder="Enter source account PIN"
                           class="mb-input font-mono"
                           autocomplete="new-password">

                </div>

                <!-- SUBMIT -->

                <button type="submit"
                        class="mb-shimmer-btn"
                        style="width:100%; padding:13px; font-size:12px;">

                    Execute Transaction

                </button>

            </form>

        </div>

    </main>

</div>

<script>

    function toggleTransferFields(type) {

        const transferFields =
            document.getElementById("jspTransferFields");

        const destination =
            document.getElementById("jspDestinationAccount");

        if (type === "TRANSFER") {

            transferFields.style.display = "block";
            destination.required = true;

        } else {

            transferFields.style.display = "none";
            destination.required = false;
            destination.value = "";
        }
    }

    // Set the correct initial state
    toggleTransferFields(
        document.getElementById("jspTxType").value
    );

</script>

<script src="<%= ctx %>/assets/js/mybank.js"></script>

</body>
</html>
