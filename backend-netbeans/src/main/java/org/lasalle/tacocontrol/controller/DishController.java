package org.lasalle.tacocontrol.controller;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import org.lasalle.tacocontrol.connection.ConnectionPostgres;
import org.lasalle.tacocontrol.model.Dish;

public class DishController {

    public List<Dish> getTodos() throws SQLException {
        List<Dish> lista = new ArrayList<>();
        String sql = "SELECT d.id, d.product_id, d.meat_id, d.price_cents, p.name AS product_name, m.name AS meat_name "
                + "FROM dishes d JOIN products p ON p.id = d.product_id JOIN meats m ON m.id = d.meat_id "
                + "ORDER BY p.name, m.name;";
        try (Connection conn = new ConnectionPostgres().open();
                PreparedStatement pstm = conn.prepareStatement(sql);
                ResultSet rs = pstm.executeQuery()) {
            while (rs.next()) {
                lista.add(leer(rs));
            }
        }
        return lista;
    }

    public Map<UUID, Dish> getDisponiblesPorIds(Set<UUID> ids) throws SQLException {
        Map<UUID, Dish> platillos = new HashMap<>();
        String sql = "SELECT d.id, d.product_id, d.meat_id, d.price_cents, p.name AS product_name, m.name AS meat_name "
                + "FROM dishes d JOIN products p ON p.id = d.product_id JOIN meats m ON m.id = d.meat_id "
                + "WHERE d.id = ? AND p.is_active AND m.is_active;";
        try (Connection conn = new ConnectionPostgres().open();
                PreparedStatement pstm = conn.prepareStatement(sql)) {
            for (UUID id : ids) {
                pstm.setObject(1, id);
                try (ResultSet rs = pstm.executeQuery()) {
                    if (rs.next()) {
                        platillos.put(id, leer(rs));
                    }
                }
            }
        }
        return platillos;
    }

    private Dish leer(ResultSet rs) throws SQLException {
        return new Dish(
                rs.getString("id"),
                rs.getString("product_id"),
                rs.getString("meat_id"),
                OrderRules.nombrePlatillo(rs.getString("product_name"), rs.getString("meat_name")),
                rs.getInt("price_cents"));
    }
}
