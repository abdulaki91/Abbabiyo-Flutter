// Abbabiyo admin page: moderation queue, app errors, deletion requests and
// banned users. Talks to /api/admin with the ADMIN_TOKEN (kept in this tab's
// sessionStorage only). User content is always inserted as text.
(function () {
  "use strict";

  const TOKEN_KEY = "abbabiyo.adminToken";
  const REASONS = {
    spam: "Spam or scam",
    abuse: "Harassment or hate",
    misinformation: "False or dangerous advice",
    inappropriate: "Sexual or violent",
    other: "Other",
  };

  const $ = (id) => document.getElementById(id);
  let currentTab = "reports";

  const el = (tag, props, ...children) => {
    const node = document.createElement(tag);
    Object.assign(node, props || {});
    for (const child of children) {
      if (child == null || child === false) continue;
      node.append(child instanceof Node ? child : String(child));
    }
    return node;
  };

  const date = (value) => (value ? new Date(value).toLocaleString() : "");

  const setStatus = (message, isError) => {
    $("status").textContent = message || "";
    $("status").className = isError ? "error" : "";
  };

  const token = () => sessionStorage.getItem(TOKEN_KEY) || "";

  async function api(method, path, body) {
    const response = await fetch("/api/admin" + path, {
      method,
      headers: {
        "X-Admin-Token": token(),
        ...(body ? { "Content-Type": "application/json" } : {}),
      },
      body: body ? JSON.stringify(body) : undefined,
    });
    const json = await response.json().catch(() => ({}));
    if (response.status === 401) {
      signOut();
      throw new Error("Invalid admin token");
    }
    if (!response.ok || json.success === false) {
      throw new Error(json.error?.message || `Request failed (${response.status})`);
    }
    return json.data;
  }

  function signOut() {
    sessionStorage.removeItem(TOKEN_KEY);
    $("app").classList.add("hidden");
    $("logout").classList.add("hidden");
    $("login").classList.remove("hidden");
    $("summary").textContent = "";
  }

  async function loadSummary() {
    const s = await api("GET", "/summary");
    $("summary").textContent =
      `${s.openReports} open reports · ${s.errorsLast24h.events} errors (24 h) · ` +
      `${s.pendingDeletions} deletion requests`;
  }

  /** Runs an action, then reloads the current tab. */
  async function act(button, action, done) {
    button.disabled = true;
    try {
      await action();
      setStatus(done);
      await show(currentTab);
    } catch (error) {
      setStatus(error.message, true);
      button.disabled = false;
    }
  }

  const button = (label, className, onClick) => {
    const b = el("button", { type: "button", className }, label);
    b.addEventListener("click", () => onClick(b));
    return b;
  };

  function reportCard(report) {
    const c = report.content;
    const resolve = (action, banAuthor) =>
      api("POST", "/reports/resolve", {
        targetType: report.targetType,
        targetId: report.targetId,
        action,
        banAuthor,
      });

    let content;
    if (!c) {
      content = el("p", { className: "meta" }, "The content no longer exists.");
    } else if (report.targetType === "user") {
      content = el(
        "div",
        { className: "content" },
        `User #${c.id}: ${c.name}`,
        c.communityBannedAt ? ` (banned ${date(c.communityBannedAt)})` : "",
      );
    } else {
      content = el(
        "div",
        { className: "content" },
        el("strong", {}, c.author?.name || "Unknown"),
        ` (user #${c.author?.id})${c.hidden ? " · hidden" : ""}\n`,
        c.text,
      );
      if (c.image) content.append(el("img", { src: c.image, alt: "" }));
    }

    const actions = el("div", { className: "actions" });
    actions.append(
      button("Keep (dismiss reports)", "", (b) =>
        act(b, () => resolve("dismiss", false), "Reports dismissed"),
      ),
    );
    if (report.targetType === "user") {
      actions.append(
        button("Ban from community", "danger", (b) =>
          act(b, () => resolve("remove", true), "User banned"),
        ),
      );
    } else {
      actions.append(
        button(`Remove ${report.targetType}`, "danger", (b) =>
          act(b, () => resolve("remove", false), "Content removed"),
        ),
        button("Remove and ban author", "danger", (b) => {
          if (confirm("Remove this content and ban its author from the community?")) {
            act(b, () => resolve("remove", true), "Content removed, author banned");
          }
        }),
      );
    }

    return el(
      "div",
      { className: "card" },
      el(
        "div",
        {},
        el("span", { className: "pill warn" }, `${report.reportCount} report(s)`),
        el("span", { className: "pill" }, `${report.targetType} #${report.targetId}`),
        ...report.reasons.map((r) => el("span", { className: "pill" }, REASONS[r] || r)),
      ),
      el("p", { className: "meta" }, `Last reported ${date(report.lastReportedAt)}`),
      content,
      report.details ? el("pre", {}, report.details) : null,
      actions,
    );
  }

  function errorCard(error) {
    return el(
      "div",
      { className: "card" },
      el(
        "div",
        {},
        el("span", { className: "pill warn" }, `${error.count}×`),
        error.fatal ? el("span", { className: "pill warn" }, "fatal") : null,
        el("span", { className: "pill" }, `v${error.appVersion} (${error.buildNumber})`),
        el("span", { className: "pill" }, `${error.platform || "?"} ${error.osVersion || ""}`),
      ),
      el(
        "p",
        { className: "meta" },
        `First ${date(error.firstSeenAt)} · last ${date(error.lastSeenAt)}` +
          (error.userId ? ` · user #${error.userId}` : ""),
      ),
      el("p", {}, el("strong", {}, error.errorType || "Error"), ": ", error.message || ""),
      error.context ? el("p", { className: "meta" }, error.context) : null,
      el(
        "details",
        {},
        el("summary", {}, "Stack trace (symbolize with flutter symbolize)"),
        el("pre", {}, error.stack || "(none)"),
      ),
      el(
        "div",
        { className: "actions" },
        button("Mark fixed", "", (b) =>
          act(b, () => api("DELETE", `/errors/${error.id}`), "Error removed"),
        ),
      ),
    );
  }

  function deletionCard(request) {
    return el(
      "div",
      { className: "card" },
      el("strong", {}, request.phoneNumber),
      el(
        "p",
        { className: "meta" },
        `Requested ${date(request.createdAt)} · ` +
          (request.userId ? `account #${request.userId}` : "no account with this number"),
      ),
      request.reason ? el("div", { className: "content" }, request.reason) : null,
      el(
        "div",
        { className: "actions" },
        button(
          request.userId ? "Delete account and mark done" : "Mark done",
          request.userId ? "danger" : "",
          (b) => {
            if (
              !request.userId ||
              confirm(`Permanently delete the account ${request.phoneNumber}?`)
            ) {
              act(
                b,
                () => api("POST", `/deletion-requests/${request.id}/complete`),
                "Request completed",
              );
            }
          },
        ),
      ),
    );
  }

  function bannedCard(user) {
    return el(
      "div",
      { className: "card" },
      el("strong", {}, user.name),
      el(
        "p",
        { className: "meta" },
        `#${user.id} · ${user.phoneNumber} · banned ${date(user.communityBannedAt)}`,
      ),
      el(
        "div",
        { className: "actions" },
        button("Lift ban", "", (b) =>
          act(b, () => api("POST", `/users/${user.id}/unban`), "Ban lifted"),
        ),
      ),
    );
  }

  const TABS = {
    reports: { path: "/reports", key: "reports", card: reportCard, empty: "No open reports." },
    errors: { path: "/errors", key: "errors", card: errorCard, empty: "No app errors." },
    deletions: {
      path: "/deletion-requests",
      key: "requests",
      card: deletionCard,
      empty: "No pending deletion requests.",
    },
    banned: { path: "/users/banned", key: "users", card: bannedCard, empty: "No banned users." },
  };

  async function show(tab) {
    currentTab = tab;
    for (const b of document.querySelectorAll("[data-tab]")) {
      b.setAttribute("aria-pressed", String(b.dataset.tab === tab));
    }
    const config = TABS[tab];
    const list = $("list");
    try {
      const data = await api("GET", config.path);
      const items = data[config.key];
      list.replaceChildren(
        ...(items.length
          ? items.map(config.card)
          : [el("p", { className: "meta" }, config.empty)]),
      );
      await loadSummary();
    } catch (error) {
      setStatus(error.message, true);
    }
  }

  async function start() {
    try {
      await loadSummary();
    } catch (error) {
      setStatus(error.message, true);
      return;
    }
    setStatus("");
    $("login").classList.add("hidden");
    $("app").classList.remove("hidden");
    $("logout").classList.remove("hidden");
    await show(currentTab);
  }

  $("loginForm").addEventListener("submit", (event) => {
    event.preventDefault();
    sessionStorage.setItem(TOKEN_KEY, $("token").value.trim());
    $("token").value = "";
    start();
  });
  $("logout").addEventListener("click", signOut);
  $("refresh").addEventListener("click", () => show(currentTab));
  for (const b of document.querySelectorAll("[data-tab]")) {
    b.addEventListener("click", () => show(b.dataset.tab));
  }

  if (token()) start();
})();
