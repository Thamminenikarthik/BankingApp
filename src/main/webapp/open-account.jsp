<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="true" %>
<%@ page import="java.util.List" %>
<%@ page import="Model.Account" %>

<%
    request.setAttribute("currentPage", "open-account");

    String errorMessage = (String) session.getAttribute("errorMessage");
    if (errorMessage != null) {
        session.removeAttribute("errorMessage");
    }
%>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />

    <title>MY BANK &mdash; Open New Account</title>

    <link rel="stylesheet"
          href="<%= request.getContextPath() %>/assets/css/mybank.css?v=2" />

</head>

<body
    data-theme="<%= session.getAttribute("themeMode") != null ? session.getAttribute("themeMode") : "light" %>"
    data-context-path="<%= request.getContextPath() %>">

    <div class="mb-app">

        <%@ include file="/portalHeader.jsp" %>

        <main class="mb-main">

            <div class="mb-card"
                 style="max-width: 580px; margin: 0 auto; padding: 28px;">

                <form id="openAccountForm"
                      action="<%= request.getContextPath() %>/openAccController"
                      method="post">

                    <input type="hidden"
                           name="action"
                           value="createAccount" />

                    <h1 style="margin: 0 0 6px; font-size: 22px; font-weight: 900;">
                        Open a New Account
                    </h1>

                    <p class="mb-muted"
                       style="margin: 0 0 18px; font-size: 12px;">
                        Initial deposit, and per-account Transaction PIN.
                    </p>

                    <% if (errorMessage != null && !errorMessage.trim().isEmpty()) {
                        String safeError = errorMessage
                                .replace("&", "&amp;")
                                .replace("<", "&lt;")
                                .replace(">", "&gt;")
                                .replace("\"", "&quot;");
                    %>
                        <div class="error-message">
                            <strong style="color:#FF0000">Account creation failed!</strong>
                            <p style="color:#FF7300"><%= safeError %></p>
                        </div>
                    <% } %>

                    <!-- 1. Account Type -->
                    <div class="mb-field">
                        <label class="mb-label" for="jspNewAccType">
                            1. Account Type (Max 1 Savings, 1 Current)
                        </label>
                        <select id="jspNewAccType"
                                name="account_type"
                                class="mb-input"
                                required>
                            <option value="SAVINGS">
                                SAVINGS ACCOUNT (Min Opening Deposit &#8377;1,000)
                            </option>
                            <option value="CURRENT">
                                CURRENT ACCOUNT (Min Opening Deposit &#8377;5,000)
                            </option>
                        </select>
                    </div>

                    <!-- 2. Initial Deposit -->
                    <div class="mb-field">
                        <label class="mb-label" for="jspNewDeposit">
                            2. Initial Deposit (&#8377;)
                        </label>
                        <input type="text"
                               id="jspNewDeposit"
                               name="initial_deposit"
                               inputmode="decimal"
                               pattern="^\d+(\.\d{1,2})?$"
                               required
                               placeholder="1000.00"
                               class="mb-input font-mono"
                               style="margin-bottom: 0;" />
                        <div id="jspDepositHint"
                             style="margin-top: 6px; font-size: 12px; font-weight: 600; color: var(--muted);">
                            Minimum opening deposit: &#8377;1,000.00
                        </div>
                    </div>

                    <!-- 3. Transaction PIN -->
                    <div class="mb-subtle-box"
                         style="padding: 14px; margin-bottom: 16px;">

                        <div style="font-size: 12px; font-weight: 800; margin-bottom: 10px;">
                            3. Create Account Transaction PIN (4&ndash;6 Digits)
                        </div>

                        <div class="mb-grid-2" style="gap: 12px;">

                            <input type="password"
                                   id="jspNewPin"
                                   name="transaction_pin"
                                   maxlength="6"
                                   pattern="\d{4,6}"
                                   required
                                   placeholder="Create PIN"
                                   class="mb-input font-mono"
                                   style="margin-bottom: 0;" />

                            <input type="password"
                                   id="jspNewConfirmPin"
                                   name="confirm_pin"
                                   maxlength="6"
                                   pattern="\d{4,6}"
                                   required
                                   placeholder="Confirm PIN"
                                   class="mb-input font-mono"
                                   style="margin-bottom: 0;" />

                        </div>

                        <div id="jspPinHint"
                             style="margin-top: 8px; font-size: 12px; font-weight: 600; color: var(--muted);">
                            Enter a 4&ndash;6 digit PIN and re-enter the exact same PIN to confirm.
                        </div>

                    </div>

                    <!-- Action Buttons -->
                    <div style="display: flex; justify-content: flex-end; gap: 10px;">

                        <a href="<%= request.getContextPath() %>/accountsController"
                           class="mb-secondary-btn"
                           style="padding: 11px 16px; font-size: 12px; text-decoration: none;">
                            Cancel
                        </a>

                        <button type="submit"
                                class="mb-shimmer-btn"
                                style="padding: 11px 20px; font-size: 12px;">
                            Open Account
                        </button>

                    </div>

                </form>

            </div>

        </main>

    </div>

    <script src="<%= request.getContextPath() %>/assets/js/mybank.js"></script>

</body>

</html>