package org.lasalle.tacocontrol.controller;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.UUID;
import org.lasalle.tacocontrol.model.NewOrderItem;
import org.lasalle.tacocontrol.model.NewOrderRequest;
import org.lasalle.tacocontrol.model.Order;
import org.lasalle.tacocontrol.model.OrderItem;
import org.lasalle.tacocontrol.model.Product;

public class OrderRules {

    public static String validar(NewOrderRequest req) {
        if (req == null) {
            return "El cuerpo debe ser un JSON válido";
        }
        if (!esUuid(req.getId())) {
            return "id es obligatorio y debe ser un UUID";
        }
        String cliente = normalizarCliente(req.getCustomerName());
        // Postgres cuenta code points, no unidades UTF-16
        if (cliente != null && cliente.codePointCount(0, cliente.length()) > 60) {
            return "customerName no puede exceder 60 caracteres";
        }
        // Postgres no acepta el carácter nulo en un texto y respondería con error 500
        if (cliente != null && cliente.indexOf('\0') >= 0) {
            return "customerName contiene un carácter no permitido";
        }
        if (req.getItems() == null || req.getItems().isEmpty()) {
            return "El pedido debe tener al menos un artículo";
        }
        Set<UUID> vistos = new HashSet<>();
        for (NewOrderItem item : req.getItems()) {
            String productId = item == null ? null : item.getProductId();
            if (!esUuid(productId)) {
                return "productId inválido: " + productId;
            }
            if (item.getQuantity() < 1 || item.getQuantity() > 99) {
                return "quantity debe estar entre 1 y 99";
            }
            if (!vistos.add(UUID.fromString(productId))) {
                return "Producto repetido en el pedido: " + productId;
            }
        }
        return null;
    }

    public static String normalizarCliente(String nombre) {
        if (nombre == null || nombre.isBlank()) {
            return null;
        }
        return nombre.strip();
    }

    public static String productosNoDisponibles(NewOrderRequest req, Map<UUID, Product> productos) {
        for (NewOrderItem item : req.getItems()) {
            Product producto = productos.get(UUID.fromString(item.getProductId()));
            if (producto == null || !producto.isActive()) {
                return "Producto no disponible: " + item.getProductId();
            }
        }
        return null;
    }

    public static Order armarPedido(NewOrderRequest req, Map<UUID, Product> productos) {
        List<OrderItem> lineas = new ArrayList<>();
        int total = 0;
        for (NewOrderItem item : req.getItems()) {
            UUID productId = UUID.fromString(item.getProductId());
            Product producto = productos.get(productId);
            int totalLinea = producto.getPriceCents() * item.getQuantity();
            lineas.add(new OrderItem(UUID.randomUUID().toString(), productId.toString(), producto.getName(),
                    producto.getPriceCents(), item.getQuantity(), totalLinea));
            total += totalLinea;
        }
        return new Order(UUID.fromString(req.getId()).toString(), normalizarCliente(req.getCustomerName()),
                "pending", total, null, null, lineas);
    }

    public static boolean mismoContenido(Order existente, NewOrderRequest req) {
        Map<UUID, Integer> guardado = new HashMap<>();
        for (OrderItem item : existente.getItems()) {
            guardado.put(UUID.fromString(item.getProductId()), item.getQuantity());
        }
        Map<UUID, Integer> recibido = new HashMap<>();
        for (NewOrderItem item : req.getItems()) {
            recibido.put(UUID.fromString(item.getProductId()), item.getQuantity());
        }
        return Objects.equals(normalizarCliente(existente.getCustomerName()), normalizarCliente(req.getCustomerName()))
                && guardado.equals(recibido);
    }

    public static boolean esUuid(String texto) {
        if (texto == null) {
            return false;
        }
        try {
            // fromString acepta formas cortas como "1-2-3-4-5"; solo vale la forma canónica
            return UUID.fromString(texto).toString().equalsIgnoreCase(texto);
        } catch (IllegalArgumentException e) {
            return false;
        }
    }
}
