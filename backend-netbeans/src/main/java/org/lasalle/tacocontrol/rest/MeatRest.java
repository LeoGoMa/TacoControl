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
import org.lasalle.tacocontrol.controller.MeatController;
import org.lasalle.tacocontrol.controller.OrderRules;
import org.lasalle.tacocontrol.model.Meat;

@Path("api/meats")
public class MeatRest {

    @GET
    @Produces(MediaType.APPLICATION_JSON)
    public Response getTodas() {
        try {
            return Respuestas.ok(new MeatController().getTodas());
        } catch (Exception e) {
            e.printStackTrace();
            return Respuestas.error(Response.Status.INTERNAL_SERVER_ERROR, "No se pudieron consultar las carnes");
        }
    }

    @Path("{id}")
    @PATCH
    @Consumes(MediaType.APPLICATION_JSON)
    @Produces(MediaType.APPLICATION_JSON)
    public Response cambiarActiva(@PathParam("id") String id, String cuerpo) {
        if (!OrderRules.esUuid(id)) {
            return Respuestas.error(Response.Status.BAD_REQUEST, "id inválido");
        }
        Boolean activa = Respuestas.leerActivo(cuerpo);
        if (activa == null) {
            return Respuestas.error(Response.Status.BAD_REQUEST, "isActive debe ser true o false");
        }
        try {
            Meat carne = new MeatController().cambiarActiva(UUID.fromString(id), activa);
            if (carne == null) {
                return Respuestas.error(Response.Status.NOT_FOUND, "Carne no encontrada");
            }
            return Respuestas.ok(carne);
        } catch (Exception e) {
            e.printStackTrace();
            return Respuestas.error(Response.Status.INTERNAL_SERVER_ERROR, "No se pudo cambiar la carne");
        }
    }
}
