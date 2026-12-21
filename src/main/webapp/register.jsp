<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="true" %>
<%
    String ctx = request.getContextPath();
    if (session.getAttribute("customer") != null) {
        response.sendRedirect(ctx + "/accounts.jsp");
        return;
    }
    String themeMode = (String) session.getAttribute("themeMode");
    if (themeMode == null || themeMode.trim().isEmpty()) {
        themeMode = "light";
    }
    String flashSuccess = (String) request.getAttribute("success");
    String flashError = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MY BANK &mdash; Create Account Profile</title>
  <link rel="stylesheet" href="<%= ctx %>/assets/css/mybank.css" />
</head>
<body data-theme="<%= themeMode %>" data-context-path="<%= ctx %>">
  <div class="mb-app">
    <div id="mbCoinVaultOverlay" class="mb-coin-overlay" aria-live="polite">
      <div class="mb-coin-stage">
        <div class="mb-gold-coin mb-coin-1">&#8377;</div>
        <div class="mb-gold-coin mb-coin-2">&#8377;</div>
        <div class="mb-gold-coin mb-coin-3">&#8377;</div>
        <div class="mb-vault-slot"><span class="mb-vault-slot-bar"></span></div>
      </div>
      <div style="text-align: center; margin-top: 8px;">
        <div id="mbOverlayTitle" style="font-size: 14px; font-weight: 900;">Creating Profile...</div>
        <div id="mbOverlaySub" class="mb-muted" style="font-size: 12px; margin-top: 4px;">Communicating with MY BANK Server</div>
      </div>
    </div>

    <header class="mb-header">
      <div class="mb-header-inner">
        <a href="<%= ctx %>/login.jsp" class="mb-brand" style="text-decoration: none;">
          <span class="mb-logo-badge">MB</span>
          <span class="mb-brand-title">MY BANK</span>
        </a>
        <div class="mb-header-controls">
          <form action="<%= ctx %>/BankServlet" method="post" style="margin: 0;">
            <input type="hidden" name="action" value="setTheme" />
            <input type="hidden" name="returnPage" value="register.jsp" />
            <select id="jspThemeSelect" name="themeMode" onchange="applyJspTheme(this.value)" aria-label="Surface Theme" class="mb-select mb-theme-select">
              <option value="light" <%= "light".equals(themeMode) ? "selected" : "" %>>Crisp Light</option>
              <option value="dark" <%= "dark".equals(themeMode) ? "selected" : "" %>>Slate Dark</option>
              <option value="oled" <%= "oled".equals(themeMode) ? "selected" : "" %>>OLED Pitch</option>
            </select>
          </form>
        </div>
      </div>
    </header>

    <main class="mb-main">
      <% if (flashSuccess != null && !flashSuccess.trim().isEmpty()) { %>
        <div class="mb-alert-success"><%= flashSuccess.replace("<", "&lt;").replace(">", "&gt;") %></div>
      <% } %>
      <% if (flashError != null && !flashError.trim().isEmpty()) { %>
        <div class="mb-alert-error"><%= flashError.replace("<", "&lt;").replace(">", "&gt;") %></div>
      <% } %>

      <div style="display: flex; justify-content: center; margin-bottom: 20px;">
        <div class="mb-subtle-box" style="display: inline-flex; padding: 4px; border-radius: 16px;">
          <a href="<%= ctx %>/login.jsp" class="mb-nav-btn" style="text-decoration: none;">Sign In</a>
          <a href="<%= ctx %>/register.jsp" class="mb-nav-btn active" style="text-decoration: none;">Register</a>
        </div>
      </div>

      <div class="mb-card" style="max-width: 440px; margin: 0 auto; padding: 28px;">
        <form id="jspRegisterForm" action="<%= ctx %>/registerController" method="post">
          <input type="hidden" name="action" value="register" />
          <div style="text-align: center; margin-bottom: 20px;">
            <h1 style="margin: 0; font-size: 22px; font-weight: 900;">Create Account Profile</h1>
            <p class="mb-muted" style="margin: 6px 0 0; font-size: 12px;">Set your account Transaction PIN when opening an account.</p>
          </div>

          <div class="mb-field">
            <label class="mb-label" for="jspRegName">Full Name</label>
            <input type="text" id="jspRegName" name="customer_name" required class="mb-input" />
          </div>

          <div class="mb-grid-2" style="gap: 12px;">
            <div class="mb-field">
              <label class="mb-label" for="jspRegEmail">Email Address</label>
              <input type="email" id="jspRegEmail" name="customer_email" required class="mb-input" />
            </div>
            <div class="mb-field">
              <label class="mb-label" for="jspRegMobile">Mobile Number</label>
              <input type="tel" id="jspRegMobile" name="mobile_number" pattern="[6-9][0-9]{9}" maxlength="10" required class="mb-input font-mono" />
            </div>
          </div>

          <div class="mb-field">
            <label class="mb-label" for="jspRegPwd">Create Password</label>
            <input type="password" id="jspRegPwd" name="customer_password" minlength="8" required class="mb-input" />
          </div>

          <div class="mb-field">
            <label class="mb-label" for="jspRegConfirm">Confirm Password</label>
            <input type="password" id="jspRegConfirm" name="confirm_password" required class="mb-input" />
          </div>

          <button type="submit" class="mb-shimmer-btn" style="width: 100%; padding: 13px; font-size: 12px;">
            Register
          </button>
        </form>
      </div>
    </main>
  </div>
  <script src="<%= ctx %>/assets/js/mybank.js"></script>
</body>
</html>