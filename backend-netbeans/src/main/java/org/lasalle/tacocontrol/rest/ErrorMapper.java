package org.lasalle.tacocontrol.rest;

import jakarta.ws.rs.WebApplicationException;
import jakarta.ws.rs.core.Response;
import jakarta.ws.rs.ext.ExceptionMapper;
import jakarta.ws.rs.ext.Provider;

@Provider
public class ErrorMapper implements ExceptionMapper<WebApplicationException> {

    @Override
    public Response toResponse(WebApplicationException e) {
        int codigo = e.getResponse().getStatus();
        String mensaje = switch (codigo) {
            case 404 -> "Ruta no encontrada";
            case 405 -> "Método no permitido";
            case 415 -> "Tipo de contenido no soportado: usa application/json";
            default -> e.getMessage();
        };
        return Respuestas.error(Response.Status.fromStatusCode(codigo), mensaje);
    }
}
