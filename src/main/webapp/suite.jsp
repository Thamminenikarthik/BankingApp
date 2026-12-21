<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" session="true" %>
<%
    String contextPath = request.getContextPath();
    Object loggedCustomer = session.getAttribute("customer");
    boolean isLoggedIn = (loggedCustomer != null);
    String activePage = (String) request.getAttribute("activePage");
    if (activePage == null || activePage.trim().isEmpty()) {
        activePage = "accounts";
    }
    String themeMode = (String) session.getAttribute("themeMode");
    if (themeMode == null || themeMode.trim().isEmpty()) {
        themeMode = "light";
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>MY BANK &mdash; JSP Personal &amp; Business Banking Suite</title>
  <link rel="stylesheet" href="<%= contextPath %>/assets/css/mybank.css" />
</head>
<body data-theme="<%= themeMode %>">
  <div class="mb-app">
    <div id="mbCoinVaultOverlay" class="mb-coin-overlay" aria-live="polite">
      <div class="mb-coin-stage">
        <div class="mb-gold-coin mb-coin-1">&#8377;</div>
        <div class="mb-gold-coin mb-coin-2">&#8377;</div>
        <div class="mb-gold-coin mb-coin-3">&#8377;</div>
        <div class="mb-vault-slot">
          <span class="mb-vault-slot-bar"></span>
          <svg width="16" height="16" fill="none" stroke="#10b981" stroke-width="2.4" viewBox="0 0 24 24">
            <path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/>
            <polyline points="9 12 11 14 15 10"/>
          </svg>
        </div>
      </div>
      <div style="text-align: center; margin-top: 8px;">
        <div id="mbOverlayTitle" style="font-size: 14px; font-weight: 900; letter-spacing: -0.01em;">Securing Vault Operation...</div>
        <div id="mbOverlaySub" class="mb-muted" style="font-size: 12px; font-weight: 500; margin-top: 4px;">Vault Reserve &amp; Security Verified</div>
      </div>
    </div>

    <header class="mb-header">
      <div class="mb-header-inner">
        <div style="display: flex; align-items: center; gap: 10px; min-width: 0;">
          <button type="button" id="jspDrawerToggleBtn" onclick="toggleJspDrawer(true)" class="mb-icon-btn" style="display: <%= isLoggedIn ? "inline-flex" : "none" %>;" title="Toggle Customer Drawer" aria-label="Toggle Customer Drawer">
            <svg width="16" height="16" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24">
              <line x1="4" y1="12" x2="20" y2="12"/><line x1="4" y1="6" x2="20" y2="6"/><line x1="4" y1="18" x2="20" y2="18"/>
            </svg>
          </button>

          <button type="button" onclick="switchJspPage('accounts')" class="mb-brand">
            <span class="mb-logo-badge">
              <svg viewBox="0 0 40 40" width="22" height="22" fill="none">
                <path d="M7 13V9a2 2 0 0 1 2-2h4M27 7h4a2 2 0 0 1 2 2v4M33 27v4a2 2 0 0 1-2 2h-4M13 33H9a2 2 0 0 1-2-2v-4" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" opacity="0.65"/>
                <path d="M11 26V14l5.5 6.5L22 14v12" stroke="currentColor" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round"/>
                <path d="M25.5 14h3.2a2.3 2.3 0 0 1 0 4.6h-3.2m0 0h3.6a2.3 2.3 0 0 1 0 4.6h-3.6V14Z" stroke="currentColor" stroke-width="2.1" stroke-linecap="round" stroke-linejoin="round"/>
                <circle cx="20" cy="29.5" r="1.4" fill="#fde047"/>
              </svg>
            </span>
            <span>
              <span class="mb-brand-title">MY BANK</span>
            </span>
          </button>
        </div>

        <nav id="jspDesktopNav" class="mb-nav-desktop" style="display: <%= isLoggedIn ? "inline-flex" : "none" %>;" aria-label="Primary Banking Navigation">
          <button type="button" data-nav="accounts" onclick="switchJspPage('accounts')" class="mb-nav-btn active">Accounts</button>
          <button type="button" data-nav="open-account" onclick="switchJspPage('open-account')" class="mb-nav-btn">Open Account</button>
          <button type="button" data-nav="transactions" onclick="switchJspPage('transactions')" class="mb-nav-btn">Transact</button>
          <button type="button" data-nav="ledger" onclick="switchJspPage('ledger')" class="mb-nav-btn">Transactions</button>
          <button type="button" data-nav="profile" onclick="switchJspPage('profile')" class="mb-nav-btn">Profile</button>
        </nav>

        <div class="mb-header-controls">
          <form action="<%= contextPath %>/BankServlet" method="post" style="margin: 0;">
            <input type="hidden" name="action" value="setTheme" />
            <select id="jspThemeSelect" name="themeMode" onchange="applyJspTheme(this.value)" aria-label="Surface Theme" class="mb-select mb-theme-select">
              <option value="light" <%= "light".equals(themeMode) ? "selected" : "" %>>Crisp Light</option>
              <option value="dark" <%= "dark".equals(themeMode) ? "selected" : "" %>>Slate Dark</option>
              <option value="oled" <%= "oled".equals(themeMode) ? "selected" : "" %>>OLED Pitch</option>
            </select>
          </form>

          <button type="button" id="jspUserPillBtn" onclick="toggleJspDrawer(true)" class="mb-user-pill" style="display: <%= isLoggedIn ? "inline-flex" : "none" %>;" title="Open Customer Profile &amp; Menu">
            <span id="jspHeaderAvatar" class="mb-avatar">C</span>
            <span id="jspHeaderFirstName">Customer</span>
            <span id="jspHeaderCustId" class="font-mono mb-accent-text" style="font-size: 10px;"></span>
          </button>

          <button type="button" id="jspLogoutIconBtn" onclick="openJspLogoutModal()" class="mb-icon-btn danger" style="display: <%= isLoggedIn ? "inline-flex" : "none" %>;" title="Logout" aria-label="Logout">
            <svg width="15" height="15" fill="none" stroke="currentColor" stroke-width="2" viewBox="0 0 24 24">
              <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/>
            </svg>
          </button>
        </div>
      </div>

      <div id="jspMobileNav" class="mb-nav-mobile" style="display: <%= isLoggedIn ? "flex" : "none" %>;" aria-label="Mobile Banking Navigation">
        <button type="button" data-nav="accounts" onclick="switchJspPage('accounts')" class="mb-nav-btn active">Accounts</button>
        <button type="button" data-nav="open-account" onclick="switchJspPage('open-account')" class="mb-nav-btn">Open Account</button>
        <button type="button" data-nav="transactions" onclick="switchJspPage('transactions')" class="mb-nav-btn">Transact</button>
        <button type="button" data-nav="ledger" onclick="switchJspPage('ledger')" class="mb-nav-btn">Transactions</button>
        <button type="button" data-nav="profile" onclick="switchJspPage('profile')" class="mb-nav-btn">Profile</button>
      </div>
    </header>

    <div id="jspDrawerBackdrop" class="mb-drawer-backdrop">
      <div class="mb-drawer-scrim" onclick="toggleJspDrawer(false)"></div>
      <aside class="mb-drawer-panel">
        <div>
          <div style="display: flex; justify-content: space-between; align-items: center; padding-bottom: 12px; border-bottom: 1px solid var(--border); margin-bottom: 16px;">
            <span class="mb-label" style="margin: 0;">Account Card</span>
            <button type="button" onclick="toggleJspDrawer(false)" class="mb-secondary-btn" style="padding: 4px 10px; font-size: 12px;">&#10005;</button>
          </div>

          <div class="mb-atm-card idle-animate" onmousemove="tiltJspAtmCard(event, this)" onmouseleave="resetJspAtmCard(this)">
            <div style="position: relative; z-index: 2; transform: translateZ(16px); display: flex; justify-content: space-between; align-items: center; margin-bottom: 14px;">
              <span style="font-size: 11px; font-weight: 900; letter-spacing: 0.09em; text-transform: uppercase;">MY BANK &bull; PLATINUM</span>
              <span id="drawerAccRatio" class="font-mono" style="font-size: 10px; padding: 2px 8px; border-radius: 6px; background: rgba(255,255,255,0.14); border: 1px solid rgba(255,255,255,0.14);">0/2 ACTIVE</span>
            </div>
            <div style="position: relative; z-index: 2; transform: translateZ(24px); display: flex; justify-content: space-between; align-items: center; margin-bottom: 14px;">
              <div class="mb-emv-chip" aria-hidden="true">
                <span class="mb-emv-trace-v"></span>
              </div>
              <span id="drawerCardLast4" class="font-mono" style="font-size: 11px; letter-spacing: 0.14em; color: #e2e8f0;">&bull;&bull;&bull;&bull; &bull;&bull;&bull;&bull; &bull;&bull;&bull;&bull;</span>
            </div>
            <div style="position: relative; z-index: 2; transform: translateZ(14px);">
              <div id="drawerCustName" style="font-weight: 800; font-size: 14px; letter-spacing: 0.03em; text-transform: uppercase; margin-top: 2px;">Customer</div>
              <div id="drawerCustIdLine" class="font-mono" style="font-size: 10px; color: #cbd5e1; margin-top: 3px;"></div>
            </div>
          </div>

          <div style="margin-top: 16px;">
            <div class="mb-label" style="margin-bottom: 8px; padding-left: 4px;">Quick Actions</div>
            <nav style="display: flex; flex-direction: column; gap: 4px;" aria-label="Customer Profile Drawer Menu">
              <button type="button" data-drawer-nav="accounts" onclick="toggleJspDrawer(false); switchJspPage('accounts');" class="mb-drawer-nav-item active">
                <span>Accounts Overview</span>
                <span class="mb-muted">&rarr;</span>
              </button>
              <button type="button" data-drawer-nav="open-account" onclick="toggleJspDrawer(false); switchJspPage('open-account');" class="mb-drawer-nav-item">
                <span>Open Bank Account</span>
                <span class="mb-muted">&rarr;</span>
              </button>
              <button type="button" data-drawer-nav="transactions" onclick="toggleJspDrawer(false); switchJspPage('transactions');" class="mb-drawer-nav-item">
                <span>Fund Operations</span>
                <span class="mb-muted">&rarr;</span>
              </button>
              <button type="button" data-drawer-nav="ledger" onclick="toggleJspDrawer(false); switchJspPage('ledger');" class="mb-drawer-nav-item">
                <span>Transactions</span>
                <span class="mb-muted">&rarr;</span>
              </button>
              <button type="button" data-drawer-nav="profile" onclick="toggleJspDrawer(false); switchJspPage('profile');" class="mb-drawer-nav-item">
                <span>Profile &amp; Security</span>
                <span class="mb-muted">&rarr;</span>
              </button>
              <button type="button" onclick="toggleJspDrawer(false); switchJspPage('profile'); openJspModal('jspPwdModal');" class="mb-drawer-nav-item">
                <span>Change Password</span>
                <span class="mb-accent-text">&rarr;</span>
              </button>
              <button type="button" onclick="toggleJspDrawer(false); switchJspPage('profile'); openJspPinModal();" class="mb-drawer-nav-item">
                <span>Change Account PIN</span>
                <span class="mb-accent-text">&rarr;</span>
              </button>
              <button type="button" onclick="toggleJspDrawer(false); switchJspPage('profile'); openJspModal('jspPrefModal');" class="mb-drawer-nav-item">
                <span>Preferences &amp; Limits</span>
                <span class="mb-muted">&rarr;</span>
              </button>
            </nav>
          </div>
        </div>

        <form action="<%= contextPath %>/BankServlet" method="post" style="margin: 20px 0 0;">
          <input type="hidden" name="action" value="logout" />
          <button type="submit" class="mb-shimmer-btn" style="width: 100%; padding: 12px; font-size: 12px; text-transform: uppercase; letter-spacing: 0.05em;">
            Sign Out
          </button>
        </form>
      </aside>
    </div>

    <div id="jspLogoutModal" class="mb-modal-backdrop">
      <div class="mb-modal-card">
        <h3 style="margin: 0 0 8px; font-size: 18px; font-weight: 900;">Sign Out of MY BANK?</h3>
        <p class="mb-muted" style="margin: 0 0 18px; font-size: 12px; line-height: 1.55;">
          Your active balances and vault records remain protected until your next sign-in.
        </p>
        <div style="display: flex; justify-content: flex-end; gap: 10px;">
          <button type="button" onclick="closeJspLogoutModal()" class="mb-secondary-btn" style="padding: 8px 14px; font-size: 12px;">Cancel</button>
          <form action="<%= contextPath %>/BankServlet" method="post" style="margin: 0;">
            <input type="hidden" name="action" value="logout" />
            <button type="submit" class="mb-shimmer-btn" style="padding: 8px 16px; font-size: 12px;">Sign Out</button>
          </form>
        </div>
      </div>
    </div>

    <div id="jspReceiptModal" class="mb-modal-backdrop">
      <div class="mb-modal-card">
        <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 14px;">
          <h3 style="margin: 0; font-size: 17px; font-weight: 900;">Transaction Receipt</h3>
          <button type="button" onclick="closeJspModal('jspReceiptModal')" class="mb-secondary-btn" style="padding: 4px 10px; font-size: 12px;">&#10005;</button>
        </div>
        <div id="jspReceiptBody" class="mb-subtle-box" style="padding: 14px; font-size: 12px; margin-bottom: 16px;"></div>
        <div style="display: flex; justify-content: flex-end;">
          <button type="button" onclick="closeJspModal('jspReceiptModal')" class="mb-shimmer-btn" style="padding: 9px 18px; font-size: 12px;">Done</button>
        </div>
      </div>
    </div>

    <main class="mb-main">
      <div id="jspFeedbackBanner">
        <%
          String flashSuccess = (String) request.getAttribute("success");
          String flashError = (String) request.getAttribute("error");
          if (flashSuccess != null && !flashSuccess.trim().isEmpty()) {
            String safeSuccess = flashSuccess.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
        %>
          <div class="mb-alert-success"><%= safeSuccess %></div>
        <%
          }
          if (flashError != null && !flashError.trim().isEmpty()) {
            String safeError = flashError.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
        %>
          <div class="mb-alert-error"><%= safeError %></div>
        <%
          }
        %>
      </div>

      <section id="view-auth" style="display: <%= isLoggedIn ? "none" : "block" %>;">
        <div style="display: flex; justify-content: center; margin-bottom: 20px;">
          <div class="mb-subtle-box" style="display: inline-flex; padding: 4px; border-radius: 16px;">
            <button type="button" id="tabLoginBtn" onclick="switchAuthTab('login')" class="mb-nav-btn active">Sign In</button>
            <button type="button" id="tabRegisterBtn" onclick="switchAuthTab('register')" class="mb-nav-btn">Register</button>
          </div>
        </div>

        <div class="mb-card" style="max-width: 440px; margin: 0 auto; padding: 28px;">
          <form id="jspLoginForm" action="<%= contextPath %>/BankServlet" method="post" style="display: block;">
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

            <button type="submit" class="mb-shimmer-btn" style="width: 100%; padding: 13px; font-size: 12px; letter-spacing: 0.03em;">
              Sign In
            </button>
          </form>

          <form id="jspRegisterForm" action="<%= contextPath %>/BankServlet" method="post" style="display: none;">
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

            <button type="submit" class="mb-shimmer-btn" style="width: 100%; padding: 13px; font-size: 12px; letter-spacing: 0.03em;">
              Register
            </button>
          </form>
        </div>
      </section>

      <section id="view-portal" data-active-page="<%= activePage %>" style="display: <%= isLoggedIn ? "block" : "none" %>;">
        <div id="page-accounts" style="display: none;">
          <div class="mb-card" style="padding: 20px; margin-bottom: 20px; display: flex; flex-wrap: wrap; align-items: center; justify-content: space-between; gap: 12px;">
            <div>
              <h1 id="jspWelcomeHeading" style="margin: 0; font-size: 20px; font-weight: 900;">Accounts Overview</h1>
              <p id="jspActiveCountLabel" class="mb-muted" style="margin: 4px 0 0; font-size: 12px;">PIN required to view balance</p>
            </div>
            <div style="display: flex; flex-wrap: wrap; gap: 10px;">
              <button type="button" onclick="openBalanceInquiryModal()" class="mb-secondary-btn" style="padding: 9px 14px; font-size: 12px;">Balance Inquiry</button>
              <button type="button" id="jspOpenAccHeaderBtn" onclick="switchJspPage('open-account')" class="mb-shimmer-btn" style="padding: 9px 16px; font-size: 12px;">+ Open Account</button>
            </div>
          </div>

          <div id="jspAccountsGrid" class="mb-grid-2" style="margin-bottom: 20px;"></div>

          <div class="mb-card" style="padding: 20px;">
            <div style="display: flex; flex-wrap: wrap; justify-content: space-between; align-items: center; gap: 10px; margin-bottom: 14px;">
              <div>
                <h2 style="margin: 0; font-size: 16px; font-weight: 900;">Saved Beneficiaries</h2>
                <p class="mb-muted" style="margin: 2px 0 0; font-size: 12px;">One-tap fill into Fund Operations transfers</p>
              </div>
              <form action="<%= contextPath %>/BankServlet" method="post" style="display: flex; flex-wrap: wrap; gap: 8px; margin: 0;">
                <input type="hidden" name="action" value="addBeneficiary" />
                <input type="text" id="jspBenName" name="beneficiary_name" required placeholder="Recipient Name" class="mb-input" style="width: 150px; padding: 8px 12px; font-size: 12px; margin-bottom: 0;" />
                <input type="text" id="jspBenAcc" name="beneficiary_account" required placeholder="Account Number" class="mb-input font-mono" style="width: 155px; padding: 8px 12px; font-size: 12px; margin-bottom: 0;" />
                <button type="submit" class="mb-secondary-btn" style="padding: 8px 13px; font-size: 12px;">+ Add</button>
              </form>
            </div>
            <div id="jspBeneficiariesList" class="mb-grid-3" style="gap: 12px;"></div>
          </div>
        </div>

        <div id="page-open-account" style="display: none;">
          <div class="mb-card" style="max-width: 580px; margin: 0 auto; padding: 28px;">
            <form action="<%= contextPath %>/BankServlet" method="post">
              <input type="hidden" name="action" value="createAccount" />
              <h2 style="margin: 0 0 6px; font-size: 22px; font-weight: 900;">Open a New Account</h2>
              <p class="mb-muted" style="margin: 0 0 18px; font-size: 12px;">PAN KYC, initial deposit, and per-account Transaction PIN.</p>

              <div class="mb-field">
                <label class="mb-label" for="jspNewAccType">1. Account Type (Max 1 Savings, 1 Current)</label>
                <select id="jspNewAccType" name="account_type" class="mb-input">
                  <option value="SAVINGS">SAVINGS ACCOUNT (Min Opening Deposit &#8377;1,000)</option>
                  <option value="CURRENT">CURRENT ACCOUNT (Min Opening Deposit &#8377;5,000)</option>
                </select>
              </div>

              <div class="mb-grid-2" style="gap: 12px;">
                <div class="mb-field">
                  <label class="mb-label" for="jspNewPan">2. PAN Card Number</label>
                  <input type="text" id="jspNewPan" name="pan_number" maxlength="10" pattern="[A-Za-z]{5}[0-9]{4}[A-Za-z]{1}" required placeholder="ABCDE1234F" class="mb-input font-mono" style="text-transform: uppercase;" />
                </div>
                <div class="mb-field">
                  <label class="mb-label" for="jspNewDeposit">3. Initial Deposit (&#8377;)</label>
                  <input type="text" id="jspNewDeposit" name="initial_deposit" inputmode="decimal" pattern="^\d+(\.\d{1,2})?$" required placeholder="5000.00" class="mb-input font-mono" />
                </div>
              </div>

              <div class="mb-subtle-box" style="padding: 14px; margin-bottom: 16px;">
                <div style="font-size: 12px; font-weight: 800; margin-bottom: 10px;">4. Create Account Transaction PIN (4&ndash;6 Digits)</div>
                <div class="mb-grid-2" style="gap: 12px;">
                  <input type="password" id="jspNewPin" name="transaction_pin" maxlength="6" pattern="\d{4,6}" required placeholder="Create PIN" class="mb-input font-mono" style="margin-bottom: 0;" />
                  <input type="password" id="jspNewConfirmPin" name="confirm_pin" maxlength="6" pattern="\d{4,6}" required placeholder="Confirm PIN" class="mb-input font-mono" style="margin-bottom: 0;" />
                </div>
              </div>

              <div style="display: flex; justify-content: flex-end; gap: 10px;">
                <button type="button" onclick="switchJspPage('accounts')" class="mb-secondary-btn" style="padding: 11px 16px; font-size: 12px;">Cancel</button>
                <button type="submit" class="mb-shimmer-btn" style="padding: 11px 20px; font-size: 12px;">Open Account</button>
              </div>
            </form>
          </div>
        </div>

        <div id="page-transactions" style="display: none;">
          <div class="mb-card" style="max-width: 580px; margin: 0 auto; padding: 28px;">
            <form action="<%= contextPath %>/BankServlet" method="post">
              <input type="hidden" name="action" value="fundOperation" />
              <input type="hidden" id="jspTransferModeInput" name="transfer_mode" value="ACCOUNT" />
              <h2 style="margin: 0 0 6px; font-size: 22px; font-weight: 900;">Fund Operations</h2>
              <p class="mb-muted" style="margin: 0 0 18px; font-size: 12px;">Deposit, withdraw, or transfer with source account PIN.</p>

              <div class="mb-field">
                <label class="mb-label" for="jspTxSourceAccount">Source Account</label>
                <select id="jspTxSourceAccount" name="source_account" class="mb-input"></select>
              </div>

              <div class="mb-grid-2" style="gap: 12px;">
                <div class="mb-field">
                  <label class="mb-label" for="jspTxType">Operation Type</label>
                  <select id="jspTxType" name="tx_type" onchange="toggleJspTransferFields(this.value)" class="mb-input">
                    <option value="DEPOSIT">DEPOSIT (Credit)</option>
                    <option value="WITHDRAWAL">WITHDRAWAL (Debit)</option>
                    <option value="TRANSFER">TRANSFER (Debit &amp; Credit)</option>
                  </select>
                </div>

                <div class="mb-field">
                  <label class="mb-label" for="jspTxAmount">Amount (&#8377;)</label>
                  <input type="text" id="jspTxAmount" name="amount" inputmode="decimal" pattern="^\d+(\.\d{1,2})?$" required placeholder="1000.00" class="mb-input font-mono" />
                </div>
              </div>

              <div id="jspTransferFields" class="mb-subtle-box" style="display: none; padding: 14px; margin-bottom: 14px;">
                <div style="display: flex; flex-wrap: wrap; justify-content: space-between; align-items: center; gap: 8px; margin-bottom: 10px;">
                  <div style="font-size: 12px; font-weight: 800;">Beneficiary Destination Details</div>
                  <div style="display: inline-flex; gap: 6px;">
                    <button type="button" id="jspModeAccBtn" onclick="setJspTransferMode('ACCOUNT')" class="mb-shimmer-btn" style="padding: 5px 10px; font-size: 11px;">By Account No.</button>
                    <button type="button" id="jspModeMobBtn" onclick="setJspTransferMode('MOBILE')" class="mb-secondary-btn" style="padding: 5px 10px; font-size: 11px;">By Mobile No.</button>
                  </div>
                </div>

                <div id="jspTransferByAccountBox" class="mb-grid-2" style="gap: 12px;">
                  <div>
                    <label class="mb-label" for="jspTargetType">Target Type</label>
                    <select id="jspTargetType" name="target_type" class="mb-input" style="margin-bottom: 0;">
                      <option value="SAVINGS">SAVINGS</option>
                      <option value="CURRENT">CURRENT</option>
                    </select>
                  </div>
                  <div>
                    <label class="mb-label" for="jspTargetNumber">Target Account Number</label>
                    <input type="text" id="jspTargetNumber" name="target_account" placeholder="MB-5002-3190" class="mb-input font-mono" style="margin-bottom: 0;" />
                  </div>
                </div>

                <div id="jspTransferByMobileBox" style="display: none;">
                  <label class="mb-label" for="jspTargetMobile">Recipient 10-Digit Mobile Number</label>
                  <input type="tel" id="jspTargetMobile" name="target_mobile" maxlength="10" pattern="[6-9][0-9]{9}" oninput="lookupJspMobileRecipient(this.value)" placeholder="9876543210" class="mb-input font-mono" style="margin-bottom: 6px;" />
                  <div id="jspMobileLookupHint" class="mb-muted" style="font-size: 11px;">Enter a 10-digit mobile number to transfer to a recipient on the server.</div>
                </div>
              </div>

              <div class="mb-field">
                <label class="mb-label" for="jspTxDesc">Description / Reference Note</label>
                <input type="text" id="jspTxDesc" name="description" class="mb-input" />
              </div>

              <div class="mb-field">
                <label class="mb-label" for="jspTxPin">Source Account Transaction PIN</label>
                <input type="password" id="jspTxPin" name="pin" maxlength="6" pattern="\d{4,6}" required placeholder="Enter source account PIN" class="mb-input font-mono" />
              </div>

              <button type="submit" class="mb-shimmer-btn" style="width: 100%; padding: 13px; font-size: 12px;">
                Execute Transaction
              </button>
            </form>
          </div>
        </div>

        <div id="page-ledger" style="display: none;">
          <div class="mb-card" style="padding: 22px;">
            <div style="display: flex; flex-wrap: wrap; justify-content: space-between; align-items: center; gap: 10px; margin-bottom: 14px;">
              <div>
                <h2 style="margin: 0; font-size: 20px; font-weight: 900;">Transactions</h2>
                <p class="mb-muted" style="margin: 2px 0 0; font-size: 12px;">Click any row to view its receipt</p>
              </div>
              <span id="jspLedgerCountBadge" class="mb-subtle-box font-mono mb-muted" style="padding: 6px 12px; font-size: 11px; font-weight: 700;">0 Record(s)</span>
            </div>

            <form action="<%= contextPath %>/BankServlet" method="get" class="mb-grid-4" style="padding-top: 14px; border-top: 1px solid var(--border); margin-bottom: 16px;">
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
        </div>

        <div id="page-profile" style="display: none;">
          <div class="mb-card" style="padding: 22px; margin-bottom: 18px;">
            <div style="display: flex; flex-wrap: wrap; justify-content: space-between; align-items: center; gap: 12px; padding-bottom: 14px; border-bottom: 1px solid var(--border); margin-bottom: 16px;">
              <div>
                <h1 id="jspProfileName" style="margin: 0; font-size: 18px; font-weight: 900;">Customer Profile</h1>
                <p id="jspProfileIdLine" class="mb-muted" style="margin: 2px 0 0; font-size: 12px;"></p>
              </div>
              <span class="mb-badge-credit">KYC Active</span>
            </div>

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
            <div class="mb-card" style="padding: 20px; display: flex; flex-direction: column; justify-content: space-between; gap: 14px;">
              <div>
                <h3 style="margin: 0 0 6px; font-size: 14px; font-weight: 900;">Login Password</h3>
                <p class="mb-muted" style="margin: 0; font-size: 12px; line-height: 1.5;">Verify your current password to set an 8+ character password with 1 capital &amp; 1 special character.</p>
              </div>
              <button type="button" onclick="openJspProfileModal('jspPwdModal')" class="mb-secondary-btn" style="padding: 10px 12px; font-size: 12px;">Change Password &rarr;</button>
            </div>

            <div class="mb-card" style="padding: 20px; display: flex; flex-direction: column; justify-content: space-between; gap: 14px;">
              <div>
                <h3 style="margin: 0 0 6px; font-size: 14px; font-weight: 900;">Account Transaction PIN</h3>
                <p class="mb-muted" style="margin: 0; font-size: 12px; line-height: 1.5;">Select a specific Savings or Current account to update its 4&ndash;6 digit Transaction PIN.</p>
              </div>
              <button type="button" onclick="openJspPinModal()" class="mb-secondary-btn" style="padding: 10px 12px; font-size: 12px;">Change Account PIN &rarr;</button>
            </div>

            <div class="mb-card" style="padding: 20px; display: flex; flex-direction: column; justify-content: space-between; gap: 14px;">
              <div>
                <h3 style="margin: 0 0 6px; font-size: 14px; font-weight: 900;">Preferences &amp; Limits</h3>
                <p class="mb-muted" style="margin: 0; font-size: 12px; line-height: 1.5;">Configure transaction alerts and daily transfer limit preferences.</p>
              </div>
              <button type="button" onclick="openJspProfileModal('jspPrefModal')" class="mb-secondary-btn" style="padding: 10px 12px; font-size: 12px;">Configure Settings &rarr;</button>
            </div>
          </div>
        </div>
      </section>
    </main>

    <div id="jspBalanceModal" class="mb-modal-backdrop">
      <div class="mb-modal-card">
        <form action="<%= contextPath %>/BankServlet" method="post">
          <input type="hidden" name="action" value="verifyBalancePin" />
          <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 14px;">
            <h3 style="margin: 0; font-size: 16px; font-weight: 900;">Check Account Balance</h3>
            <button type="button" onclick="closeJspModal('jspBalanceModal')" class="mb-secondary-btn" style="padding: 4px 10px; font-size: 12px;">&#10005;</button>
          </div>
          <div class="mb-field">
            <label class="mb-label" for="jspBalanceAccSelect">Select Account</label>
            <select id="jspBalanceAccSelect" name="account_id" class="mb-input"></select>
          </div>
          <div class="mb-field">
            <label class="mb-label" for="jspBalancePinInput">Transaction PIN</label>
            <input type="password" id="jspBalancePinInput" name="pin" maxlength="6" pattern="\d{4,6}" required placeholder="Enter account PIN" class="mb-input font-mono" />
          </div>
          <div style="display: flex; justify-content: flex-end; gap: 10px;">
            <button type="button" onclick="closeJspModal('jspBalanceModal')" class="mb-secondary-btn" style="padding: 9px 14px; font-size: 12px;">Cancel</button>
            <button type="submit" class="mb-shimmer-btn" style="padding: 9px 16px; font-size: 12px;">Unlock Balance</button>
          </div>
        </form>
      </div>
    </div>

    <div id="jspPwdModal" class="mb-modal-backdrop">
      <div class="mb-modal-card">
        <form action="<%= contextPath %>/BankServlet" method="post">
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
        <form action="<%= contextPath %>/BankServlet" method="post">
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
        <form action="<%= contextPath %>/BankServlet" method="post">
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

  <script src="<%= contextPath %>/assets/js/mybank.js"></script>
</body>
</html>