package org.lasalle.tacocontrol.controller;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.lasalle.tacocontrol.connection.ConnectionPostgres;
import org.lasalle.tacocontrol.model.Order;
import org.lasalle.tacocontrol.model.OrderItem;

public class OrderController {

    public List<Order> getPedidos(String status) throws SQLException {
        if (status == null) {
            return consultar("", null);
        }
        return consultar("WHERE o.status = ? ", status);
    }

    public Order getPedido(UUID id) throws SQLException {
        List<Order> lista = consultar("WHERE o.id = ? ", id);
        return lista.isEmpty() ? null : lista.get(0);
    }

    public void insertar(Order pedido) throws SQLException {
        String sqlPedido = "INSERT INTO orders (id, customer_name, status, total_cents) VALUES (?, ?, ?, ?);";
        String sqlArticulo = "INSERT INTO order_items (id, order_id, product_id, product_name_snapshot, unit_price_cents, quantity, line_total_cents) VALUES (?, ?, ?, ?, ?, ?, ?);";
        UUID id = UUID.fromString(pedido.getId());
        try (Connection conn = new ConnectionPostgres().open()) {
            conn.setAutoCommit(false);
            try (PreparedStatement pstmPedido = conn.prepareStatement(sqlPedido);
                    PreparedStatement pstmArticulo = conn.prepareStatement(sqlArticulo)) {
                pstmPedido.setObject(1, id);
                pstmPedido.setString(2, pedido.getCustomerName());
                pstmPedido.setString(3, pedido.getStatus());
                pstmPedido.setInt(4, pedido.getTotalCents());
                pstmPedido.executeUpdate();
                for (OrderItem item : pedido.getItems()) {
                    pstmArticulo.setObject(1, UUID.fromString(item.getId()));
                    pstmArticulo.setObject(2, id);
                    pstmArticulo.setObject(3, UUID.fromString(item.getProductId()));
                    pstmArticulo.setString(4, item.getProductName());
                    pstmArticulo.setInt(5, item.getUnitPriceCents());
                    pstmArticulo.setInt(6, item.getQuantity());
                    pstmArticulo.setInt(7, item.getLineTotalCents());
                    pstmArticulo.executeUpdate();
                }
                conn.commit();
            } catch (Exception e) {
                conn.rollback();
                throw e;
            }
        }
    }

    public Order cambiarEstado(UUID id, String estado) throws SQLException {
        // Si ya estaba entregado no se toca, así conserva su delivered_at y no cuenta doble en ventas
        String sql = "delivered".equals(estado)
                ? "UPDATE orders SET status = 'delivered', delivered_at = now() WHERE id = ? AND status <> 'delivered';"
                : "UPDATE orders SET status = 'pending', delivered_at = NULL WHERE id = ?;";
        try (Connection conn = new ConnectionPostgres().open();
                PreparedStatement pstm = conn.prepareStatement(sql)) {
            pstm.setObject(1, id);
            pstm.executeUpdate();
        }
        return getPedido(id);
    }

    private List<Order> consultar(String filtro, Object valor) throws SQLException {
        Map<UUID, Order> pedidos = new LinkedHashMap<>();
        ZoneId zona = BusinessTime.zona();
        String sql = "SELECT o.id, o.customer_name, o.status, o.total_cents, o.created_at, o.delivered_at, "
                + "i.id AS item_id, i.product_id, i.product_name_snapshot, i.unit_price_cents, i.quantity, i.line_total_cents "
                + "FROM orders o JOIN order_items i ON i.order_id = o.id "
                + filtro
                + "ORDER BY o.created_at DESC, o.id, i.product_name_snapshot;";
        try (Connection conn = new ConnectionPostgres().open();
                PreparedStatement pstm = conn.prepareStatement(sql)) {
            if (valor != null) {
                pstm.setObject(1, valor);
            }
            try (ResultSet rs = pstm.executeQuery()) {
                while (rs.next()) {
                    UUID id = rs.getObject("id", UUID.class);
                    Order pedido = pedidos.get(id);
                    if (pedido == null) {
                        pedido = new Order(
                                id.toString(),
                                rs.getString("customer_name"),
                                rs.getString("status"),
                                rs.getInt("total_cents"),
                                BusinessTime.iso(rs.getObject("created_at", OffsetDateTime.class), zona),
                                BusinessTime.iso(rs.getObject("delivered_at", OffsetDateTime.class), zona),
                                new ArrayList<>());
                        pedidos.put(id, pedido);
                    }
                    pedido.getItems().add(new OrderItem(
                            rs.getString("item_id"),
                            rs.getString("product_id"),
                            rs.getString("product_name_snapshot"),
                            rs.getInt("unit_price_cents"),
                            rs.getInt("quantity"),
                            rs.getInt("line_total_cents")));
                }
            }
        }
        return new ArrayList<>(pedidos.values());
    }
}
