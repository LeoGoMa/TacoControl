package org.lasalle.tacocontrol.controller;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import org.lasalle.tacocontrol.connection.ConnectionPostgres;
import org.lasalle.tacocontrol.model.Meat;

public class MeatController {

    public List<Meat> getTodas() throws SQLException {
        List<Meat> lista = new ArrayList<>();
        String sql = "SELECT * FROM meats ORDER BY name;";
        try (Connection conn = new ConnectionPostgres().open();
                PreparedStatement pstm = conn.prepareStatement(sql);
                ResultSet rs = pstm.executeQuery()) {
            while (rs.next()) {
                lista.add(leer(rs));
            }
        }
        return lista;
    }

    public Meat cambiarActiva(UUID id, boolean activa) throws SQLException {
        String sql = "UPDATE meats SET is_active = ? WHERE id = ? RETURNING *;";
        try (Connection conn = new ConnectionPostgres().open();
                PreparedStatement pstm = conn.prepareStatement(sql)) {
            pstm.setBoolean(1, activa);
            pstm.setObject(2, id);
            try (ResultSet rs = pstm.executeQuery()) {
                return rs.next() ? leer(rs) : null;
            }
        }
    }

    private Meat leer(ResultSet rs) throws SQLException {
        return new Meat(
                rs.getString("id"),
                rs.getString("name"),
                rs.getBoolean("is_active"));
    }
}
