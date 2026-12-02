
package conexion;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

public class Conexion {

    private static final Properties propiedades = new Properties();

    static {
        try (InputStream archivo = Conexion.class
                .getClassLoader()
                .getResourceAsStream("config_database/database.properties")) {

            if (archivo == null) {
                throw new IOException(
                    "No se encontró config_database/database.properties"
                );
            }

            propiedades.load(archivo);

        } catch (IOException e) {
            throw new ExceptionInInitializerError(
                "Error al cargar la configuración de MySQL: "
                + e.getMessage()
            );
        }
    }

    public static Connection obtenerConexion() throws SQLException {

        String url = propiedades.getProperty("db.url");
        String usuario = propiedades.getProperty("db.user");
        String password = propiedades.getProperty("db.password");

        if (url == null || usuario == null || password == null) {
            throw new SQLException(
                "Faltan propiedades en database.properties."
            );
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException(
                "No se encontró MySQL Connector/J en la aplicación.",
                e
            );
        }

        return DriverManager.getConnection(url, usuario, password);
    }
}
