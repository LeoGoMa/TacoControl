package org.lasalle.tacocontrol.rest;

import com.google.gson.JsonParseException;
import jakarta.ws.rs.Consumes;
import jakarta.ws.rs.GET;
import jakarta.ws.rs.PATCH;
import jakarta.ws.rs.POST;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.PathParam;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.QueryParam;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import java.sql.SQLException;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import org.lasalle.tacocontrol.controller.OrderController;
import org.lasalle.tacocontrol.controller.OrderRules;
import org.lasalle.tacocontrol.controller.ProductController;
import org.lasalle.tacocontrol.model.NewOrderItem;
import org.lasalle.tacocontrol.model.NewOrderRequest;
import org.lasalle.tacocontrol.model.Order;
import org.lasalle.tacocontrol.model.Product;

@Path("api/orders")
public class OrderRest {

    @GET
    @Produces(MediaType.APPLICATION_JSON)
    public Response getPedidos(@QueryParam("status") String status) {
        if (status != null && !status.equals("pending") && !status.equals("delivered")) {
            return Respuestas.error(Response.Status.BAD_REQUEST, "status debe ser pending o delivered");
        }
        try {
            return Respuestas.ok(new OrderController().getPedidos(status));
        } catch (Exception e) {
            e.printStackTrace();
            return Respuestas.error(Response.Status.INTERNAL_SERVER_ERROR, "No se pudieron consultar los pedidos");
        }
    }

    @Path("{id}")
    @GET
    @Produces(MediaType.APPLICATION_JSON)
    public Response getPedido(@PathParam("id") String id) {
        if (!OrderRules.esUuid(id)) {
            return Respuestas.error(Response.Status.BAD_REQUEST, "id inválido");
        }
        try {
            Order pedido = new OrderController().getPedido(UUID.fromString(id));
            if (pedido == null) {
                return Respuestas.error(Response.Status.NOT_FOUND, "Pedido no encontrado");
            }
            return Respuestas.ok(pedido);
        } catch (Exception e) {
            e.printStackTrace();
            return Respuestas.error(Response.Status.INTERNAL_SERVER_ERROR, "No se pudieron consultar los pedidos");
        }
    }

    @Path("{id}/status")
    @PATCH
    @Consumes(MediaType.APPLICATION_JSON)
    @Produces(MediaType.APPLICATION_JSON)
    public Response cambiarEstado(@PathParam("id") String id, String cuerpo) {
        if (!OrderRules.esUuid(id)) {
            return Respuestas.error(Response.Status.BAD_REQUEST, "id inválido");
        }
        String estado;
        try {
            Order cambio = Respuestas.GSON.fromJson(cuerpo, Order.class);
            estado = cambio == null ? null : cambio.getStatus();
        } catch (JsonParseException e) {
            estado = null;
        }
        if (!"pending".equals(estado) && !"delivered".equals(estado)) {
            return Respuestas.error(Response.Status.BAD_REQUEST, "status debe ser pending o delivered");
        }
        try {
            Order pedido = new OrderController().cambiarEstado(UUID.fromString(id), estado);
            if (pedido == null) {
                return Respuestas.error(Response.Status.NOT_FOUND, "Pedido no encontrado");
            }
            return Respuestas.ok(pedido);
        } catch (Exception e) {
            e.printStackTrace();
            return Respuestas.error(Response.Status.INTERNAL_SERVER_ERROR, "No se pudo cambiar el estado del pedido");
        }
    }

    @POST
    @Consumes(MediaType.APPLICATION_JSON)
    @Produces(MediaType.APPLICATION_JSON)
    public Response crear(String cuerpo) {
        NewOrderRequest req;
        try {
            req = Respuestas.GSON.fromJson(cuerpo, NewOrderRequest.class);
        } catch (JsonParseException e) {
            return Respuestas.error(Response.Status.BAD_REQUEST, "El cuerpo debe ser un JSON válido");
        }
        String mensaje = OrderRules.validar(req);
        if (mensaje != null) {
            return Respuestas.error(Response.Status.BAD_REQUEST, mensaje);
        }
        UUID id = UUID.fromString(req.getId());
        OrderController controller = new OrderController();
        try {
            Order guardado = controller.getPedido(id);
            if (guardado != null) {
                return yaRegistrado(guardado, req);
            }
            Set<UUID> ids = new HashSet<>();
            for (NewOrderItem item : req.getItems()) {
                ids.add(UUID.fromString(item.getProductId()));
            }
            Map<UUID, Product> productos = new ProductController().getPorIds(ids);
            mensaje = OrderRules.productosNoDisponibles(req, productos);
            if (mensaje != null) {
                return Respuestas.error(Response.Status.BAD_REQUEST, mensaje);
            }
            try {
                controller.insertar(OrderRules.armarPedido(req, productos));
            } catch (SQLException e) {
                // 23505: otra petición con el mismo id se guardó primero
                guardado = "23505".equals(e.getSQLState()) ? controller.getPedido(id) : null;
                if (guardado == null) {
                    throw e;
                }
                return yaRegistrado(guardado, req);
            }
            return Respuestas.creado(controller.getPedido(id));
        } catch (Exception e) {
            e.printStackTrace();
            return Respuestas.error(Response.Status.INTERNAL_SERVER_ERROR, "No se pudo registrar el pedido");
        }
    }

    private Response yaRegistrado(Order guardado, NewOrderRequest req) {
        if (OrderRules.mismoContenido(guardado, req)) {
            return Respuestas.ok(guardado);
        }
        return Respuestas.error(Response.Status.CONFLICT, "Ya existe un pedido con ese id y contenido distinto");
    }
}
