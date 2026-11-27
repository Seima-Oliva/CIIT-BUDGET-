package com.ciit.budget.util;

import java.util.LinkedHashMap;
import java.util.Map;

public class EmvQrParser {
    public static class QrResult {
        public String merchantName = "QR Ph Merchant";
        public String merchantCity = "Quezon City";
        public double amount = 0.0;
        public String currencyCode = "608 (PHP)";
        public boolean valid = false;
    }

    public static QrResult parsePayload(String payload) {
        QrResult res = new QrResult();
        if (payload == null) return res;
        String data = payload.trim();
        Map<String, String> tags = new LinkedHashMap<>();

        int i = 0;
        try {
            while (i + 4 <= data.length()) {
                String tag = data.substring(i, i + 2);
                int len = Integer.parseInt(data.substring(i + 2, i + 4));
                if (i + 4 + len > data.length()) break;
                String val = data.substring(i + 4, i + 4 + len);
                tags.put(tag, val);
                i += 4 + len;
            }
        } catch (NumberFormatException ex) {
            return res;
        }

        if (!tags.isEmpty()) {
            res.valid = true;
            if (tags.containsKey("59")) res.merchantName = tags.get("59");
            if (tags.containsKey("60")) res.merchantCity = tags.get("60");
            if (tags.containsKey("54")) {
                try {
                    res.amount = Double.parseDouble(tags.get("54"));
                } catch (NumberFormatException ignored) {}
            }
        }
        return res;
    }
}
