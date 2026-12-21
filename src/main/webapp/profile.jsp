<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="true" %>
<% request.setAttribute("currentPage", "profile"); %>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MY BANK &mdash; Profile &amp; Security</title>
  <link rel="stylesheet" href="<%= request.getContextPath() %>/assets/css/mybank.css" />
</head>
<body data-theme="<%= session.getAttribute("themeMode") != null ? session.getAttribute("themeMode") : "light" %>" data-context-path="<%= request.getContextPath() %>">
  <div class="mb-app">
    <%@ include file="portalHeader.jsp" %>
    <main class="mb-main">
      <div class="mb-card" style="padding: 22px; margin-bottom: 18px;">
        <h1 id="jspProfileName" style="margin: 0 0 14px; font-size: 18px; font-weight: 900;">Customer Profile</h1>
        <div class="mb-grid-4">
          <div class="mb-subtle-box" style="padding: 12px 14px;">
            <div class="mb-label">Registered Email</div>
            <div id="jspProfileEmail" style="font-size: 12px; font-weight: 700; margin-top: 4px;"></div>
          </div>
          <div class="mb-subtle-box" style="padding: 12px 14px;">
            <div class="mb-label">Mobile Number</div>
            <div id="jspProfileMobile" class="font-mono" style="font-size: 12px; font-weight: 700; margin-top: 4px;"></div>
          </div>
          <div class="mb-subtle-box" style="padding: 12px 14px;">
            <div class="mb-label">Active Accounts</div>
            <div id="jspProfileAccCount" style="font-size: 12px; font-weight: 700; margin-top: 4px;"></div>
          </div>
          <div class="mb-subtle-box" style="padding: 12px 14px;">
            <div class="mb-label">Account PIN Status</div>
            <div id="jspProfilePinStatus" style="font-size: 12px; font-weight: 700; margin-top: 4px; color: #10b981;"></div>
          </div>
        </div>
      </div>

      <div class="mb-grid-3">
        <div class="mb-card" style="padding: 20px;">
          <h2 style="margin: 0 0 6px; font-size: 14px; font-weight: 900;">Login Password</h2>
          <p class="mb-muted" style="margin: 0 0 14px; font-size: 12px;">Update your account sign-in password.</p>
          <button type="button" onclick="openJspProfileModal('jspPwdModal')" class="mb-secondary-btn" style="padding: 10px 12px; font-size: 12px;">Change Password &rarr;</button>
        </div>
        <div class="mb-card" style="padding: 20px;">
          <h2 style="margin: 0 0 6px; font-size: 14px; font-weight: 900;">Account Transaction PIN</h2>
          <p class="mb-muted" style="margin: 0 0 14px; font-size: 12px;">Update the 4&ndash;6 digit PIN for an account.</p>
          <button type="button" onclick="openJspPinModal()" class="mb-secondary-btn" style="padding: 10px 12px; font-size: 12px;">Change Account PIN &rarr;</button>
        </div>
        <div class="mb-card" style="padding: 20px;">
          <h2 style="margin: 0 0 6px; font-size: 14px; font-weight: 900;">Preferences &amp; Limits</h2>
          <p class="mb-muted" style="margin: 0 0 14px; font-size: 12px;">Configure alerts and daily outbound limits.</p>
          <button type="button" onclick="openJspProfileModal('jspPrefModal')" class="mb-secondary-btn" style="padding: 10px 12px; font-size: 12px;">Configure Settings &rarr;</button>
        </div>
      </div>
    </main>

    <div id="jspPwdModal" class="mb-modal-backdrop">
      <div class="mb-modal-card">
        <form action="<%= ctx %>/BankServlet" method="post">
          <input type="hidden" name="action" value="changePassword" />
          <h3 style="margin: 0 0 14px; font-size: 16px; font-weight: 900;">Change Login Password</h3>
          <div class="mb-field">
            <label class="mb-label" for="jspOldPwd">Current Login Password</label>
            <input type="password" id="jspOldPwd" name="old_password" required class="mb-input" />
          </div>
          <div class="mb-field">
            <label class="mb-label" for="jspNewPwd">New Password</label>
            <input type="password" id="jspNewPwd" name="new_password" required class="mb-input" />
          </div>
          <div class="mb-field">
            <label class="mb-label" for="jspConfirmPwd">Confirm New Password</label>
            <input type="password" id="jspConfirmPwd" name="confirm_password" required class="mb-input" />
          </div>
          <div style="display: flex; justify-content: flex-end; gap: 10px;">
            <button type="button" onclick="closeJspModal('jspPwdModal')" class="mb-secondary-btn" style="padding: 9px 14px; font-size: 12px;">Cancel</button>
            <button type="submit" class="mb-shimmer-btn" style="padding: 9px 16px; font-size: 12px;">Update Password</button>
          </div>
        </form>
      </div>
    </div>

    <div id="jspPinModal" class="mb-modal-backdrop">
      <div class="mb-modal-card">
        <form action="<%= ctx %>/BankServlet" method="post">
          <input type="hidden" name="action" value="changeAccountPin" />
          <h3 style="margin: 0 0 14px; font-size: 16px; font-weight: 900;">Change Account Transaction PIN</h3>
          <div class="mb-field">
            <label class="mb-label" for="jspPinAccSelect">Select Bank Account</label>
            <select id="jspPinAccSelect" name="account_id" class="mb-input"></select>
          </div>
          <div class="mb-field">
            <label class="mb-label" for="jspPinLoginPwd">Current Login Password</label>
            <input type="password" id="jspPinLoginPwd" name="login_password" required class="mb-input" />
          </div>
          <div class="mb-field">
            <label class="mb-label" for="jspPinCurrent">Current Account PIN</label>
            <input type="password" id="jspPinCurrent" name="current_pin" maxlength="6" pattern="\d{4,6}" required class="mb-input font-mono" />
          </div>
          <div class="mb-grid-2" style="gap: 10px;">
            <div class="mb-field">
              <label class="mb-label" for="jspPinNew">New PIN (4&ndash;6 Digits)</label>
              <input type="password" id="jspPinNew" name="new_pin" maxlength="6" pattern="\d{4,6}" required class="mb-input font-mono" />
            </div>
            <div class="mb-field">
              <label class="mb-label" for="jspPinConfirm">Confirm New PIN</label>
              <input type="password" id="jspPinConfirm" name="confirm_pin" maxlength="6" pattern="\d{4,6}" required class="mb-input font-mono" />
            </div>
          </div>
          <div style="display: flex; justify-content: flex-end; gap: 10px;">
            <button type="button" onclick="closeJspModal('jspPinModal')" class="mb-secondary-btn" style="padding: 9px 14px; font-size: 12px;">Cancel</button>
            <button type="submit" class="mb-shimmer-btn" style="padding: 9px 16px; font-size: 12px;">Update Account PIN</button>
          </div>
        </form>
      </div>
    </div>

    <div id="jspPrefModal" class="mb-modal-backdrop">
      <div class="mb-modal-card">
        <form action="<%= ctx %>/BankServlet" method="post">
          <input type="hidden" name="action" value="savePreferences" />
          <h3 style="margin: 0 0 14px; font-size: 16px; font-weight: 900;">Banking Preferences &amp; Limits</h3>
          <div class="mb-subtle-box" style="padding: 12px 14px; margin-bottom: 12px; display: flex; justify-content: space-between; align-items: center;">
            <span style="font-size: 12px; font-weight: 700;">Email &amp; SMS Alerts</span>
            <input type="checkbox" id="jspPrefAlerts" name="alerts_enabled" checked style="width: 16px; height: 16px;" />
          </div>
          <div class="mb-subtle-box" style="padding: 12px 14px; margin-bottom: 16px; display: flex; justify-content: space-between; align-items: center;">
            <span style="font-size: 12px; font-weight: 700;">Daily Outbound Limit</span>
            <select id="jspPrefLimit" name="daily_limit" class="mb-select font-mono" style="padding: 6px 10px;">
              <option value="50000">&#8377;50,000</option>
              <option value="100000" selected>&#8377;1,00,000</option>
              <option value="500000">&#8377;5,00,000</option>
            </select>
          </div>
          <div style="display: flex; justify-content: flex-end; gap: 10px;">
            <button type="button" onclick="closeJspModal('jspPrefModal')" class="mb-secondary-btn" style="padding: 9px 14px; font-size: 12px;">Cancel</button>
            <button type="submit" class="mb-shimmer-btn" style="padding: 9px 16px; font-size: 12px;">Save Preferences</button>
          </div>
        </form>
      </div>
    </div>
  </div>
  <script src="<%= ctx %>/assets/js/mybank.js"></script>
</body>
</html>