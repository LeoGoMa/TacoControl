package org.lasalle.tacocontrol.controller;

import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.lasalle.tacocontrol.model.NewOrderItem;
import org.lasalle.tacocontrol.model.NewOrderRequest;
import org.lasalle.tacocontrol.model.Order;
import org.lasalle.tacocontrol.model.OrderItem;
import org.lasalle.tacocontrol.model.Product;
import static org.junit.jupiter.api.Assertions.*;

class OrderRulesTest {

    private static final String PASTOR = "0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01";
    private static final String BISTEC = "0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02";
    private static final String CABEZA = "0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b09";
    private static final String ID_PEDIDO = "7c1d2e3f-4a5b-4c6d-8e7f-9a0b1c2d3e4f";

    private static NewOrderItem item(String productId, int quantity) {
        return new NewOrderItem(productId, quantity);
    }

    private static NewOrderRequest pedido(String cliente, NewOrderItem... items) {
        return new NewOrderRequest(ID_PEDIDO, cliente, List.of(items));
    }

    private static Map<UUID, Product> productos(int precioPastor) {
        return Map.of(
                UUID.fromString(PASTOR), new Product(PASTOR, "Pastor", precioPastor, true),
                UUID.fromString(BISTEC), new Product(BISTEC, "Bistec", 2200, true),
                UUID.fromString(CABEZA), new Product(CABEZA, "Cabeza", 2500, false));
    }

    private static void revisarLinea(OrderItem linea, String productId, String nombre, int precio, int cantidad, int total) {
        assertEquals(productId, linea.getProductId());
        assertEquals(nombre, linea.getProductName());
        assertEquals(precio, linea.getUnitPriceCents());
        assertEquals(cantidad, linea.getQuantity());
        assertEquals(total, linea.getLineTotalCents());
    }

    @Test
    void validarAceptaPedidoCorrecto() {
        assertNull(OrderRules.validar(pedido("Mesa 3", item(PASTOR, 2), item(BISTEC, 1))));
    }

    @Test
    void validarRechazaCuerpoNulo() {
        assertEquals("El cuerpo debe ser un JSON válido", OrderRules.validar(null));
    }

    @Test
    void validarRechazaIdAusenteOInvalido() {
        NewOrderRequest req = pedido("Mesa 3", item(PASTOR, 1));
        req.setId(null);
        assertEquals("id es obligatorio y debe ser un UUID", OrderRules.validar(req));
        req.setId("abc");
        assertEquals("id es obligatorio y debe ser un UUID", OrderRules.validar(req));
        req.setId("1-2-3-4-5");
        assertEquals("id es obligatorio y debe ser un UUID", OrderRules.validar(req));
    }

    @Test
    void validarRechazaSinArticulos() {
        NewOrderRequest req = pedido("Mesa 3");
        assertEquals("El pedido debe tener al menos un artículo", OrderRules.validar(req));
        req.setItems(null);
        assertEquals("El pedido debe tener al menos un artículo", OrderRules.validar(req));
    }

    @Test
    void validarRechazaCantidadFueraDeRango() {
        assertEquals("quantity debe estar entre 1 y 99", OrderRules.validar(pedido("Mesa 3", item(PASTOR, 0))));
        assertEquals("quantity debe estar entre 1 y 99", OrderRules.validar(pedido("Mesa 3", item(PASTOR, 100))));
        assertNull(OrderRules.validar(pedido("Mesa 3", item(PASTOR, 1))));
        assertNull(OrderRules.validar(pedido("Mesa 3", item(PASTOR, 99))));
    }

    @Test
    void validarRechazaProductIdInvalido() {
        assertEquals("productId inválido: xyz", OrderRules.validar(pedido("Mesa 3", item("xyz", 1))));
        assertEquals("productId inválido: 1-2-3-4-5", OrderRules.validar(pedido("Mesa 3", item("1-2-3-4-5", 1))));
        assertEquals("productId inválido: null", OrderRules.validar(pedido("Mesa 3", item(null, 1))));
        assertEquals("productId inválido: null", OrderRules.validar(new NewOrderRequest(ID_PEDIDO, "Mesa 3", Collections.singletonList(null))));
    }

