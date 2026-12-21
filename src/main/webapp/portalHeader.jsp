
<%@ page import="Model.Customer" %>

<%
    String ctx = request.getContextPath();

    Customer sessionCustomer =
        (Customer) session.getAttribute("customer");

    if (sessionCustomer == null) {
        response.sendRedirect(ctx + "/login.jsp");
        return;
    }

    String resolvedName = "Customer";
    String resolvedInitial = "C";

    if (sessionCustomer.getCustomerName() != null &&
        !sessionCustomer.getCustomerName().trim().isEmpty()) {

        resolvedName = sessionCustomer.getCustomerName().trim();
        resolvedInitial = resolvedName.substring(0, 1).toUpperCase();
    }

    String safeResolvedName = resolvedName
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;");

    String currentPage =
        (String) request.getAttribute("currentPage");

    if (currentPage == null) {
        currentPage = "";
    }

    String theme = (String) session.getAttribute("themeMode");

    if (theme == null || theme.trim().isEmpty()) {
        theme = "light";
        session.setAttribute("themeMode", theme);
    }

    String flashSuccess = (String) request.getAttribute("success");
    String flashError = (String) request.getAttribute("error");
%>

<div id="mbCoinVaultOverlay" class="mb-coin-overlay" aria-live="polite">
    <div class="mb-coin-stage">
        <div class="mb-gold-coin mb-coin-1">&#8377;</div>
        <div class="mb-gold-coin mb-coin-2">&#8377;</div>
        <div class="mb-gold-coin mb-coin-3">&#8377;</div>
        <div class="mb-vault-slot">
            <span class="mb-vault-slot-bar"></span>
        </div>
    </div>

    <div style="text-align:center; margin-top:8px;">
        <div id="mbOverlayTitle"
             style="font-size:14px; font-weight:900;">
            Processing Request...
        </div>

        <div id="mbOverlaySub" class="mb-muted"
             style="font-size:12px; margin-top:4px;">
            Communicating with MY BANK Server
        </div>
    </div>
</div>

<header class="mb-header">
    <div class="mb-header-inner">

        <div style="display:flex; align-items:center; gap:10px;">

            <button type="button"
                    onclick="toggleJspDrawer(true)"
                    class="mb-icon-btn"
                    title="Toggle Customer Drawer"
                    aria-label="Toggle Customer Drawer">
                &#9776;
            </button>

            <a href="<%= ctx %>/accountsController"
               class="mb-brand"
               style="text-decoration:none;">

                <span class="mb-logo-badge">MB</span>
                <span class="mb-brand-title">MY BANK</span>
            </a>
        </div>

        <nav class="mb-nav-desktop"
             aria-label="Primary Banking Navigation">

            <a href="<%= ctx %>/accountsController"
               class="mb-nav-btn <%= "accounts".equals(currentPage) ? "active" : "" %>"
               style="text-decoration:none;">
                Accounts
            </a>

            <a href="<%= ctx %>/open-account.jsp"
               class="mb-nav-btn <%= "open-account".equals(currentPage) ? "active" : "" %>"
               style="text-decoration:none;">
                Open Account
            </a>

            <a href="<%= ctx %>/transactionsController"
               class="mb-nav-btn <%= "transactions".equals(currentPage) ? "active" : "" %>"
               style="text-decoration:none;">
                Transact
            </a>

            <a href="<%= ctx %>/ledger.jsp"
               class="mb-nav-btn <%= "ledger".equals(currentPage) ? "active" : "" %>"
               style="text-decoration:none;">
                Transactions
            </a>

            <a href="<%= ctx %>/profile.jsp"
               class="mb-nav-btn <%= "profile".equals(currentPage) ? "active" : "" %>"
               style="text-decoration:none;">
                Profile
            </a>

        </nav>

        <div class="mb-header-controls">

            <form action="<%= ctx %>/BankServlet"
                  method="post"
                  style="margin:0;">

                <input type="hidden" name="action" value="setTheme"/>

                <input type="hidden"
                       name="returnPage"
                       value="<%= "accounts".equals(currentPage) ? "accountsController" : currentPage + ".jsp" %>"/>

                <select id="jspThemeSelect"
                        name="themeMode"
                        onchange="applyJspTheme(this.value)"
                        aria-label="Surface Theme"
                        class="mb-select mb-theme-select">

                    <option value="light"
                        <%= "light".equals(theme) ? "selected" : "" %>>
                        Crisp Light
                    </option>

                    <option value="dark"
                        <%= "dark".equals(theme) ? "selected" : "" %>>
                        Slate Dark
                    </option>

                    <option value="oled"
                        <%= "oled".equals(theme) ? "selected" : "" %>>
                        OLED Pitch
                    </option>

                </select>
            </form>

            <button type="button"
                    onclick="toggleJspDrawer(true)"
                    class="mb-user-pill">

                <span id="jspHeaderAvatar" class="mb-avatar">
                    <%= resolvedInitial %>
                </span>

                <span id="jspHeaderFirstName">
                    <%= safeResolvedName %>
                </span>
            </button>

            <button type="button"
                    onclick="openJspLogoutModal()"
                    class="mb-icon-btn danger"
                    title="Logout"
                    aria-label="Logout">
                &#10162;
            </button>

        </div>
    </div>
