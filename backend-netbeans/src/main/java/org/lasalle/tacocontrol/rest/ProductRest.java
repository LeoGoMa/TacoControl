package org.lasalle.tacocontrol.rest;

import jakarta.ws.rs.Consumes;
import jakarta.ws.rs.GET;
import jakarta.ws.rs.PATCH;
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
    public Response getTodos() {
        try {
            return Respuestas.ok(new ProductController().getTodos());
        } catch (Exception e) {
            e.printStackTrace();
            return Respuestas.error(Response.Status.INTERNAL_SERVER_ERROR, "No se pudieron consultar los productos");
        }
    }

    @Path("{id}")
    @PATCH
    @Consumes(MediaType.APPLICATION_JSON)
    @Produces(MediaType.APPLICATION_JSON)
    public Response cambiarActivo(@PathParam("id") String id, String cuerpo) {
        if (!OrderRules.esUuid(id)) {
            return Respuestas.error(Response.Status.BAD_REQUEST, "id inválido");
        }
        Boolean activo = Respuestas.leerActivo(cuerpo);
        if (activo == null) {
            return Respuestas.error(Response.Status.BAD_REQUEST, "isActive debe ser true o false");
        }
        try {
            Product producto = new ProductController().cambiarActivo(UUID.fromString(id), activo);
            if (producto == null) {
                return Respuestas.error(Response.Status.NOT_FOUND, "Producto no encontrado");
            }
            return Respuestas.ok(producto);
        } catch (Exception e) {
            e.printStackTrace();
            return Respuestas.error(Response.Status.INTERNAL_SERVER_ERROR, "No se pudo cambiar el producto");
        }
    }
}
