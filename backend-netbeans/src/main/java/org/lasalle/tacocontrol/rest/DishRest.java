package org.lasalle.tacocontrol.rest;

import jakarta.ws.rs.GET;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import org.lasalle.tacocontrol.controller.DishController;

@Path("api/dishes")
public class DishRest {

    @GET
    @Produces(MediaType.APPLICATION_JSON)
    public Response getTodos() {
        try {
            return Respuestas.ok(new DishController().getTodos());
        } catch (Exception e) {
            e.printStackTrace();
            return Respuestas.error(Response.Status.INTERNAL_SERVER_ERROR, "No se pudieron consultar los platillos");
        }
    }
}
