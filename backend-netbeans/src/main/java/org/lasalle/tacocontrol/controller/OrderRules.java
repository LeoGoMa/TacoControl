package org.lasalle.tacocontrol.controller;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.UUID;
import org.lasalle.tacocontrol.model.Dish;
import org.lasalle.tacocontrol.model.NewOrderItem;
import org.lasalle.tacocontrol.model.NewOrderRequest;
import org.lasalle.tacocontrol.model.Order;
import org.lasalle.tacocontrol.model.OrderItem;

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
            String dishId = item == null ? null : item.getDishId();
            if (!esUuid(dishId)) {
                return "dishId inválido: " + dishId;
            }
            if (item.getQuantity() < 1 || item.getQuantity() > 99) {
                return "quantity debe estar entre 1 y 99";
            }
            if (!vistos.add(UUID.fromString(dishId))) {
                return "Platillo repetido en el pedido: " + dishId;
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

    public static String platillosNoDisponibles(NewOrderRequest req, Map<UUID, Dish> disponibles) {
        for (NewOrderItem item : req.getItems()) {
            if (!disponibles.containsKey(UUID.fromString(item.getDishId()))) {
                return "Platillo no disponible: " + item.getDishId();
            }
        }
        return null;
    }

    public static Order armarPedido(NewOrderRequest req, Map<UUID, Dish> platillos) {
        List<OrderItem> lineas = new ArrayList<>();
        int total = 0;
        for (NewOrderItem item : req.getItems()) {
            UUID dishId = UUID.fromString(item.getDishId());
            Dish platillo = platillos.get(dishId);
            int totalLinea = platillo.getPriceCents() * item.getQuantity();
            lineas.add(new OrderItem(UUID.randomUUID().toString(), dishId.toString(), platillo.getName(),
                    platillo.getPriceCents(), item.getQuantity(), totalLinea));
            total += totalLinea;
        }
        return new Order(UUID.fromString(req.getId()).toString(), normalizarCliente(req.getCustomerName()),
                "pending", total, null, null, lineas);
    }

    public static boolean mismoContenido(Order existente, NewOrderRequest req) {
        Map<UUID, Integer> guardado = new HashMap<>();
        for (OrderItem item : existente.getItems()) {
            guardado.put(UUID.fromString(item.getDishId()), item.getQuantity());
        }
        Map<UUID, Integer> recibido = new HashMap<>();
        for (NewOrderItem item : req.getItems()) {
            recibido.put(UUID.fromString(item.getDishId()), item.getQuantity());
        }
        return Objects.equals(normalizarCliente(existente.getCustomerName()), normalizarCliente(req.getCustomerName()))
                && guardado.equals(recibido);
    }

    public static String nombrePlatillo(String producto, String carne) {
        return producto + " de " + carne.toLowerCase(Locale.ROOT);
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
