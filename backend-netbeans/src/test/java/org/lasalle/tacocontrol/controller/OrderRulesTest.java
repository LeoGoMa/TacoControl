package org.lasalle.tacocontrol.controller;

import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.lasalle.tacocontrol.model.Dish;
import org.lasalle.tacocontrol.model.NewOrderItem;
import org.lasalle.tacocontrol.model.NewOrderRequest;
import org.lasalle.tacocontrol.model.Order;
import org.lasalle.tacocontrol.model.OrderItem;
import static org.junit.jupiter.api.Assertions.*;

class OrderRulesTest {

    private static final String TACO_PASTOR = "0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d01";
    private static final String TORTA_BISTEC = "0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d14";
    private static final String TACO_SUADERO = "0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5d03";
    private static final String ID_PEDIDO = "7c1d2e3f-4a5b-4c6d-8e7f-9a0b1c2d3e4f";

    private static NewOrderItem item(String dishId, int quantity) {
        return new NewOrderItem(dishId, quantity);
    }

    private static NewOrderRequest pedido(String cliente, NewOrderItem... items) {
        return new NewOrderRequest(ID_PEDIDO, cliente, List.of(items));
    }

    private static Map<UUID, Dish> platillos(int precioTacoPastor) {
        return Map.of(
                UUID.fromString(TACO_PASTOR), new Dish(TACO_PASTOR, "0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c01",
                        "0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b01", "Taco de pastor", precioTacoPastor),
                UUID.fromString(TORTA_BISTEC), new Dish(TORTA_BISTEC, "0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5c05",
                        "0b6f3c2e-5a41-4c1e-9d3a-1f2e3d4c5b02", "Torta de bistec", 6500));
    }

    private static void revisarLinea(OrderItem linea, String dishId, String nombre, int precio, int cantidad, int total) {
        assertEquals(dishId, linea.getDishId());
        assertEquals(nombre, linea.getDishName());
        assertEquals(precio, linea.getUnitPriceCents());
        assertEquals(cantidad, linea.getQuantity());
        assertEquals(total, linea.getLineTotalCents());
    }

    @Test
    void validarAceptaPedidoCorrecto() {
        assertNull(OrderRules.validar(pedido("Mesa 3", item(TACO_PASTOR, 2), item(TORTA_BISTEC, 1))));
    }

    @Test
    void validarRechazaCuerpoNulo() {
        assertEquals("El cuerpo debe ser un JSON válido", OrderRules.validar(null));
    }

    @Test
    void validarRechazaIdAusenteOInvalido() {
        NewOrderRequest req = pedido("Mesa 3", item(TACO_PASTOR, 1));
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
        assertEquals("quantity debe estar entre 1 y 99", OrderRules.validar(pedido("Mesa 3", item(TACO_PASTOR, 0))));
        assertEquals("quantity debe estar entre 1 y 99", OrderRules.validar(pedido("Mesa 3", item(TACO_PASTOR, 100))));
        assertNull(OrderRules.validar(pedido("Mesa 3", item(TACO_PASTOR, 1))));
        assertNull(OrderRules.validar(pedido("Mesa 3", item(TACO_PASTOR, 99))));
    }

    @Test
    void validarRechazaDishIdInvalido() {
        assertEquals("dishId inválido: xyz", OrderRules.validar(pedido("Mesa 3", item("xyz", 1))));
        assertEquals("dishId inválido: 1-2-3-4-5", OrderRules.validar(pedido("Mesa 3", item("1-2-3-4-5", 1))));
        assertEquals("dishId inválido: null", OrderRules.validar(pedido("Mesa 3", item(null, 1))));
        assertEquals("dishId inválido: null", OrderRules.validar(new NewOrderRequest(ID_PEDIDO, "Mesa 3", Collections.singletonList(null))));
    }

    @Test
    void validarRechazaPlatilloRepetido() {
        String mensaje = OrderRules.validar(pedido("Mesa 3", item(TACO_PASTOR.toUpperCase(), 1), item(TACO_PASTOR, 2)));
        assertNotNull(mensaje);
        assertTrue(mensaje.startsWith("Platillo repetido en el pedido: "), mensaje);
    }

