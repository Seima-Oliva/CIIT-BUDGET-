<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*, com.ciit.budget.service.CurrencyService" %>
<%
    double amount = 1000.0;
    String from = "PHP";
    String to = "USD";
    if (request.getParameter("amount") != null) {
        try { amount = Double.parseDouble(request.getParameter("amount")); } catch (NumberFormatException ignored) {}
    }
    if (request.getParameter("from") != null) from = request.getParameter("from");
    if (request.getParameter("to") != null) to = request.getParameter("to");
    double converted = CurrencyService.convert(amount, from, to);
    Set<String> currencies = CurrencyService.getRates().keySet();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>CIIT Budget — Currency Converter</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
<%@ include file="WEB-INF/nav.jspf" %>
<main class="container">
    <header class="page-header">
        <div>
            <h1>Multi-Currency Converter</h1>
            <p class="subtitle">Convert Philippine Peso (PHP) against major international currencies</p>
        </div>
    </header>

    <section class="report-card" style="max-width: 640px;">
        <div class="report-head">
            <div>
                <h2>Exchange Rate Calculator</h2>
                <p class="report-sub">Estimate software, asset pack, or online order equivalents</p>
            </div>
        </div>
        <hr class="card-divider">
        <form method="get" action="convert.jsp" class="form-stack">
            <label>Amount
                <input type="number" step="0.01" name="amount" value="<%= amount %>" required>
            </label>
            <div class="summary-pair">
                <label>From Currency
                    <select name="from">
                        <% for (String code : currencies) { %>
                        <option value="<%= code %>" <%= code.equals(from) ? "selected" : "" %>><%= code %></option>
                        <% } %>
                    </select>
                </label>
                <label>To Currency
                    <select name="to">
                        <% for (String code : currencies) { %>
                        <option value="<%= code %>" <%= code.equals(to) ? "selected" : "" %>><%= code %></option>
                        <% } %>
                    </select>
                </label>
            </div>
            <button type="submit" class="btn-primary">Convert Currency</button>
        </form>
        <div class="result-panel">
            <span class="report-sub"><%= String.format("%,.2f", amount) %> <%= from %> equals</span>
            <div class="result-value text-teal"><%= String.format("%,.2f", converted) %> <%= to %></div>
        </div>
    </section>
</main>
</body>
</html>
