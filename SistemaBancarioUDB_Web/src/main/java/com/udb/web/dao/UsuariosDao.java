
package com.udb.web.dao;

import com.udb.web.beans.Usuario;
import com.udb.web.seguridad.PasswordUtil;
import conexion.Conexion;

import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class UsuariosDao {

    private static final SecureRandom RANDOM = new SecureRandom();

    private static final String CARACTERES =
            "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789";

    // AUTENTICAR USUARIO
    public Usuario autenticar(String nombreUsuario, String password)
            throws SQLException, NoSuchAlgorithmException {

        String sql = "SELECT id_usuario, nombre_usuario, password_hash, "
                + "password_salt, rol, id_cliente, estado "
                + "FROM usuarios WHERE nombre_usuario = ?";

        try (Connection conexion = Conexion.obtenerConexion();
             PreparedStatement ps = conexion.prepareStatement(sql)) {

            ps.setString(1, nombreUsuario);

            try (ResultSet rs = ps.executeQuery()) {

                if (rs.next()) {

                    String hash = rs.getString("password_hash");
                    String salt = rs.getString("password_salt");
                    String estado = rs.getString("estado");

                    if (!"Activo".equals(estado)) {
                        return null;
                    }

                    boolean valido = PasswordUtil.verificarPassword(
                            password, salt, hash
                    );

                    if (!valido) {
                        return null;
                    }

                    Usuario usuario = new Usuario();

                    usuario.setIdUsuario(rs.getInt("id_usuario"));
                    usuario.setNombreUsuario(
                            rs.getString("nombre_usuario")
                    );
                    usuario.setRol(rs.getString("rol"));
                    usuario.setEstado(estado);

                    int idCliente = rs.getInt("id_cliente");

                    if (!rs.wasNull()) {
                        usuario.setIdCliente(idCliente);
                    }

                    return usuario;
                }
            }
        }

        return null;
    }

    // CREAR USUARIO PARA UN CLIENTE NUEVO
    public String[] crearUsuarioCliente(
            int idCliente,
            String nombreCompleto,
            String estadoCliente) throws SQLException {

        String nombreUsuario = generarNombreUsuario(nombreCompleto);
        String password = generarPassword();
        String estadoUsuario = "Activo".equalsIgnoreCase(estadoCliente)
                ? "Activo" : "Inactivo";

        try (Connection cn = Conexion.obtenerConexion()) {

            String base = nombreUsuario;
            int contador = 2;

            while (existeNombreUsuario(cn, nombreUsuario)) {
                nombreUsuario = base + contador;
                contador++;
            }

            String salt = PasswordUtil.generarSalt();
            String hash;

            try {
                hash = PasswordUtil.generarHash(password, salt);
            } catch (NoSuchAlgorithmException e) {
                throw new SQLException(
                        "No se pudo proteger la contraseña.", e
                );
            }

            String sql = "INSERT INTO usuarios "
                    + "(nombre_usuario, password_hash, password_salt, "
                    + "rol, id_cliente, estado) "
                    + "VALUES (?, ?, ?, 'Cliente', ?, ?)";

            try (PreparedStatement ps = cn.prepareStatement(sql)) {
                ps.setString(1, nombreUsuario);
                ps.setString(2, hash);
                ps.setString(3, salt);
                ps.setInt(4, idCliente);
                ps.setString(5, estadoUsuario);
                ps.executeUpdate();
            }
        }

        return new String[]{nombreUsuario, password};
    }

    // CREAR USUARIOS PARA CLIENTES QUE TODAVÍA NO TIENEN UNO
    public String crearUsuariosPendientes() throws SQLException {

        StringBuilder resultado = new StringBuilder();

        String sqlClientes =
                "SELECT c.id_cliente, c.nombre_completo, c.estado "
                + "FROM clientes c "
                + "LEFT JOIN usuarios u ON c.id_cliente = u.id_cliente "
                + "WHERE u.id_usuario IS NULL "
                + "ORDER BY c.id_cliente";

        try (Connection cn = Conexion.obtenerConexion()) {

            boolean autoCommitOriginal = cn.getAutoCommit();
            cn.setAutoCommit(false);

            try {
                int total = 0;

                try (PreparedStatement ps = cn.prepareStatement(sqlClientes);
                     ResultSet rs = ps.executeQuery()) {

                    while (rs.next()) {

                        int idCliente = rs.getInt("id_cliente");
                        String nombre = rs.getString("nombre_completo");
                        String estadoCliente = rs.getString("estado");

                        String nombreUsuario =
                                generarNombreUsuario(nombre);

                        String base = nombreUsuario;
                        int contador = 2;

                        while (existeNombreUsuario(cn, nombreUsuario)) {
                            nombreUsuario = base + contador;
                            contador++;
                        }

                        String password = generarPassword();
                        String salt = PasswordUtil.generarSalt();
                        String hash;

                        try {
                            hash = PasswordUtil.generarHash(password, salt);
                        } catch (NoSuchAlgorithmException e) {
                            throw new SQLException(
                                    "No se pudo proteger una contraseña.", e
                            );
                        }

                        String estadoUsuario =
                                "Activo".equalsIgnoreCase(estadoCliente)
                                ? "Activo" : "Inactivo";

                        String sqlInsertar =
                                "INSERT INTO usuarios "
                                + "(nombre_usuario, password_hash, "
                                + "password_salt, rol, id_cliente, estado) "
                                + "VALUES (?, ?, ?, 'Cliente', ?, ?)";

                        try (PreparedStatement insertar =
                                     cn.prepareStatement(sqlInsertar)) {

                            insertar.setString(1, nombreUsuario);
                            insertar.setString(2, hash);
                            insertar.setString(3, salt);
                            insertar.setInt(4, idCliente);
                            insertar.setString(5, estadoUsuario);

                            insertar.executeUpdate();
                        }

                        total++;

                        resultado.append("Cliente ID ")
                                .append(idCliente)
                                .append(" - ")
                                .append(nombre)
                                .append(" | Usuario: ")
                                .append(nombreUsuario)
                                .append(" | Contraseña temporal: ")
                                .append(password)
                                .append(" | Acceso: ")
                                .append(estadoUsuario)
                                .append("\n");
                    }
                }

                cn.commit();

                if (total == 0) {
                    return "No hay clientes pendientes de usuario.";
                }

                return "Se crearon " + total
                        + " usuarios correctamente:\n"
                        + resultado;

            } catch (SQLException e) {
                cn.rollback();
                throw e;

            } finally {
                cn.setAutoCommit(autoCommitOriginal);
            }
        }
    }

    // COMPROBAR SI EXISTE UN NOMBRE DE USUARIO
    private boolean existeNombreUsuario(
            Connection cn, String nombreUsuario) throws SQLException {

        String sql = "SELECT 1 FROM usuarios "
                + "WHERE nombre_usuario = ? LIMIT 1";

        try (PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setString(1, nombreUsuario);

            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    // GENERAR NOMBRE DE USUARIO
    private String generarNombreUsuario(String nombreCompleto) {

        String nombre = nombreCompleto == null
                ? "" : nombreCompleto.trim();

        if (nombre.isEmpty()) {
            return "cliente";
        }

        String primeraPalabra = nombre.split("\\s+")[0];

        String normalizado = java.text.Normalizer.normalize(
                primeraPalabra,
                java.text.Normalizer.Form.NFD
        );

        normalizado = normalizado.replaceAll("\\p{M}", "");
        normalizado = normalizado.toLowerCase();
        normalizado = normalizado.replaceAll("[^a-z0-9]", "");

        return normalizado.isEmpty() ? "cliente" : normalizado;
    }

    // GENERAR CONTRASEÑA TEMPORAL
    private String generarPassword() {

        StringBuilder password = new StringBuilder();

        for (int i = 0; i < 12; i++) {
            int posicion = RANDOM.nextInt(CARACTERES.length());
            password.append(CARACTERES.charAt(posicion));
        }

        return password.toString();
    }
}
