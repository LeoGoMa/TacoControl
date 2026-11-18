package org.lasalle.tacocontrol.controller;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.ZoneId;
import org.lasalle.tacocontrol.connection.ConnectionPostgres;
import org.lasalle.tacocontrol.model.SalesToday;

public class SalesController {

    public SalesToday getVentasHoy(ZoneId zona) throws SQLException {
        LocalDate hoy = LocalDate.now(zona);
        String sql = "SELECT count(*) AS pedidos, coalesce(sum(total_cents), 0) AS total FROM orders "
                + "WHERE status = 'delivered' AND delivered_at >= ? AND delivered_at < ?;";
        try (Connection conn = new ConnectionPostgres().open();
                PreparedStatement pstm = conn.prepareStatement(sql)) {
            pstm.setObject(1, BusinessTime.inicioDelDia(hoy, zona));
            pstm.setObject(2, BusinessTime.inicioDelDia(hoy.plusDays(1), zona));
            try (ResultSet rs = pstm.executeQuery()) {
                rs.next();
                return new SalesToday(hoy.toString(), zona.getId(), rs.getInt("pedidos"), rs.getInt("total"));
            }
        }
    }
}
