
(function () {
  "use strict";

  var currentTransferMode = "ACCOUNT";

  function getEl(id) {
    return document.getElementById(id);
  }

  function applyTheme(mode) {
    var allowed = ["light", "dark", "oled"];
    var theme = "light";
    for (var i = 0; i < allowed.length; i++) {
      if (allowed[i] === mode) {
        theme = mode;
        break;
      }
    }
    document.body.setAttribute("data-theme", theme);

    var select = getEl("jspThemeSelect");
    if (select && select.value !== theme) {
      select.value = theme;
    }

    try {
      localStorage.setItem("mybank_ui_theme", theme);
    } catch (e) {
      // Ignore storage restrictions.
    }
  }

  function initTheme() {
    var bodyTheme = document.body.getAttribute("data-theme");
    if (bodyTheme && bodyTheme !== "light") {
      applyTheme(bodyTheme);
      return;
    }
    var saved = "light";
    try {
      saved = localStorage.getItem("mybank_ui_theme") || "light";
    } catch (e) {
      saved = "light";
    }
    applyTheme(saved);
  }

  function getAppBase() {
    var appRoot = document.body.getAttribute("data-context-path");
    return appRoot != null ? appRoot : "";
  }

  function pageToUrl(page) {
    var base = getAppBase();
    var map = {
      "login": base + "/login.jsp",
      "register": base + "/register.jsp",
      "accounts": base + "/accountsController",
      "open-account": base + "/open-account.jsp",
      "transactions": base + "/transactions.jsp",
      "ledger": base + "/ledger.jsp",
      "profile": base + "/profile.jsp"
    };
    return map[page] || (base + "/accountsController");
  }

  function showVaultOverlay(title, sub) {
    var overlay = getEl("mbCoinVaultOverlay");
    if (!overlay) return;

    var titleEl = getEl("mbOverlayTitle");
    var subEl = getEl("mbOverlaySub");
    if (titleEl && title) titleEl.textContent = title;
    if (subEl && sub) subEl.textContent = sub;

    overlay.classList.add("active");
  }

  function hideVaultOverlay() {
    var overlay = getEl("mbCoinVaultOverlay");
    if (overlay) {
      overlay.classList.remove("active");
    }
  }

  window.applyJspTheme = function (mode) {
    applyTheme(mode);
  };

  window.switchAuthTab = function (tab) {
    window.location.href = tab === "register" ? pageToUrl("register") : pageToUrl("login");
  };

  window.switchJspPage = function (page) {
    window.location.href = pageToUrl(page);
  };

  window.toggleJspDrawer = function (open) {
    var drawer = getEl("jspDrawerBackdrop");
    if (drawer) {
      drawer.classList.toggle("open", Boolean(open));
    }
  };

  window.openJspModal = function (id) {
    var modal = getEl(id);
    if (modal) {
      modal.classList.add("open");
    }
  };

  window.openJspProfileModal = window.openJspModal;

  window.closeJspModal = function (id) {
    var modal = getEl(id);
    if (modal) {
      modal.classList.remove("open");
    }
  };

  window.openJspLogoutModal = function () {
    window.openJspModal("jspLogoutModal");
  };

  window.closeJspLogoutModal = function () {
    window.closeJspModal("jspLogoutModal");
  };

  window.openBalanceInquiryModal = function (accountId) {
    var select = getEl("jspBalanceAccSelect");
	
   /* if (select && accountId) {
      select.value = String(accountId);
    }
    var pinInput = getEl("jspBalancePinInput");
    if (pinInput) {
      pinInput.value = "";
    }
    window.openJspModal("jspBalanceModal");*/
	
  };

  window.openJspPinModal = function (accountId) {
    var select = getEl("jspPinAccSelect");
    if (select && accountId) {
      select.value = String(accountId);
    }
    window.openJspModal("jspPinModal");
  };

  window.jumpToAccountLedger = function (accountId) {
    var url = pageToUrl("ledger");
    if (accountId) {
      url += "?accountId=" + encodeURIComponent(String(accountId));
    }
    window.location.href = url;
  };

  window.jumpToAccountTransact = function (accountNumber) {
    var url = pageToUrl("transactions");
    if (accountNumber) {
      url += "?sourceAccount=" + encodeURIComponent(String(accountNumber));
    }
    window.location.href = url;
  };

  window.useJspBeneficiary = function (accountNumber) {
    var url = pageToUrl("transactions") + "?txType=TRANSFER";
    if (accountNumber) {
      url += "&targetAccount=" + encodeURIComponent(String(accountNumber));
    }
    window.location.href = url;
  };

  window.toggleJspTransferFields = function (txType) {
    var box = getEl("jspTransferFields");
    if (box) {
      box.style.display = txType === "TRANSFER" ? "block" : "none";
    }
    if (txType === "TRANSFER") {
      window.setJspTransferMode(currentTransferMode);
    }
  };

  window.setJspTransferMode = function (mode) {
    currentTransferMode = mode === "MOBILE" ? "MOBILE" : "ACCOUNT";
    var isMobile = currentTransferMode === "MOBILE";

    var modeInput = getEl("jspTransferModeInput");
    var accBox = getEl("jspTransferByAccountBox");
    var mobBox = getEl("jspTransferByMobileBox");
    var accBtn = getEl("jspModeAccBtn");
    var mobBtn = getEl("jspModeMobBtn");
    var targetAcc = getEl("jspTargetNumber");
    var targetMob = getEl("jspTargetMobile");

    if (modeInput) modeInput.value = currentTransferMode;
    if (accBox) accBox.style.display = isMobile ? "none" : "grid";
    if (mobBox) mobBox.style.display = isMobile ? "block" : "none";
    if (accBtn) accBtn.className = isMobile ? "mb-secondary-btn" : "mb-shimmer-btn";
    if (mobBtn) mobBtn.className = isMobile ? "mb-shimmer-btn" : "mb-secondary-btn";

    if (targetAcc) targetAcc.required = !isMobile;
    if (targetMob) targetMob.required = isMobile;
  };

  window.lookupJspMobileRecipient = function (rawMobile) {
    var hint = getEl("jspMobileLookupHint");
    var mobInput = getEl("jspTargetMobile");
    if (!hint) return;

    var clean = String(rawMobile || "").replace(/\D/g, "").slice(0, 10);
    if (mobInput && mobInput.value !== clean) {
      mobInput.value = clean;
    }

    if (clean.length === 0) {
      hint.style.color = "var(--muted)";
      hint.textContent = "Enter a 10-digit mobile number to transfer to a recipient on the server.";
      return;
    }
    if (clean.length < 10) {
      hint.style.color = "var(--muted)";
      hint.textContent = "Enter remaining " + (10 - clean.length) + " digit(s) of the 10-digit mobile number.";
      return;
    }
    if (!/^[6-9]\d{9}$/.test(clean)) {
      hint.style.color = "#f43f5e";
      hint.textContent = "Invalid mobile number format. Must be 10 digits starting with 6–9.";
      return;
    }
    hint.style.color = "#10b981";
    hint.textContent = "Ready to transfer to +91 " + clean + " (verified & settled by BankServlet).";
  };

  window.toggleCustomNInput = function (val) {
    var inp = getEl("jspFilterCustomN");
    if (inp) {
      inp.style.display = val === "CUSTOM" ? "inline-block" : "none";
    }
  };

  window.tiltJspAtmCard = function (e, card) {
    if (!e || !card) return;
    var r = card.getBoundingClientRect();
    if (!r.width || !r.height) return;

    var x = Math.max(0, Math.min(1, (e.clientX - r.left) / r.width));
    var y = Math.max(0, Math.min(1, (e.clientY - r.top) / r.height));
    var tiltX = (0.5 - y) * 18;
    var tiltY = (x - 0.5) * 22;

    card.classList.remove("idle-animate");
    card.style.setProperty("--glare-x", (x * 100).toFixed(1) + "%");
    card.style.setProperty("--glare-y", (y * 100).toFixed(1) + "%");
    card.style.transform =
      "perspective(900px) rotateX(" +
      tiltX.toFixed(1) +
      "deg) rotateY(" +
      tiltY.toFixed(1) +
      "deg) scale3d(1.03, 1.03, 1.03)";
  };

  window.resetJspAtmCard = function (card) {
    if (!card) return;
    card.style.transform = "";
    card.style.setProperty("--glare-x", "24%");
    card.style.setProperty("--glare-y", "18%");
    card.classList.add("idle-animate");
  };

  function initOpenAccountValidation() {
    var form = getEl("openAccountForm");
    var accTypeSelect = getEl("jspNewAccType");
    var depositInput = getEl("jspNewDeposit");
    var pinInput = getEl("jspNewPin");
    var confirmPinInput = getEl("jspNewConfirmPin");
    var depositHint = getEl("jspDepositHint");
    var pinHint = getEl("jspPinHint");

    if (!form || !accTypeSelect || !depositInput || !pinInput || !confirmPinInput) {
      return;
    }

    function getMinDeposit() {
      return accTypeSelect.value === "CURRENT" ? 5000 : 1000;
    }

    function formatRupees(amount) {
      return "₹" + Number(amount).toLocaleString("en-IN", {
        minimumFractionDigits: 2,
        maximumFractionDigits: 2
      });
    }

    function validateDeposit(showError) {
      var minAmt = getMinDeposit();
      var rawVal = depositInput.value.trim();

      if (!rawVal) {
        depositInput.setCustomValidity("Please enter an opening deposit of at least " + formatRupees(minAmt) + ".");
        if (depositHint) {
          depositHint.textContent = "Minimum opening deposit: " + formatRupees(minAmt);
          depositHint.style.color = showError ? "#f43f5e" : "var(--muted)";
        }
        return false;
      }

      if (!/^\d+(\.\d{1,2})?$/.test(rawVal)) {
        var formatMsg = "Enter a valid deposit amount with up to 2 decimal places.";
        depositInput.setCustomValidity(formatMsg);
        if (depositHint) {
          depositHint.textContent = formatMsg;
          depositHint.style.color = "#f43f5e";
        }
        return false;
      }

      var numericAmt = parseFloat(rawVal);
      if (isNaN(numericAmt) || numericAmt < minAmt) {
        var minMsg = "Minimum opening deposit for " + accTypeSelect.value + " is " + formatRupees(minAmt) + ".";
        depositInput.setCustomValidity(minMsg);
        if (depositHint) {
          depositHint.textContent = minMsg;
          depositHint.style.color = "#f43f5e";
        }
        return false;
      }

      depositInput.setCustomValidity("");
      if (depositHint) {
        depositHint.textContent = "Valid opening deposit (Min required: " + formatRupees(minAmt) + ").";
        depositHint.style.color = "#10b981";
      }
      return true;
    }

    function validatePins(showError) {
      var pin = pinInput.value;
      var confirmPin = confirmPinInput.value;

      if (!/^\d{4,6}$/.test(pin)) {
        var pinMsg = "Transaction PIN must be 4 to 6 digits.";
        pinInput.setCustomValidity(pinMsg);
        confirmPinInput.setCustomValidity("");
        if (pinHint) {
          pinHint.textContent = pinMsg;
          pinHint.style.color = (pin.length > 0 || showError) ? "#f43f5e" : "var(--muted)";
        }
        return false;
      }

      pinInput.setCustomValidity("");

      if (!confirmPin) {
        confirmPinInput.setCustomValidity("Please re-enter your PIN to confirm.");
        if (pinHint) {
          pinHint.textContent = "Re-enter the exact same PIN in Confirm PIN.";
          pinHint.style.color = showError ? "#f43f5e" : "var(--muted)";
        }
        return false;
      }

      if (pin !== confirmPin) {
        var mismatchMsg = "Confirm PIN does not match. Please enter the exact same PIN.";
        confirmPinInput.setCustomValidity(mismatchMsg);
        if (pinHint) {
          pinHint.textContent = mismatchMsg;
          pinHint.style.color = "#f43f5e";
        }
        return false;
      }

      confirmPinInput.setCustomValidity("");
      if (pinHint) {
        pinHint.textContent = "PINs match.";
        pinHint.style.color = "#10b981";
      }
      return true;
    }

    accTypeSelect.addEventListener("change", function () {
      validateDeposit(depositInput.value.trim().length > 0);
    });

    depositInput.addEventListener("input", function () {
      validateDeposit(true);
    });

    pinInput.addEventListener("input", function () {
      validatePins(confirmPinInput.value.length > 0);
    });

    confirmPinInput.addEventListener("input", function () {
      validatePins(true);
    });

    form.addEventListener("submit", function (event) {
      var depositOk = validateDeposit(true);
      var pinOk = validatePins(true);

      if (!depositOk || !pinOk) {
        event.preventDefault();
        hideVaultOverlay();
        if (!depositOk) {
          depositInput.focus();
          depositInput.reportValidity();
        } else if (!/^\d{4,6}$/.test(pinInput.value)) {
          pinInput.focus();
          pinInput.reportValidity();
        } else {
          confirmPinInput.focus();
          confirmPinInput.reportValidity();
        }
      }
    });

    validateDeposit(false);
  }

  function initQueryPrefill() {
    var params = new URLSearchParams(window.location.search || "");
    var txType = params.get("txType");
    var sourceAccount = params.get("sourceAccount");
    var targetAccount = params.get("targetAccount");
    var accountId = params.get("accountId");

    var srcSelect = getEl("jspTxSourceAccount");
    if (srcSelect && sourceAccount) {
      srcSelect.value = sourceAccount;
    }

    var typeSelect = getEl("jspTxType");
    if (typeSelect && txType) {
      typeSelect.value = txType;
      window.toggleJspTransferFields(txType);
    }

    var targetInput = getEl("jspTargetNumber");
    if (targetInput && targetAccount) {
      window.setJspTransferMode("ACCOUNT");
      targetInput.value = targetAccount;
    }

    var filterAcc = getEl("jspFilterAcc");
    if (filterAcc && accountId) {
      filterAcc.value = accountId;
    }
  }

  document.addEventListener("submit", function (event) {
    var form = event.target;
    if (!form || form.tagName !== "FORM") return;
    if (event.defaultPrevented) return;

    var actionInput = form.querySelector('input[name="action"]');
    var actionName = actionInput ? actionInput.value : "";
    if (actionName === "setTheme") return;

    showVaultOverlay(
      "Processing Request...",
      "Communicating with MY BANK Server"
    );
  });

  document.addEventListener("keydown", function (event) {
    if (event.key !== "Escape") return;
    window.toggleJspDrawer(false);
    window.closeJspModal("jspLogoutModal");
    window.closeJspModal("jspReceiptModal");
    window.closeJspModal("jspBalanceModal");
    window.closeJspModal("jspPwdModal");
    window.closeJspModal("jspPinModal");
    window.closeJspModal("jspPrefModal");
  });

  window.addEventListener("pageshow", hideVaultOverlay);

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", function () {
      initTheme();
      initQueryPrefill();
      initOpenAccountValidation();
    });
  } else {
    initTheme();
    initQueryPrefill();
    initOpenAccountValidation();
  }
})();
window.openBalanceInquiryModal = function (accountId) {
  var select = getEl("jspBalanceAccSelect");
  if (select && accountId) {
    select.value = String(accountId);
  }
  var pinInput = getEl("jspBalancePinInput");
  if (pinInput) {
    pinInput.value = "";
    pinInput.setCustomValidity("");
  }
  var resultBox = getEl("jspBalanceResult");
  if (resultBox) {
    resultBox.style.display = "none";
    resultBox.textContent = "";
  }
  window.openJspModal("jspBalanceModal");
};

