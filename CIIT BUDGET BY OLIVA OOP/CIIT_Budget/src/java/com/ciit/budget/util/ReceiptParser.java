package com.ciit.budget.util;

import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class ReceiptParser {
    public static class ParsedReceipt {
        public String merchant = "Unknown Merchant";
        public double amount = 0.0;
        public String category = "Food & Dining";
    }

    public static ParsedReceipt parse(String rawText) {
        ParsedReceipt result = new ParsedReceipt();
        if (rawText == null || rawText.trim().isEmpty()) {
            return result;
        }
        String[] lines = rawText.trim().split("\\r?\\n");
        for (String line : lines) {
            String clean = line.trim();
            if (!clean.isEmpty() && !clean.matches("^[0-9\\W]+$")) {
                result.merchant = clean;
                break;
            }
        }

        String lower = rawText.toLowerCase();
        if (lower.contains("grab") || lower.contains("move it") || lower.contains("bus") || lower.contains("mrt")) {
            result.category = "Commute & Transit";
        } else if (lower.contains("national book") || lower.contains("canvas") || lower.contains("print") || lower.contains("ciit")) {
            result.category = "School & Art Supplies";
        } else if (lower.contains("dito") || lower.contains("globe") || lower.contains("smart") || lower.contains("pldt")) {
            result.category = "Utilities & Load";
        }

        Pattern totalPattern = Pattern.compile("(?i)(?:total|amount due|grand total)[^0-9]*([0-9]+(?:,[0-9]{3})*(?:\\.[0-9]{1,2})?)");
        Matcher m = totalPattern.matcher(rawText);
        if (m.find()) {
            result.amount = Double.parseDouble(m.group(1).replace(",", ""));
        } else {
            Pattern numPattern = Pattern.compile("([0-9]+(?:,[0-9]{3})*\\.[0-9]{2})");
            Matcher nm = numPattern.matcher(rawText);
            double max = 0.0;
            while (nm.find()) {
                double val = Double.parseDouble(nm.group(1).replace(",", ""));
                if (val > max) max = val;
            }
            result.amount = max;
        }
        return result;
    }
}
