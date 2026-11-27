<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*, com.ciit.budget.dao.BudgetRepository, com.ciit.budget.model.*" %>
<%
    request.setCharacterEncoding("UTF-8");
    String action = request.getParameter("action");
    if ("add".equals(action)) {
        String date = request.getParameter("date");
        String title = request.getParameter("title");
        String category = request.getParameter("category");
        String type = request.getParameter("type");
        String amountStr = request.getParameter("amount");
        String notes = request.getParameter("notes");
        if (title != null && !title.trim().isEmpty() && amountStr != null) {
            try {
                double amt = Double.parseDouble(amountStr);
                BudgetRepository.addTransaction(date, title.trim(), category, type, amt, notes);
            } catch (NumberFormatException ignored) {}
        }
        response.sendRedirect("transactions.jsp");
        return;
    } else if ("delete".equals(action)) {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            BudgetRepository.deleteTransaction(id);
        } catch (NumberFormatException ignored) {}
        response.sendRedirect("transactions.jsp");
        return;
    }

    String filterType = request.getParameter("filterType");
    List<Transaction> all = BudgetRepository.getAllTransactions();
    List<BudgetCategory> categories = BudgetRepository.getCategories();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>CIIT Budget — Transactions Ledger</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
<%@ include file="WEB-INF/nav.jspf" %>
<main class="container">
    <header class="page-header">
        <div>
            <h1>Transactions Ledger</h1>
            <p class="subtitle">Record, filter, and audit student income and expense entries</p>
        </div>
    </header>

    <div class="two-col-asymmetric">
        <section class="report-card">
            <div class="report-head">
                <div>
                    <h2>Record New Entry</h2>
                    <p class="report-sub">Log a new cash inflow or expense item</p>
                </div>
            </div>
            <hr class="card-divider">
            <form method="post" action="transactions.jsp" class="form-stack">
                <input type="hidden" name="action" value="add">
                <label>Date
                    <input type="date" name="date" value="<%= java.time.LocalDate.now() %>" required>
                </label>
                <label>Title / Description
                    <input type="text" name="title" placeholder="e.g., Jollibee Lunch or Art Commission" required>
                </label>
                <label>Category
                    <select name="category">
                        <% for (BudgetCategory c : categories) { %>
                        <option value="<%= c.getName() %>"><%= c.getName() %></option>
                        <% } %>
                    </select>
                </label>
                <label>Entry Type
                    <select name="type">
                        <option value="EXPENSE">EXPENSE (Outflow)</option>
                        <option value="INCOME">INCOME (Inflow)</option>
                    </select>
                </label>
                <label>Amount (PHP)
                    <input type="number" step="0.01" min="0.01" name="amount" placeholder="0.00" required>
                </label>
                <label>Notes
                    <input type="text" name="notes" placeholder="Optional reference or receipt note">
                </label>
                <button type="submit" class="btn-primary">Save Transaction</button>
            </form>
        </section>

        <section class="report-card">
            <div class="report-head">
                <div>
                    <h2>Full Accounting Journal</h2>
                    <p class="report-sub">Complete chronological record of all transactions</p>
                </div>
                <form method="get" action="transactions.jsp">
                    <select name="filterType" class="filter-select" onchange="this.form.submit()">
                        <option value="">All Entries</option>
                        <option value="EXPENSE" <%= "EXPENSE".equals(filterType) ? "selected" : "" %>>Expenses Only</option>
                        <option value="INCOME" <%= "INCOME".equals(filterType) ? "selected" : "" %>>Income Only</option>
                    </select>
                </form>
            </div>
            <hr class="card-divider">
            <div class="table-wrap">
                <table>
                    <thead>
                        <tr>
                            <th>Date</th>
                            <th>Description</th>
                            <th>Category</th>
                            <th>Type</th>
                            <th class="right">Amount</th>
                            <th></th>
                        </tr>
                    </thead>
                    <tbody>
                    <% for (Transaction t : all) {
                        if (filterType != null && !filterType.isEmpty() && !filterType.equalsIgnoreCase(t.getType())) continue;
                    %>
                        <tr>
                            <td class="muted-cell"><%= t.getDate() %></td>
                            <td><strong><%= t.getTitle() %></strong><% if (t.getNotes() != null && !t.getNotes().isEmpty()) { %><br><small class="muted"><%= t.getNotes() %></small><% } %></td>
                            <td><%= t.getCategory() %></td>
                            <td><span class="pill <%= "INCOME".equals(t.getType()) ? "pill-teal" : "pill-amber" %>"><%= t.getType() %></span></td>
                            <td class="right"><strong>₱<%= String.format("%,.2f", t.getAmount()) %></strong></td>
                            <td class="right">
                                <form method="post" action="transactions.jsp" style="display:inline">
                                    <input type="hidden" name="action" value="delete">
                                    <input type="hidden" name="id" value="<%= t.getId() %>">
                                    <button type="submit" class="btn-icon-del" title="Delete entry">×</button>
                                </form>
                            </td>
                        </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
        </section>
    </div>
</main>
</body>
</html>
