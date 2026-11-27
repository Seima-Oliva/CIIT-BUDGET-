package com.ciit.budget.model;

public class Transaction {
    private int id;
    private String date;
    private String title;
    private String category;
    private String type; // "EXPENSE" or "INCOME"
    private double amount;
    private String notes;

    public Transaction(int id, String date, String title, String category, String type, double amount, String notes) {
        this.id = id;
        this.date = date;
        this.title = title;
        this.category = category;
        this.type = type;
        this.amount = amount;
        this.notes = notes;
    }

    public int getId() { return id; }
    public String getDate() { return date; }
    public String getTitle() { return title; }
    public String getCategory() { return category; }
    public String getType() { return type; }
    public double getAmount() { return amount; }
    public String getNotes() { return notes; }
}
