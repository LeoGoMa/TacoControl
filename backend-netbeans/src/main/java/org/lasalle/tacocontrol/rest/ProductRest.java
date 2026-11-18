package org.lasalle.tacocontrol.rest;

import jakarta.ws.rs.GET;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.PathParam;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import java.util.UUID;
import org.lasalle.tacocontrol.controller.OrderRules;
import org.lasalle.tacocontrol.controller.ProductController;
import org.lasalle.tacocontrol.model.Product;

@Path("api/products")
public class ProductRest {

    @GET
    @Produces(MediaType.APPLICATION_JSON)
    public Response getActivos() {
        try {
            return Respuestas.ok(new ProductController().getActivos());
        } catch (Exception e) {
            e.printStackTrace();
            return Respuestas.error(Response.Status.INTERNAL_SERVER_ERROR, "No se pudieron consultar los productos");
        }
    }

    @Path("{id}")
    @GET
    @Produces(MediaType.APPLICATION_JSON)
    public Response getPorId(@PathParam("id") String id) {
        if (!OrderRules.esUuid(id)) {
            return Respuestas.error(Response.Status.BAD_REQUEST, "id inválido");
        }
        try {
            Product producto = new ProductController().getPorId(UUID.fromString(id));
            if (producto == null) {
                return Respuestas.error(Response.Status.NOT_FOUND, "Producto no encontrado");
            }
            return Respuestas.ok(producto);
        } catch (Exception e) {
            e.printStackTrace();
            return Respuestas.error(Response.Status.INTERNAL_SERVER_ERROR, "No se pudieron consultar los productos");
        }
    }
}