window.submitUnlockBalance = function (event) {
  if (event) event.preventDefault();

  var form = getEl("jspBalanceForm");
  var select = getEl("jspBalanceAccSelect");
  var pinInput = getEl("jspBalancePinInput");
  var resultBox = getEl("jspBalanceResult");
  if (!form || !select || !pinInput) return false;

  var pin = pinInput.value.trim();
  if (!/^\d{4,6}$/.test(pin)) {
    pinInput.setCustomValidity("Enter a valid 4 to 6 digit PIN.");
    pinInput.reportValidity();
    return false;
  }
  pinInput.setCustomValidity("");

  var params = new URLSearchParams();
  params.append("action", "checkBalance");
  params.append("accountId", select.value);
  params.append("pin", pin);

  fetch(form.getAttribute("action"), {
    method: "POST",
    headers: {
      "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8",
      "X-Requested-With": "XMLHttpRequest"
    },
    body: params.toString()
  })
    .then(function (res) { return res.json(); })
    .then(function (data) {
      if (!resultBox) return;
      resultBox.style.display = "block";
      if (data && data.success) {
        var formatted = Number(data.balance).toLocaleString("en-IN", {
          minimumFractionDigits: 2,
          maximumFractionDigits: 2
        });
        resultBox.style.color = "#10b981";
        resultBox.textContent = "Available Balance: ₹" + formatted;

        var cardBalance = document.querySelector("#balanceDisplay-" + select.value + " span");
        if (cardBalance) {
          cardBalance.textContent = "₹" + formatted;
        }
        pinInput.value = "";
      } else {
        resultBox.style.color = "#f43f5e";
        resultBox.textContent = (data && data.message) ? data.message : "Invalid PIN or unable to verify balance.";
      }
    })
    .catch(function () {
      if (resultBox) {
        resultBox.style.display = "block";
        resultBox.style.color = "#f43f5e";
        resultBox.textContent = "Server error while unlocking balance.";
      }
    });

  return false;
};