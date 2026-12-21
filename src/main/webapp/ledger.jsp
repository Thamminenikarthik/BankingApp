<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="true" %>
<% request.setAttribute("currentPage", "ledger"); %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MY BANK &mdash; Transactions</title>
  <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/mybank.css" />
</head>
<body data-theme="<%= session.getAttribute("themeMode") != null ? session.getAttribute("themeMode") : "light" %>" data-context-path="<%= request.getContextPath() %>">
  <div class="mb-app">
    <%@ include file="portalHeader.jsp" %>
    <main class="mb-main">
      <div class="mb-card" style="padding: 22px;">
        <h1 style="margin: 0 0 14px; font-size: 20px; font-weight: 900;">Transactions</h1>

        <form action="<%= ctx %>/BankServlet" method="get" class="mb-grid-4" style="padding-top: 14px; border-top: 1px solid var(--border); margin-bottom: 16px;">
          <input type="hidden" name="action" value="ledger" />
          <div>
            <label class="mb-label" for="jspFilterAcc">Account</label>
            <select id="jspFilterAcc" name="accountId" class="mb-input" style="margin-bottom: 0;">
              <option value="ALL">All Customer Accounts</option>
            </select>
          </div>
          <div>
            <label class="mb-label" for="jspFilterLastN">Last N Transactions</label>
            <div style="display: flex; gap: 6px;">
              <select id="jspFilterLastN" name="lastN" onchange="toggleCustomNInput(this.value)" class="mb-input" style="margin-bottom: 0;">
                <option value="ALL">All Transactions</option>
                <option value="3">Last 3</option>
                <option value="5">Last 5</option>
                <option value="10">Last 10</option>
                <option value="CUSTOM">Custom N...</option>
              </select>
              <input type="text" id="jspFilterCustomN" name="customN" value="5" maxlength="3" pattern="\d+" class="mb-input font-mono" style="display: none; width: 64px; text-align: center; margin-bottom: 0;" />
            </div>
          </div>
          <div>
            <label class="mb-label" for="jspFilterType">Type</label>
            <select id="jspFilterType" name="txType" class="mb-input" style="margin-bottom: 0;">
              <option value="ALL">All Types</option>
              <option value="DEPOSIT">Deposits Only</option>
              <option value="WITHDRAWAL">Withdrawals Only</option>
              <option value="TRANSFER">Transfers Only</option>
            </select>
          </div>
          <div>
            <label class="mb-label" for="jspFilterQuery">Find by TX ID / Ref</label>
            <div style="display: flex; gap: 6px;">
              <input type="text" id="jspFilterQuery" name="q" class="mb-input font-mono" style="margin-bottom: 0;" />
              <button type="submit" class="mb-shimmer-btn" style="padding: 0 14px; font-size: 12px; flex-shrink: 0;">Apply</button>
            </div>
          </div>
        </form>

        <div class="mb-table-wrap">
          <table class="mb-table">
            <thead>
              <tr>
                <th>TX ID</th>
                <th>Account</th>
                <th>Type</th>
                <th>Reference</th>
                <th>Description</th>
                <th style="text-align: right;">Amount</th>
                <th>Timestamp</th>
              </tr>
            </thead>
            <tbody id="jspLedgerBody"></tbody>
          </table>
        </div>
      </div>
    </main>
  </div>
  <script src="<%= ctx %>/assets/js/mybank.js"></script>
</body>
</html>