package org.lasalle.tacocontrol.rest;

import jakarta.ws.rs.GET;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.core.MediaType;
import jakarta.ws.rs.core.Response;
import java.sql.Connection;
import java.sql.Statement;
import org.lasalle.tacocontrol.connection.ConnectionPostgres;

@Path("health")
public class HealthRest {

    @GET
    @Produces(MediaType.APPLICATION_JSON)
    public Response health() {
        try (Connection conn = new ConnectionPostgres().open();
                Statement st = conn.createStatement()) {
            st.execute("SELECT 1");
            return Response.ok("""
                    {"status":"ok","database":"ok"}
                    """).build();
        } catch (Exception e) {
            e.printStackTrace();
            return Response.status(Response.Status.SERVICE_UNAVAILABLE).entity("""
                    {"status":"error","database":"error"}
                    """).build();
        }
    }
}
