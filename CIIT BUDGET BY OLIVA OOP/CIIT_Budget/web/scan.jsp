<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.ciit.budget.util.*, com.ciit.budget.dao.BudgetRepository" %>
<%
    request.setCharacterEncoding("UTF-8");
    String mode = request.getParameter("mode");
    String rawInput = request.getParameter("rawInput");
    ReceiptParser.ParsedReceipt receiptResult = null;
    EmvQrParser.QrResult qrResult = null;

    if ("receipt".equals(mode) && rawInput != null) {
        receiptResult = ReceiptParser.parse(rawInput);
    } else if ("qr".equals(mode) && rawInput != null) {
        qrResult = EmvQrParser.parsePayload(rawInput);
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>CIIT Budget — Receipt & QR Parser</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
<%@ include file="WEB-INF/nav.jspf" %>
<main class="container">
    <header class="page-header">
        <div>
            <h1>Receipt &amp; EMV QR / QR Ph Scanner</h1>
            <p class="subtitle">Extract merchant details and totals from receipt text or QR Ph strings</p>
        </div>
    </header>

    <div class="summary-pair">
        <section class="report-card">
            <div class="report-head">
                <div>
                    <h2>Receipt Text Parser</h2>
                    <p class="report-sub">Auto-detect merchant, category, and total amount</p>
                </div>
                <button type="button" class="report-link-btn" onclick="fillSampleReceipt()">Load sample</button>
            </div>
            <hr class="card-divider">
            <form method="post" action="scan.jsp" class="form-stack">
                <input type="hidden" name="mode" value="receipt">
                <textarea id="receiptBox" name="rawInput" rows="6" placeholder="Paste receipt text here..."><%= "receipt".equals(mode) && rawInput != null ? rawInput : "" %></textarea>
                <button type="submit" class="btn-primary">Parse Receipt</button>
            </form>
            <% if (receiptResult != null) { %>
            <div class="result-panel">
                <div class="split-metrics">
                    <div class="metric-col">
                        <span class="metric-label text-amber">Merchant &amp; Category</span>
                        <strong><%= receiptResult.merchant %></strong>
                        <small class="muted"><%= receiptResult.category %></small>
                    </div>
                    <div class="metric-col">
                        <span class="metric-label text-teal">Detected Total</span>
                        <span class="metric-amount">₱<%= String.format("%,.2f", receiptResult.amount) %></span>
                    </div>
                </div>
                <form method="post" action="transactions.jsp" style="margin-top:0.75rem;">
                    <input type="hidden" name="action" value="add">
                    <input type="hidden" name="date" value="<%= java.time.LocalDate.now() %>">
                    <input type="hidden" name="title" value="<%= receiptResult.merchant %>">
                    <input type="hidden" name="category" value="<%= receiptResult.category %>">
                    <input type="hidden" name="type" value="EXPENSE">
                    <input type="hidden" name="amount" value="<%= receiptResult.amount %>">
                    <input type="hidden" name="notes" value="Imported via Receipt Parser">
                    <button type="submit" class="btn-secondary">Save to Ledger</button>
                </form>
            </div>
            <% } %>
        </section>

        <section class="report-card">
            <div class="report-head">
                <div>
                    <h2>EMVCo / QR Ph Payload Parser</h2>
                    <p class="report-sub">Decode standard Tag-Length-Value payment strings</p>
                </div>
                <button type="button" class="report-link-btn" onclick="fillSampleQr()">Load sample QR</button>
            </div>
            <hr class="card-divider">
            <form method="post" action="scan.jsp" class="form-stack">
                <input type="hidden" name="mode" value="qr">
                <textarea id="qrBox" name="rawInput" rows="6" placeholder="Paste EMV QR string (e.g., 00020101021253036085406145.005802PH5912CIIT CANTEEN6011QUEZON CITY6304ABCD)"><%= "qr".equals(mode) && rawInput != null ? rawInput : "" %></textarea>
                <button type="submit" class="btn-primary">Decode QR Payload</button>
            </form>
            <% if (qrResult != null) { %>
            <div class="result-panel">
                <div class="split-metrics">
                    <div class="metric-col">
                        <span class="metric-label text-amber">QR Merchant</span>
                        <strong><%= qrResult.merchantName %></strong>
                        <small class="muted"><%= qrResult.merchantCity %></small>
                    </div>
                    <div class="metric-col">
                        <span class="metric-label text-teal">Transaction Amount</span>
                        <span class="metric-amount">₱<%= String.format("%,.2f", qrResult.amount) %></span>
                    </div>
                </div>
                <form method="post" action="transactions.jsp" style="margin-top:0.75rem;">
                    <input type="hidden" name="action" value="add">
                    <input type="hidden" name="date" value="<%= java.time.LocalDate.now() %>">
                    <input type="hidden" name="title" value="<%= qrResult.merchantName %>">
                    <input type="hidden" name="category" value="Food & Dining">
                    <input type="hidden" name="type" value="EXPENSE">
                    <input type="hidden" name="amount" value="<%= qrResult.amount %>">
                    <input type="hidden" name="notes" value="Imported via QR Ph Scanner">
                    <button type="submit" class="btn-secondary">Save to Ledger</button>
                </form>
            </div>
            <% } %>
        </section>
    </div>
</main>
<script src="assets/js/app.js"></script>
</body>
</html>
