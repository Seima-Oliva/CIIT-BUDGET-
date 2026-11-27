package com.ciit.budget.service;

import java.util.LinkedHashMap;
import java.util.Map;

public class CurrencyService {
    private static final Map<String, Double> PHP_RATES = new LinkedHashMap<>();

    static {
        PHP_RATES.put("PHP", 1.0000);
        PHP_RATES.put("USD", 0.0172);
        PHP_RATES.put("EUR", 0.0161);
        PHP_RATES.put("JPY", 2.6400);
        PHP_RATES.put("KRW", 23.9500);
        PHP_RATES.put("SGD", 0.0231);
    }

    public static Map<String, Double> getRates() {
        return PHP_RATES;
    }

    public static double convert(double amount, String fromCurrency, String toCurrency) {
        Double fromRate = PHP_RATES.get(fromCurrency);
        Double toRate = PHP_RATES.get(toCurrency);
        if (fromRate == null || toRate == null || fromRate == 0) {
            return amount;
        }
        double inPhp = amount / fromRate;
        return inPhp * toRate;
    }
}