    @Test
    void validarRechazaClienteLargo() {
        assertEquals("customerName no puede exceder 60 caracteres", OrderRules.validar(pedido("a".repeat(61), item(TACO_PASTOR, 1))));
        assertNull(OrderRules.validar(pedido("a".repeat(60), item(TACO_PASTOR, 1))));
        assertNull(OrderRules.validar(pedido("a".repeat(59) + "🌮", item(TACO_PASTOR, 1))));
    }

    @Test
    void validarRechazaClienteConCaracterNulo() {
        assertEquals("customerName contiene un carácter no permitido", OrderRules.validar(pedido("Mesa \0 3", item(TACO_PASTOR, 1))));
    }

    @Test
    void normalizarClienteRecortaYVacioEsNull() {
        assertEquals("Mesa 3", OrderRules.normalizarCliente("  Mesa 3 "));
        assertNull(OrderRules.normalizarCliente("   "));
        assertNull(OrderRules.normalizarCliente(""));
        assertNull(OrderRules.normalizarCliente(null));
    }

    @Test
    void platillosNoDisponiblesDetectaAusente() {
        String ausente = TACO_SUADERO.toUpperCase();
        assertEquals("Platillo no disponible: " + ausente,
                OrderRules.platillosNoDisponibles(pedido("Mesa 3", item(TACO_PASTOR, 1), item(ausente, 1)), platillos(1800)));
        assertNull(OrderRules.platillosNoDisponibles(pedido("Mesa 3", item(TACO_PASTOR.toUpperCase(), 1), item(TORTA_BISTEC, 1)), platillos(1800)));
    }

    @Test
    void armarPedidoCalculaLineasYTotal() {
        NewOrderRequest req = pedido("  Mesa 3 ", item(TACO_PASTOR, 2), item(TORTA_BISTEC, 1));
        req.setId(ID_PEDIDO.toUpperCase());
        Order order = OrderRules.armarPedido(req, platillos(1800));

        assertEquals(ID_PEDIDO, order.getId());
        assertEquals("Mesa 3", order.getCustomerName());
        assertEquals("pending", order.getStatus());
        assertEquals(10100, order.getTotalCents());
        assertEquals(2, order.getItems().size());
        revisarLinea(order.getItems().get(0), TACO_PASTOR, "Taco de pastor", 1800, 2, 3600);
        revisarLinea(order.getItems().get(1), TORTA_BISTEC, "Torta de bistec", 6500, 1, 6500);
        assertNotEquals(order.getItems().get(0).getId(), order.getItems().get(1).getId());
    }

    @Test
    void armarPedidoIgnoraPreciosDelCliente() {
        Order order = OrderRules.armarPedido(pedido("Mesa 3", item(TACO_PASTOR, 2)), platillos(1900));

        revisarLinea(order.getItems().get(0), TACO_PASTOR, "Taco de pastor", 1900, 2, 3800);
        assertEquals(3800, order.getTotalCents());
    }

    @Test
    void mismoContenidoComparaClienteYCantidades() {
        Order existente = OrderRules.armarPedido(pedido("Mesa 3", item(TACO_PASTOR, 2), item(TORTA_BISTEC, 1)), platillos(1800));

        assertTrue(OrderRules.mismoContenido(existente, pedido("  Mesa 3 ", item(TORTA_BISTEC.toUpperCase(), 1), item(TACO_PASTOR, 2))));
        assertFalse(OrderRules.mismoContenido(existente, pedido("Mesa 3", item(TACO_PASTOR, 3), item(TORTA_BISTEC, 1))));
        assertFalse(OrderRules.mismoContenido(existente, pedido("Mesa 3", item(TACO_PASTOR, 2))));
        assertFalse(OrderRules.mismoContenido(existente, pedido("Mesa 3", item(TACO_PASTOR, 2), item(TORTA_BISTEC, 1), item(TACO_SUADERO, 1))));
        assertFalse(OrderRules.mismoContenido(existente, pedido("Mesa 4", item(TACO_PASTOR, 2), item(TORTA_BISTEC, 1))));
    }

    @Test
    void nombrePlatilloUneProductoYCarne() {
        assertEquals("Torta de pastor", OrderRules.nombrePlatillo("Torta", "Pastor"));
        assertEquals("Volcán de suadero", OrderRules.nombrePlatillo("Volcán", "Suadero"));
    }
}
