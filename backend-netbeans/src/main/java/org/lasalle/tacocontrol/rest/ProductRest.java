package org.lasalle.tacocontrol.rest;

import jakarta.ws.rs.GET;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.PathParam;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import java.util.UUID;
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
        try {
            UUID uuid = UUID.fromString(id);
            // fromString acepta formas cortas como "1-2-3-4-5"; solo vale la forma canónica
            if (!uuid.toString().equalsIgnoreCase(id)) {
                throw new IllegalArgumentException(id);
            }
            Product producto = new ProductController().getPorId(uuid);
            if (producto == null) {
                return Respuestas.error(Response.Status.NOT_FOUND, "Producto no encontrado");
            }
            return Respuestas.ok(producto);
        } catch (IllegalArgumentException e) {
            return Respuestas.error(Response.Status.BAD_REQUEST, "id inválido");
        } catch (Exception e) {
            e.printStackTrace();
            return Respuestas.error(Response.Status.INTERNAL_SERVER_ERROR, "No se pudieron consultar los productos");
        }
    }
}
