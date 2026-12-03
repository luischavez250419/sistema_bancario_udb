
package com.udb.web.servlets;

import dao.CuentasDao;
import excepciones.TransaccionExcepcion;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import sistema.Cuenta_bancaria;

public abstract class OperacionBaseServlet extends HttpServlet {

    private final CuentasDao cuentasDao = new CuentasDao();

    protected abstract String getVista();

    protected abstract void ejecutarOperacion(
            HttpServletRequest request) throws Exception;

    private String getRol(HttpServletRequest request) {
        HttpSession sesion = request.getSession(false);
        return sesion == null ? null :
                (String) sesion.getAttribute("rol");
    }

    private String getRuta(HttpServletRequest request) {
        return "Cajero".equals(getRol(request))
                ? "/cajero/" : "/cliente/";
    }

    private boolean validarAcceso(
            HttpServletRequest request,
            HttpServletResponse response) throws IOException {

        String rol = getRol(request);

        if (!"Cajero".equals(rol) && !"Cliente".equals(rol)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return false;
        }

        return true;
    }

    private List<Cuenta_bancaria> cargarCuentas(
            HttpServletRequest request) throws Exception {

        if ("Cajero".equals(getRol(request))) {
            return cuentasDao.listarTodas();
        }

        HttpSession sesion = request.getSession(false);
        Object id = sesion == null ? null :
                sesion.getAttribute("idCliente");

        if (!(id instanceof Number)) {
            throw new ServletException(
                    "La sesión no tiene un cliente asociado.");
        }

        return cuentasDao.obtenerCuentasPorCliente(
                ((Number) id).intValue());
    }

    protected void validarPropiedadSiCliente(
            HttpServletRequest request,
            String numeroCuenta) throws Exception {

        if (!"Cliente".equals(getRol(request))) {
            return;
        }

        boolean propia = cargarCuentas(request).stream()
                .anyMatch(c -> c.getNumeroCuenta().trim()
                .equals(numeroCuenta.trim()));

        if (!propia) {
            throw new TransaccionExcepcion(
                    "La cuenta seleccionada no pertenece al cliente autenticado.");
        }
    }

    protected BigDecimal leerMonto(String texto)
            throws TransaccionExcepcion {

        if (texto == null || texto.isBlank()) {
            throw new TransaccionExcepcion(
                    "Debe ingresar un monto.");
        }

        try {
            return new BigDecimal(texto.trim());
        } catch (NumberFormatException ex) {
            throw new TransaccionExcepcion(
                    "El formato del monto no es válido.");
        }
    }

    private void prepararVista(HttpServletRequest request)
            throws Exception {

        request.setAttribute("cuentas", cargarCuentas(request));

        request.setAttribute(
                "rutaOperacion",
                request.getContextPath() + getRuta(request) + getVista());

        request.setAttribute(
                "rutaDepositos",
                request.getContextPath() + getRuta(request) + "depositos");

        request.setAttribute(
                "rutaRetiros",
                request.getContextPath() + getRuta(request) + "retiros");

        request.setAttribute(
                "rutaTransferencias",
                request.getContextPath() + getRuta(request) + "transferencias");

        request.setAttribute(
                "rutaRegreso",
                request.getContextPath()
                + ("Cajero".equals(getRol(request))
                ? "/cajero/inicioCajero.jsp"
                : "/cliente/inicioCliente.jsp"));
    }

    private void mostrar(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.getRequestDispatcher(
                "/WEB-INF/vistas/Operaciones/"
                + getVista() + ".jsp")
                .forward(request, response);
    }

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        if (!validarAcceso(request, response)) {
            return;
        }

        try {
            prepararVista(request);
        } catch (Exception ex) {
            request.setAttribute(
                    "mensajeError",
                    "No fue posible cargar las cuentas: " + ex.getMessage());
        }

        mostrar(request, response);
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        if (!validarAcceso(request, response)) {
            return;
        }

        try {
            ejecutarOperacion(request);
        } catch (Exception ex) {
            request.setAttribute("mensajeError", ex.getMessage());
        }

        try {
            prepararVista(request);
        } catch (Exception ex) {
            request.setAttribute(
                    "mensajeError",
                    "No fue posible recargar las cuentas: " + ex.getMessage());
        }

        mostrar(request, response);
    }
}
