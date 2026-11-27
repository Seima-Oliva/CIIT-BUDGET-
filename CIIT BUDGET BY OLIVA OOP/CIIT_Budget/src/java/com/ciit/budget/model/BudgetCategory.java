package com.ciit.budget.model;

public class BudgetCategory {
    private String name;
    private double allocated;

    public BudgetCategory(String name, double allocated) {
        this.name = name;
        this.allocated = allocated;
    }

    public String getName() { return name; }
    public double getAllocated() { return allocated; }
    public void setAllocated(double allocated) { this.allocated = allocated; }
}
