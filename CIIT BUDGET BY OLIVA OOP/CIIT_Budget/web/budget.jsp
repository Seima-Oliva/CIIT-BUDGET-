<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*, com.ciit.budget.dao.BudgetRepository, com.ciit.budget.model.*" %>
<%
    request.setCharacterEncoding("UTF-8");
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String catName = request.getParameter("categoryName");
        String allocStr = request.getParameter("allocated");
        if (catName != null && allocStr != null) {
            try {
                double val = Double.parseDouble(allocStr);
                BudgetRepository.updateCategoryBudget(catName, val);
            } catch (NumberFormatException ignored) {}
        }
        response.sendRedirect("budget.jsp");
        return;
    }
    List<BudgetCategory> categories = BudgetRepository.getCategories();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>CIIT Budget — Budget Caps</title>
    <link rel="stylesheet" href="assets/css/style.css">
</head>
<body>
<%@ include file="WEB-INF/nav.jspf" %>
<main class="container">
    <header class="page-header">
        <div>
            <h1>Monthly Budget Allocations</h1>
            <p class="subtitle">Configure spending limits per category and track remaining allowance</p>
        </div>
    </header>

    <div class="two-col-asymmetric">
        <section class="report-card">
            <div class="report-head">
                <div>
                    <h2>Adjust or Add Category Cap</h2>
                    <p class="report-sub">Update an existing cap or create a new budget line</p>
                </div>
            </div>
            <hr class="card-divider">
            <form method="post" action="budget.jsp" class="form-stack">
                <label>Category Name
                    <input type="text" name="categoryName" placeholder="e.g., Food & Dining or Cosplay & Crafts" required>
                </label>
                <label>Monthly Limit (PHP)
                    <input type="number" step="0.01" min="0" name="allocated" placeholder="3000.00" required>
                </label>
                <button type="submit" class="btn-primary">Save Budget Cap</button>
            </form>
        </section>

        <section class="report-card">
            <div class="report-head">
                <div>
                    <h2>Category Breakdown Report</h2>
                    <p class="report-sub">Allocated cap vs. actual expenses and remaining balance</p>
                </div>
            </div>
            <hr class="card-divider">
            <div class="table-wrap">
                <table>
                    <thead>
                        <tr>
                            <th>Category</th>
                            <th class="right">Allocated</th>
                            <th class="right">Spent</th>
                            <th class="right">Remaining</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% for (BudgetCategory c : categories) {
                        double spent = BudgetRepository.getSpentForCategory(c.getName());
                        double rem = c.getAllocated() - spent;
                    %>
                        <tr>
                            <td><strong><%= c.getName() %></strong></td>
                            <td class="right">₱<%= String.format("%,.2f", c.getAllocated()) %></td>
                            <td class="right text-amber">₱<%= String.format("%,.2f", spent) %></td>
                            <td class="right <%= rem < 0 ? "text-amber" : "text-teal" %>"><strong>₱<%= String.format("%,.2f", rem) %></strong></td>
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
