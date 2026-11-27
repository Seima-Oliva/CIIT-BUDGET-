package com.ciit.budget.dao;

import com.ciit.budget.model.BudgetCategory;
import com.ciit.budget.model.Transaction;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

public class BudgetRepository {
    private static final List<Transaction> TRANSACTIONS = new ArrayList<>();
    private static final Map<String, BudgetCategory> CATEGORIES = new LinkedHashMap<>();
    private static int nextId = 1;
    private static boolean initialized = false;

    private static synchronized void ensureInitialized() {
        if (initialized) return;
        CATEGORIES.put("Food & Dining", new BudgetCategory("Food & Dining", 4500.00));
        CATEGORIES.put("Commute & Transit", new BudgetCategory("Commute & Transit", 2200.00));
        CATEGORIES.put("School & Art Supplies", new BudgetCategory("School & Art Supplies", 3000.00));
        CATEGORIES.put("Utilities & Load", new BudgetCategory("Utilities & Load", 1500.00));
        CATEGORIES.put("Savings & Emergency", new BudgetCategory("Savings & Emergency", 3800.00));

        addTransactionInternal("2026-11-20", "Monthly Student Allowance", "Savings & Emergency", "INCOME", 15000.00, "Nov allowance transfer");
        addTransactionInternal("2026-11-21", "Jollibee Lunch Meal", "Food & Dining", "EXPENSE", 185.00, "Kamuning branch");
        addTransactionInternal("2026-11-22", "Move It Ride to CIIT", "Commute & Transit", "EXPENSE", 95.00, "Morning class commute");
        addTransactionInternal("2026-11-24", "Canvas & Acrylic Set", "School & Art Supplies", "EXPENSE", 640.00, "Project materials");
        addTransactionInternal("2026-11-26", "DITO Data Promo Load", "Utilities & Load", "EXPENSE", 199.00, "30-day mobile data");
        initialized = true;
    }

    private static void addTransactionInternal(String date, String title, String category, String type, double amount, String notes) {
        if (date == null || date.trim().isEmpty()) {
            date = LocalDate.now().toString();
        }
        TRANSACTIONS.add(0, new Transaction(nextId++, date, title, category, type, amount, notes == null ? "" : notes));
    }

    public static synchronized List<Transaction> getAllTransactions() {
        ensureInitialized();
        return new ArrayList<>(TRANSACTIONS);
    }

    public static synchronized void addTransaction(String date, String title, String category, String type, double amount, String notes) {
        ensureInitialized();
        addTransactionInternal(date, title, category, type, amount, notes);
    }

    public static synchronized void deleteTransaction(int id) {
        ensureInitialized();
        TRANSACTIONS.removeIf(t -> t.getId() == id);
    }

    public static synchronized List<BudgetCategory> getCategories() {
        ensureInitialized();
        return new ArrayList<>(CATEGORIES.values());
    }

    public static synchronized void updateCategoryBudget(String name, double allocated) {
        ensureInitialized();
        if (CATEGORIES.containsKey(name)) {
            CATEGORIES.get(name).setAllocated(allocated);
        } else if (name != null && !name.trim().isEmpty()) {
            CATEGORIES.put(name.trim(), new BudgetCategory(name.trim(), allocated));
        }
    }

    public static synchronized double getTotalBudget() {
        ensureInitialized();
        double sum = 0;
        for (BudgetCategory c : CATEGORIES.values()) {
            sum += c.getAllocated();
        }
        return sum;
    }

    public static synchronized double getTotalIncome() {
        ensureInitialized();
        double sum = 0;
        for (Transaction t : TRANSACTIONS) {
            if ("INCOME".equalsIgnoreCase(t.getType())) {
                sum += t.getAmount();
            }
        }
        return sum;
    }

    public static synchronized double getTotalExpenses() {
        ensureInitialized();
        double sum = 0;
        for (Transaction t : TRANSACTIONS) {
            if ("EXPENSE".equalsIgnoreCase(t.getType())) {
                sum += t.getAmount();
            }
        }
        return sum;
    }

    public static synchronized double getSpentForCategory(String categoryName) {
        ensureInitialized();
        double sum = 0;
        for (Transaction t : TRANSACTIONS) {
            if ("EXPENSE".equalsIgnoreCase(t.getType()) && t.getCategory().equalsIgnoreCase(categoryName)) {
                sum += t.getAmount();
            }
        }
        return sum;
    }
}
