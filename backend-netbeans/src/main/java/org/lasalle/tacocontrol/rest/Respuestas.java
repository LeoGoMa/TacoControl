package org.lasalle.tacocontrol.rest;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import java.util.Collections;

public class Respuestas {

    public static final Gson GSON = new GsonBuilder().serializeNulls().create();

    public static Response ok(Object o) {
        return Response.ok(GSON.toJson(o), MediaType.APPLICATION_JSON).build();
    }

    public static Response creado(Object o) {
        return Response.status(Response.Status.CREATED).entity(GSON.toJson(o)).type(MediaType.APPLICATION_JSON).build();
    }

    public static Response error(Response.Status s, String mensaje) {
        return Response.status(s).entity(GSON.toJson(Collections.singletonMap("error", mensaje))).type(MediaType.APPLICATION_JSON).build();
    }
}
