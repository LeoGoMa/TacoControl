package org.lasalle.tacocontrol.connection;

import java.sql.Connection;
import java.sql.DriverManager;

public class ConnectionPostgres {

    Connection conn;

    public Connection open() {
        String url = "jdbc:postgresql://" + variable("DB_HOST", "localhost") + ":" + variable("DB_PORT", "5432") + "/" + variable("DB_NAME", "tacocontrol");
        try {
            Class.forName("org.postgresql.Driver");
            conn = DriverManager.getConnection(url, System.getenv("DB_USER"), System.getenv("DB_PASSWORD"));
            return conn;
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    private String variable(String nombre, String porDefecto) {
        String valor = System.getenv(nombre);
        return valor == null || valor.isBlank() ? porDefecto : valor;
    }

    public void close() {
        if (conn != null) {
            try {
                conn.close();
            } catch (Exception e) {
                e.printStackTrace();
            }
        }
    }
}
