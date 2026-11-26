package org.lasalle.tacocontrol.controller;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import org.lasalle.tacocontrol.connection.ConnectionPostgres;
import org.lasalle.tacocontrol.model.Product;

public class ProductController {

    public List<Product> getTodos() throws SQLException {
        List<Product> lista = new ArrayList<>();
        String sql = "SELECT * FROM products ORDER BY name;";
        try (Connection conn = new ConnectionPostgres().open();
                PreparedStatement pstm = conn.prepareStatement(sql);
                ResultSet rs = pstm.executeQuery()) {
            while (rs.next()) {
                lista.add(leer(rs));
            }
        }
        return lista;
    }

    public Product cambiarActivo(UUID id, boolean activo) throws SQLException {
        String sql = "UPDATE products SET is_active = ? WHERE id = ? RETURNING *;";
        try (Connection conn = new ConnectionPostgres().open();
                PreparedStatement pstm = conn.prepareStatement(sql)) {
            pstm.setBoolean(1, activo);
            pstm.setObject(2, id);
            try (ResultSet rs = pstm.executeQuery()) {
                return rs.next() ? leer(rs) : null;
            }
        }
    }

    private Product leer(ResultSet rs) throws SQLException {
        return new Product(
                rs.getString("id"),
                rs.getString("name"),
                rs.getBoolean("is_active"));
    }
}
