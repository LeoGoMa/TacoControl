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
import org.lasalle.tacocontrol.model.Product;

public class ProductController {

    public List<Product> getActivos() throws SQLException {
        List<Product> lista = new ArrayList<>();
        String sql = "SELECT * FROM products WHERE is_active ORDER BY name;";
        try (Connection conn = new ConnectionPostgres().open();
                PreparedStatement pstm = conn.prepareStatement(sql);
                ResultSet rs = pstm.executeQuery()) {
            while (rs.next()) {
                lista.add(leer(rs));
            }
        }
        return lista;
    }

    public Product getPorId(UUID id) throws SQLException {
        String sql = "SELECT * FROM products WHERE id = ?;";
        try (Connection conn = new ConnectionPostgres().open();
                PreparedStatement pstm = conn.prepareStatement(sql)) {
            pstm.setObject(1, id);
            try (ResultSet rs = pstm.executeQuery()) {
                return rs.next() ? leer(rs) : null;
            }
        }
    }

    public Map<UUID, Product> getPorIds(Set<UUID> ids) throws SQLException {
        Map<UUID, Product> productos = new HashMap<>();
        String sql = "SELECT * FROM products WHERE id = ?;";
        try (Connection conn = new ConnectionPostgres().open();
                PreparedStatement pstm = conn.prepareStatement(sql)) {
            for (UUID id : ids) {
                pstm.setObject(1, id);
                try (ResultSet rs = pstm.executeQuery()) {
                    if (rs.next()) {
                        productos.put(id, leer(rs));
                    }
                }
            }
        }
        return productos;
    }

    private Product leer(ResultSet rs) throws SQLException {
        return new Product(
                rs.getString("id"),
                rs.getString("name"),
                rs.getInt("price_cents"),
                rs.getBoolean("is_active"));
    }
}