    @Test
    void validarRechazaProductoRepetido() {
        String mensaje = OrderRules.validar(pedido("Mesa 3", item(PASTOR.toUpperCase(), 1), item(PASTOR, 2)));
        assertNotNull(mensaje);
        assertTrue(mensaje.startsWith("Producto repetido en el pedido: "), mensaje);
    }

    @Test
    void validarRechazaClienteLargo() {
        assertEquals("customerName no puede exceder 60 caracteres", OrderRules.validar(pedido("a".repeat(61), item(PASTOR, 1))));
        assertNull(OrderRules.validar(pedido("a".repeat(60), item(PASTOR, 1))));
        assertNull(OrderRules.validar(pedido("a".repeat(59) + "🌮", item(PASTOR, 1))));
    }

    @Test
    void validarRechazaClienteConCaracterNulo() {
        assertEquals("customerName contiene un carácter no permitido", OrderRules.validar(pedido("Mesa \0 3", item(PASTOR, 1))));
    }

    @Test
    void normalizarClienteRecortaYVacioEsNull() {
        assertEquals("Mesa 3", OrderRules.normalizarCliente("  Mesa 3 "));
        assertNull(OrderRules.normalizarCliente("   "));
        assertNull(OrderRules.normalizarCliente(""));
        assertNull(OrderRules.normalizarCliente(null));
    }

    @Test
    void productosNoDisponiblesDetectaInexistenteEInactivo() {
        String otro = "0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b99";
        assertEquals("Producto no disponible: " + otro, OrderRules.productosNoDisponibles(pedido("Mesa 3", item(otro, 1)), productos(1800)));
        assertEquals("Producto no disponible: " + CABEZA, OrderRules.productosNoDisponibles(pedido("Mesa 3", item(CABEZA, 1)), productos(1800)));
        assertNull(OrderRules.productosNoDisponibles(pedido("Mesa 3", item(PASTOR, 1)), productos(1800)));
    }

    @Test
    void armarPedidoCalculaLineasYTotal() {
        NewOrderRequest req = pedido("  Mesa 3 ", item(PASTOR, 2), item(BISTEC, 1));
        req.setId(ID_PEDIDO.toUpperCase());
        Order order = OrderRules.armarPedido(req, productos(1800));

        assertEquals(ID_PEDIDO, order.getId());
        assertEquals("Mesa 3", order.getCustomerName());
        assertEquals("pending", order.getStatus());
        assertEquals(5800, order.getTotalCents());
        assertEquals(2, order.getItems().size());
        revisarLinea(order.getItems().get(0), PASTOR, "Pastor", 1800, 2, 3600);
        revisarLinea(order.getItems().get(1), BISTEC, "Bistec", 2200, 1, 2200);
        assertNotEquals(order.getItems().get(0).getId(), order.getItems().get(1).getId());
    }

    @Test
    void armarPedidoIgnoraPreciosDelCliente() {
        Order order = OrderRules.armarPedido(pedido("Mesa 3", item(PASTOR, 2)), productos(1900));

        revisarLinea(order.getItems().get(0), PASTOR, "Pastor", 1900, 2, 3800);
        assertEquals(3800, order.getTotalCents());
    }

    @Test
    void mismoContenidoComparaClienteYCantidades() {
        Order existente = OrderRules.armarPedido(pedido("Mesa 3", item(PASTOR, 2), item(BISTEC, 1)), productos(1800));

        assertTrue(OrderRules.mismoContenido(existente, pedido("  Mesa 3 ", item(BISTEC.toUpperCase(), 1), item(PASTOR, 2))));
        assertFalse(OrderRules.mismoContenido(existente, pedido("Mesa 3", item(PASTOR, 3), item(BISTEC, 1))));
        assertFalse(OrderRules.mismoContenido(existente, pedido("Mesa 3", item(PASTOR, 2))));
        assertFalse(OrderRules.mismoContenido(existente, pedido("Mesa 3", item(PASTOR, 2), item(BISTEC, 1), item(CABEZA, 1))));
        assertFalse(OrderRules.mismoContenido(existente, pedido("Mesa 4", item(PASTOR, 2), item(BISTEC, 1))));
    }
}