</header>

<div id="jspDrawerBackdrop" class="mb-drawer-backdrop">

    <div class="mb-drawer-scrim"
         onclick="toggleJspDrawer(false)"></div>

    <aside class="mb-drawer-panel">

        <div>

            <div style="display:flex; justify-content:space-between; align-items:center; padding-bottom:12px; border-bottom:1px solid var(--border); margin-bottom:16px;">

                <span class="mb-label" style="margin:0;">
                    Account Card
                </span>

                <button type="button"
                        onclick="toggleJspDrawer(false)"
                        class="mb-secondary-btn"
                        style="padding:4px 10px; font-size:12px;">
                    &#10005;
                </button>
            </div>

            <div class="mb-atm-card idle-animate"
                 onmousemove="tiltJspAtmCard(event, this)"
                 onmouseleave="resetJspAtmCard(this)">

                <div style="position:relative; z-index:2; font-size:11px; font-weight:900; letter-spacing:0.09em;">
                    MY BANK &bull; PLATINUM
                </div>

                <div style="position:relative; z-index:2; margin:14px 0;">
                    <div class="mb-emv-chip">
                        <span class="mb-emv-trace-v"></span>
                    </div>
                </div>

                <div id="drawerCustName"
                     style="position:relative; z-index:2; font-weight:800; font-size:14px; text-transform:uppercase;">
                    <%= safeResolvedName %>
                </div>
            </div>

            <div style="margin-top:16px; display:flex; flex-direction:column; gap:4px;">

                <a href="<%= ctx %>/accountsController"
                   class="mb-drawer-nav-item"
                   style="text-decoration:none;">
                    Accounts Overview
                </a>

                <a href="<%= ctx %>/open-account.jsp"
                   class="mb-drawer-nav-item"
                   style="text-decoration:none;">
                    Open Bank Account
                </a>

                <a href="<%= ctx %>/transactionsController"
                   class="mb-drawer-nav-item"
                   style="text-decoration:none;">
                    Fund Operations
                </a>

                <a href="<%= ctx %>/ledger.jsp"
                   class="mb-drawer-nav-item"
                   style="text-decoration:none;">
                    Transactions
                </a>

                <a href="<%= ctx %>/profile.jsp"
                   class="mb-drawer-nav-item"
                   style="text-decoration:none;">
                    Profile &amp; Security
                </a>

            </div>
        </div>

        <form action="<%= ctx %>/BankServlet"
              method="post"
              style="margin:20px 0 0;">

            <input type="hidden" name="action" value="logout"/>

            <button type="submit"
                    class="mb-shimmer-btn"
                    style="width:100%; padding:12px; font-size:12px;">
                Sign Out
            </button>
        </form>

    </aside>
</div>

<div id="jspLogoutModal" class="mb-modal-backdrop">

    <div class="mb-modal-card">

        <h3 style="margin:0 0 8px; font-size:18px; font-weight:900;">
            Sign Out of MY BANK?
        </h3>

        <p class="mb-muted" style="margin:0 0 18px; font-size:12px;">
            Your active balances and vault records remain protected until your next sign-in.
        </p>

        <div style="display:flex; justify-content:flex-end; gap:10px;">

            <button type="button"
                    onclick="closeJspLogoutModal()"
                    class="mb-secondary-btn"
                    style="padding:8px 14px; font-size:12px;">
                Cancel
            </button>

            <form action="<%= ctx %>/logoutController"
                  method="post"
                  style="margin:0;">

                <input type="hidden" name="action" value="logout"/>

                <button type="submit"
                        class="mb-shimmer-btn"
                        style="padding:8px 16px; font-size:12px;">
                    Sign Out
                </button>
            </form>
        </div>
    </div>
</div>

<%
    String errorMsg = (String) session.getAttribute("error_msg");

    if (errorMsg != null) {
        session.removeAttribute("error_msg");
%>

<div style="padding:10px 14px; margin:12px 0; border:1px solid #d9534f; background-color:#fdf2f2; color:#a94442; border-radius:6px;">
    <%= errorMsg %>
</div>

<%
    }
%>

<% if (flashSuccess != null && !flashSuccess.trim().isEmpty()) { %>

    <div class="mb-alert-success">
        <%= flashSuccess.replace("<", "&lt;").replace(">", "&gt;") %>
    </div>

<% } %>

<% if (flashError != null && !flashError.trim().isEmpty()) { %>

    <div class="mb-alert-error">
        <%= flashError.replace("<", "&lt;").replace(">", "&gt;") %>
    </div>

<% } %>
