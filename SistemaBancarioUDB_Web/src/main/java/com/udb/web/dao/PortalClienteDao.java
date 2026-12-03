
package com.udb.web.dao;

import conexion.Conexion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** Consultas de solo lectura del portal bancario. */
public class PortalClienteDao {

    public List<Map<String, Object>> listarCuentas(int idCliente) throws SQLException {
        String sql = "SELECT cb.id_cuenta, cb.numero_cuenta, cb.tipo_cuenta, "
                + "cb.saldo, cb.estado, cb.fechaHoraApertura "
                + "FROM cuentas_bancarias cb "
                + "WHERE cb.id_cliente = ? ORDER BY cb.id_cuenta";

        List<Map<String, Object>> cuentas = new ArrayList<>();

        try (Connection cn = Conexion.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setInt(1, idCliente);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> fila = new LinkedHashMap<>();
                    fila.put("idCuenta", rs.getInt("id_cuenta"));
                    fila.put("numeroCuenta", rs.getString("numero_cuenta"));
                    fila.put("tipoCuenta", rs.getString("tipo_cuenta"));
                    fila.put("saldo", rs.getBigDecimal("saldo"));
                    fila.put("estado", rs.getString("estado"));

                    Timestamp fecha = rs.getTimestamp("fechaHoraApertura");
                    fila.put("fechaApertura",
                            fecha == null ? null : fecha.toLocalDateTime());

                    cuentas.add(fila);
                }
            }
        }
        return cuentas;
    }

    public Map<String, Object> obtenerCuentaCliente(
            int idCliente, String numeroCuenta) throws SQLException {

        String sql = "SELECT cb.id_cuenta, cb.numero_cuenta, cb.tipo_cuenta, cb.saldo, "
                + "cb.estado, cb.fechaHoraApertura FROM cuentas_bancarias cb "
                + "WHERE cb.id_cliente = ? AND cb.numero_cuenta = ?";

        try (Connection cn = Conexion.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql)) {
            ps.setInt(1, idCliente);
            ps.setString(2, numeroCuenta);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Map<String, Object> fila = new LinkedHashMap<>();
                    fila.put("idCuenta", rs.getInt("id_cuenta"));
                    fila.put("numeroCuenta", rs.getString("numero_cuenta"));
                    fila.put("tipoCuenta", rs.getString("tipo_cuenta"));
                    fila.put("saldo", rs.getBigDecimal("saldo"));
                    fila.put("estado", rs.getString("estado"));

                    Timestamp fecha = rs.getTimestamp("fechaHoraApertura");
                    fila.put("fechaApertura",
                            fecha == null ? null : fecha.toLocalDateTime());

                    return fila;
                }
            }
        }
        return null;
    }

    /** Movimientos de las cuentas propias del cliente. */
    public List<Map<String, Object>> listarMovimientos(
            int idCliente, String numeroCuenta) throws SQLException {

        if (numeroCuenta != null && !numeroCuenta.trim().isEmpty()
                && obtenerCuentaCliente(idCliente, numeroCuenta.trim()) == null) {
            return new ArrayList<>();
        }

        StringBuilder sql = new StringBuilder(
            "SELECT m.id_movimiento, m.tipo_movimiento, m.monto, m.fecha_hora, m.descripcion, "
          + "co.numero_cuenta AS cuenta_origen, cd.numero_cuenta AS cuenta_destino "
          + "FROM movimientos m "
          + "INNER JOIN cuentas_bancarias co ON co.id_cuenta = m.id_cuenta_origen "
          + "LEFT JOIN cuentas_bancarias cd ON cd.id_cuenta = m.id_cuenta_destino "
          + "WHERE (co.id_cliente = ? OR cd.id_cliente = ?) ");

        if (numeroCuenta != null && !numeroCuenta.trim().isEmpty()) {
            sql.append("AND (co.numero_cuenta = ? OR cd.numero_cuenta = ?) ");
        }

        sql.append("ORDER BY m.fecha_hora DESC, m.id_movimiento DESC");

        List<Map<String, Object>> movimientos = new ArrayList<>();

        try (Connection cn = Conexion.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql.toString())) {

            ps.setInt(1, idCliente);
            ps.setInt(2, idCliente);

            if (numeroCuenta != null && !numeroCuenta.trim().isEmpty()) {
                ps.setString(3, numeroCuenta.trim());
                ps.setString(4, numeroCuenta.trim());
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> fila = new LinkedHashMap<>();
                    fila.put("idMovimiento", rs.getInt("id_movimiento"));
                    fila.put("tipo", rs.getString("tipo_movimiento"));
                    fila.put("monto", rs.getBigDecimal("monto"));

                    Timestamp fecha = rs.getTimestamp("fecha_hora");
                    fila.put("fechaHora",
                            fecha == null ? null : fecha.toLocalDateTime());

                    fila.put("descripcion", rs.getString("descripcion"));
                    fila.put("cuentaOrigen", rs.getString("cuenta_origen"));
                    fila.put("cuentaDestino", rs.getString("cuenta_destino"));
                    movimientos.add(fila);
                }
            }
        }
        return movimientos;
    }

    /** Historial global de movimientos para el rol Cajero. */
    public List<Map<String, Object>> listarTodosMovimientos(
            String numeroCuenta) throws SQLException {

        StringBuilder sql = new StringBuilder(
            "SELECT m.id_movimiento, m.tipo_movimiento, m.monto, "
          + "m.fecha_hora, m.descripcion, "
          + "co.numero_cuenta AS cuenta_origen, "
          + "cd.numero_cuenta AS cuenta_destino "
          + "FROM movimientos m "
          + "LEFT JOIN cuentas_bancarias co "
          + "ON co.id_cuenta = m.id_cuenta_origen "
          + "LEFT JOIN cuentas_bancarias cd "
          + "ON cd.id_cuenta = m.id_cuenta_destino "
          + "WHERE (co.id_cuenta IS NOT NULL OR cd.id_cuenta IS NOT NULL) ");

        if (numeroCuenta != null && !numeroCuenta.trim().isEmpty()) {
            sql.append(
                "AND (co.numero_cuenta = ? OR cd.numero_cuenta = ?) ");
        }

        sql.append(
            "ORDER BY m.fecha_hora DESC, m.id_movimiento DESC");

        List<Map<String, Object>> movimientos = new ArrayList<>();

        try (Connection cn = Conexion.obtenerConexion();
             PreparedStatement ps = cn.prepareStatement(sql.toString())) {

            if (numeroCuenta != null && !numeroCuenta.trim().isEmpty()) {
                ps.setString(1, numeroCuenta.trim());
                ps.setString(2, numeroCuenta.trim());
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> fila = new LinkedHashMap<>();
                    fila.put("idMovimiento", rs.getInt("id_movimiento"));
                    fila.put("tipo", rs.getString("tipo_movimiento"));
                    fila.put("monto", rs.getBigDecimal("monto"));

                    Timestamp fecha = rs.getTimestamp("fecha_hora");
                    fila.put("fechaHora",
                            fecha == null ? null : fecha.toLocalDateTime());

                    fila.put("descripcion", rs.getString("descripcion"));
                    fila.put("cuentaOrigen", rs.getString("cuenta_origen"));
                    fila.put("cuentaDestino", rs.getString("cuenta_destino"));
                    movimientos.add(fila);
                }
            }
        }
        return movimientos;
    }
}
