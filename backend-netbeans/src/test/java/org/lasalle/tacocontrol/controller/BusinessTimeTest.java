package org.lasalle.tacocontrol.controller;

import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class BusinessTimeTest {

    private static final ZoneId MX = ZoneId.of("America/Mexico_City");

    @Test
    void inicioDelDiaRespetaLaZona() {
        assertEquals(OffsetDateTime.parse("2026-11-17T00:00-06:00"), BusinessTime.inicioDelDia(LocalDate.of(2026, 11, 17), MX));

        OffsetDateTime entregado = OffsetDateTime.parse("2026-11-18T05:30Z");
        OffsetDateTime inicio17 = BusinessTime.inicioDelDia(LocalDate.of(2026, 11, 17), MX);
        OffsetDateTime inicio18 = BusinessTime.inicioDelDia(LocalDate.of(2026, 11, 18), MX);
        assertTrue(inicio18.isEqual(OffsetDateTime.parse("2026-11-18T06:00Z")));
        assertTrue(entregado.isBefore(inicio18));
        assertFalse(entregado.isBefore(inicio17));
    }

    @Test
    void isoFormateaEnLaZonaSinFracciones() {
        assertEquals("2026-11-17T16:51:07-06:00", BusinessTime.iso(OffsetDateTime.parse("2026-11-17T22:51:07.123456Z"), MX));
    }

    @Test
    void isoDeNuloEsNulo() {
        assertNull(BusinessTime.iso(null, MX));
    }
}
