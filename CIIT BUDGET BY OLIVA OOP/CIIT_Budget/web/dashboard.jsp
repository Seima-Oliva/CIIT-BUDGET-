<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*, com.ciit.budget.dao.BudgetRepository, com.ciit.budget.model.*, com.ciit.budget.service.WeatherService" %>
<%
    double totalBudget = BudgetRepository.getTotalBudget();
    double totalIncome = BudgetRepository.getTotalIncome();
    double totalExpenses = BudgetRepository.getTotalExpenses();
    double remaining = Math.max(0.0, totalBudget - totalExpenses);
    double rawRemaining = totalBudget - totalExpenses;
    double spentPct = totalBudget > 0 ? Math.min(100.0, (totalExpenses / totalBudget) * 100.0) : 0.0;
    double totalCashFlow = totalIncome + totalExpenses;
    double expenseSharePct = totalCashFlow > 0 ? Math.min(100.0, (totalExpenses / totalCashFlow) * 100.0) : 0.0;

    List<BudgetCategory> categories = BudgetRepository.getCategories();
    List<Transaction> txList = BudgetRepository.getAllTransactions();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>CIIT Budget — Dashboard</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
<%@ include file="WEB-INF/nav.jspf" %>
<main class="container">
    <header class="page-header">
        <div>
            <h1>Financial Overview</h1>
            <p class="subtitle">Student allowance tracking, budget caps, and personal ledger summary</p>
        </div>
        <div class="weather-strip">
            <span class="weather-loc"><%= WeatherService.getCampusLocation() %></span>
            <span class="weather-cond"><%= WeatherService.getCurrentCondition() %> · <%= WeatherService.getAdvisory() %></span>
        </div>
    </header>

    <!-- Primary Twin Summary Cards modeled directly after the clean Receivables / Payables layout -->
    <section class="summary-pair">
        <article class="report-card">
            <div class="report-head">
                <div>
                    <h2>Budget Utilization</h2>
                    <p class="report-sub">Amount allocated across your monthly student spending caps</p>
                </div>
                <a href="budget.jsp" class="report-link">View report</a>
            </div>
            <hr class="card-divider">
            <div class="report-total">
                Total monthly budget cap: <strong>₱<%= String.format("%,.2f", totalBudget) %></strong>
            </div>
            <div class="bar-track">
                <div class="bar-fill-ochre" style="width: <%= String.format("%.1f", spentPct) %>%"></div>
            </div>
            <div class="split-metrics">
                <div class="metric-col">
                    <span class="metric-label text-amber">Spent (<%= String.format("%.1f", spentPct) %>%)</span>
                    <span class="metric-amount">₱<%= String.format("%,.2f", totalExpenses) %></span>
                </div>
                <div class="metric-col">
                    <span class="metric-label text-teal">Remaining</span>
                    <span class="metric-amount">₱<%= String.format("%,.2f", rawRemaining) %></span>
                </div>
            </div>
        </article>

        <article class="report-card">
            <div class="report-head">
                <div>
                    <h2>Cash Flow &amp; Ledger</h2>
                    <p class="report-sub">Recorded student allowances, side income, and daily outflows</p>
                </div>
                <a href="transactions.jsp" class="report-link">View report</a>
            </div>
            <hr class="card-divider">
            <div class="report-total">
                Total recorded activity: <strong>₱<%= String.format("%,.2f", totalCashFlow) %></strong>
            </div>
            <div class="bar-track">
                <div class="bar-fill-ochre" style="width: <%= String.format("%.1f", expenseSharePct) %>%"></div>
            </div>
            <div class="split-metrics">
                <div class="metric-col">
                    <span class="metric-label text-amber">Expenses</span>
                    <span class="metric-amount">₱<%= String.format("%,.2f", totalExpenses) %></span>
                </div>
                <div class="metric-col">
                    <span class="metric-label text-teal">Income</span>
                    <span class="metric-amount">₱<%= String.format("%,.2f", totalIncome) %></span>
                </div>
            </div>
        </article>
    </section>

    <!-- Full-Width Category Utilization Card -->
    <section class="report-card">
        <div class="report-head">
            <div>
                <h2>Category Spending Breakdown</h2>
                <p class="report-sub">Live progress against each monthly student budget limit</p>
            </div>
            <a href="budget.jsp" class="report-link">Manage caps</a>
        </div>
        <hr class="card-divider">
        <div class="category-list">
            <% for (BudgetCategory cat : categories) {
                double spent = BudgetRepository.getSpentForCategory(cat.getName());
                double catRem = cat.getAllocated() - spent;
                double pct = cat.getAllocated() > 0 ? Math.min(100.0, (spent / cat.getAllocated()) * 100.0) : 0.0;
            %>
            <div class="cat-row">
                <div class="cat-meta">
                    <span class="cat-name"><%= cat.getName() %></span>
                    <span class="cat-figures">
                        <span class="text-amber">Spent: ₱<%= String.format("%,.2f", spent) %></span>
                        <span class="sep">·</span>
                        <span class="text-teal">Left: ₱<%= String.format("%,.2f", catRem) %></span>
                        <span class="sep">·</span>
                        <span>Cap: <strong>₱<%= String.format("%,.2f", cat.getAllocated()) %></strong></span>
                    </span>
                </div>
                <div class="bar-track bar-sm">
                    <div class="bar-fill-ochre" style="width: <%= String.format("%.1f", pct) %>%"></div>
                </div>
            </div>
            <% } %>
        </div>
    </section>

    <!-- Full-Width Recent Transactions Card -->
    <section class="report-card">
        <div class="report-head">
            <div>
                <h2>Recent Ledger Entries</h2>
                <p class="report-sub">Latest recorded income and expense transactions</p>
            </div>
            <a href="transactions.jsp" class="report-link">+ Record new entry</a>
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
                    </tr>
                </thead>
                <tbody>
                <% int limit = Math.min(6, txList.size());
                   for (int i = 0; i < limit; i++) {
                       Transaction t = txList.get(i);
                %>
                    <tr>
                        <td class="muted-cell"><%= t.getDate() %></td>
                        <td><strong><%= t.getTitle() %></strong><% if (t.getNotes() != null && !t.getNotes().isEmpty()) { %><br><small class="muted"><%= t.getNotes() %></small><% } %></td>
                        <td><%= t.getCategory() %></td>
                        <td><span class="pill <%= "INCOME".equals(t.getType()) ? "pill-teal" : "pill-amber" %>"><%= t.getType() %></span></td>
                        <td class="right"><strong>₱<%= String.format("%,.2f", t.getAmount()) %></strong></td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </section>
</main>
<script src="assets/js/app.js"></script>
</body>
</html>
