package org.lasalle.tacocontrol.rest;

import jakarta.ws.rs.GET;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import org.lasalle.tacocontrol.controller.BusinessTime;
import org.lasalle.tacocontrol.controller.SalesController;

@Path("api/sales")
public class SalesRest {

    @Path("today")
    @GET
    @Produces(MediaType.APPLICATION_JSON)
    public Response getVentasHoy() {
        try {
            return Respuestas.ok(new SalesController().getVentasHoy(BusinessTime.zona()));
        } catch (Exception e) {
            e.printStackTrace();
            return Respuestas.error(Response.Status.INTERNAL_SERVER_ERROR, "No se pudieron consultar las ventas");
        }
    }
}
