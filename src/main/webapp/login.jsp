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
    request.removeAttribute("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MY BANK &mdash; Customer Sign In</title>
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
        <div id="mbOverlayTitle" style="font-size: 14px; font-weight: 900;">Signing In...</div>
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
          <form action="<%= ctx %>/loginController" method="post" style="margin: 0;">
            <input type="hidden" name="action" value="setTheme" />
            <input type="hidden" name="returnPage" value="login.jsp" />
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
          <a href="<%= ctx %>/login.jsp" class="mb-nav-btn active" style="text-decoration: none;">Sign In</a>
          <a href="<%= ctx %>/register.jsp" class="mb-nav-btn" style="text-decoration: none;">Register</a>
        </div>
      </div>

      <div class="mb-card" style="max-width: 440px; margin: 0 auto; padding: 28px;">
      
        <form id="jspLoginForm" action="<%= ctx %>/loginController" method="post">
          <input type="hidden" name="action" value="login" />
          <div style="text-align: center; margin-bottom: 20px;">
            <h1 style="margin: 0; font-size: 22px; font-weight: 900;">Customer Sign In</h1>
            <p class="mb-muted" style="margin: 6px 0 0; font-size: 12px;">Sign in with your Customer ID or Email</p>
          </div>

          <div class="mb-field">
            <label class="mb-label" for="jspLoginId">Customer ID or Email</label>
            <input type="text" id="jspLoginId" name="identifier" required class="mb-input font-mono" />
          </div>

          <div class="mb-field">
            <label class="mb-label" for="jspLoginPwd">Login Password</label>
            <input type="password" id="jspLoginPwd" name="password" required class="mb-input" />
          </div>

          <button type="submit" class="mb-shimmer-btn" style="width: 100%; padding: 13px; font-size: 12px;">
            Sign In
          </button>
        </form>
      </div>
    </main>
  </div>
  <script src="<%= ctx %>/assets/js/mybank.js"></script>
</body>
</html>