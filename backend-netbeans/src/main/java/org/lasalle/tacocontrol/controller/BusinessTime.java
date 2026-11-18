package org.lasalle.tacocontrol.controller;

import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;

public class BusinessTime {

    // Sin fracciones de segundo para que iOS lo lea con .iso8601
    private static final DateTimeFormatter FORMATO = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm:ssxxx");

    public static ZoneId zona() {
        String zona = System.getenv("BUSINESS_TZ");
        if (zona == null || zona.isBlank()) {
            return ZoneId.of("America/Mexico_City");
        }
        return ZoneId.of(zona);
    }

    public static OffsetDateTime inicioDelDia(LocalDate dia, ZoneId zona) {
        return dia.atStartOfDay(zona).toOffsetDateTime();
    }

    public static String iso(OffsetDateTime t, ZoneId zona) {
        if (t == null) {
            return null;
        }
        return t.atZoneSameInstant(zona).format(FORMATO);
    }
}
