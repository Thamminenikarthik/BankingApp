<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="true" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Locale" %>
<%@ page import="Model.Account" %>

<%
    request.setAttribute("currentPage", "accounts");

    @SuppressWarnings("unchecked")
    List<Account> accounts = (List<Account>) request.getAttribute("accounts");

    String successMessage = (String) session.getAttribute("successMessage");
    String newAccountNumber = (String) session.getAttribute("newAccountNumber");

    session.removeAttribute("successMessage");
    session.removeAttribute("newAccountNumber");

    String resolvedTheme = (String) session.getAttribute("themeMode");
    if (resolvedTheme == null || resolvedTheme.trim().isEmpty()) {
        resolvedTheme = "light";
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>MY BANK &mdash; My Accounts</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/mybank.css?v=2" />
</head>

<body data-theme="<%= resolvedTheme %>" data-context-path="<%= request.getContextPath() %>">

    <div class="mb-app">

        <%@ include file="/portalHeader.jsp" %>

        <main class="mb-main">
            <div class="accounts-container">

                <div class="accounts-header-row">
                    <h2>My Accounts</h2>
                    <a href="<%= request.getContextPath() %>/open-account.jsp" class="mb-shimmer-btn accounts-new-btn">
                        + Open Account
                    </a>
                </div>

                <% if (successMessage != null && !successMessage.trim().isEmpty()) { %>
                    <div class="success-message">
                        <strong><%= successMessage.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;") %></strong>
                        <% if (newAccountNumber != null && !newAccountNumber.trim().isEmpty()) { %>
                            <p>
                                Your new account number:
                                <span class="font-mono"><%= newAccountNumber.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;") %></span>
                            </p>
                        <% } %>
                    </div>
                <% } %>

                <% if (accounts != null && !accounts.isEmpty()) { %>
                    <div class="accounts-list">
                        <% for (Account account : accounts) {
                            if (account == null) continue;
                            String accType = account.getAccountType() != null
                                    ? account.getAccountType().replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                                    : "Account";
                            String accNum = account.getAccountNumber() != null
                                    ? account.getAccountNumber().replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                                    : "";
                        %>
                            <div class="account-card">
                                <div class="account-card-info">
                                    <h3><%= accType %> Account</h3>
                                    <p class="account-number font-mono">
                                        Account Number: <span><%= accNum %></span>
                                    </p>
                                    <p class="account-balance font-mono" id="balanceDisplay-<%= account.getAccountId() %>">
                                        Available Balance: <span>&#8377;••••••</span>
                                    </p>
                                </div>
                                <div class="account-card-actions">
                                    <button type="button"
                                            class="unlock-balance-btn"
                                            onclick="openBalanceInquiryModal(<%= account.getAccountId() %>)">
                                        Unlock Balance
                                    </button>
                                </div>
                            </div>
                        <% } %>
                    </div>
                <% } else { %>
                    <div class="empty-accounts">
                        <h3>No Accounts Found</h3>
                        <p class="mb-muted">
                            You haven't opened any bank accounts yet. Open your first account to get started.
                        </p>
                        <a href="<%= request.getContextPath() %>/open-account.jsp" class="mb-shimmer-btn accounts-new-btn">
                            Open Account
                        </a>
                    </div>
                <% } %>

            </div>
        </main>

    </div>

    <div id="jspBalanceModal" class="mb-modal-backdrop">
        <div class="mb-modal-card">
            <h3 style="margin: 0 0 8px; font-size: 18px; font-weight: 900;">Unlock Account Balance</h3>
            <p class="mb-muted" style="margin: 0 0 14px; font-size: 12px;">
                Enter your account transaction PIN to reveal the available balance.
            </p>

            <form id="jspBalanceForm"
                  action="<%= request.getContextPath() %>/BankServlet"
                  method="post"
                  onsubmit="return submitUnlockBalance(event);">
                <input type="hidden" name="action" value="checkBalance" />

                <div class="mb-field">
                    <label class="mb-label" for="jspBalanceAccSelect">Account</label>
                    <select id="jspBalanceAccSelect" name="accountId" class="mb-input" required>
                        <% if (accounts != null) {
                             for (Account acc : accounts) {
                               if (acc == null) continue;
                               String optType = acc.getAccountType() != null
                                       ? acc.getAccountType().replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                                       : "Account";
                               String optNum = acc.getAccountNumber() != null
                                       ? acc.getAccountNumber().replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
                                       : "";
                        %>
                            <option value="<%= acc.getAccountId() %>">
                                <%= optType %> (<%= optNum %>)
                            </option>
                        <%     }
                           } %>
                    </select>
                </div>

                <div class="mb-field">
                    <label class="mb-label" for="jspBalancePinInput">Transaction PIN</label>
                    <input type="password"
                           id="jspBalancePinInput"
                           name="pin"
                           maxlength="6"
                           pattern="\d{4,6}"
                           required
                           placeholder="Enter PIN"
                           class="mb-input font-mono" />
                </div>

                <div id="jspBalanceResult"
                     style="display: none; margin-bottom: 14px; padding: 10px 12px; border-radius: 8px; font-size: 13px; font-weight: 700;">
                </div>

                <div style="display: flex; justify-content: flex-end; gap: 10px;">
                    <button type="button"
                            class="mb-secondary-btn"
                            style="padding: 8px 14px; font-size: 12px;"
                            onclick="closeJspModal('jspBalanceModal')">
                        Close
                    </button>
                    <button type="submit"
                            class="mb-shimmer-btn"
                            style="padding: 8px 16px; font-size: 12px;">
                        Unlock
                    </button>
                </div>
            </form>
        </div>
    </div>

    <script src="<%= request.getContextPath() %>/assets/js/mybank.js">
    
    </script>
    

</body>

</html>