
package com.udb.web.servlets;

import dao.CuentasDao;
import dao.ClientesDao;
import sistema.Cliente;
import sistema.Cuenta_bancaria;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.util.List;

@WebServlet(name = "CuentasServlet", urlPatterns = {"/admin/cuentas"})
public class CuentasServlet extends HttpServlet {

    private final CuentasDao cuentasDao = new CuentasDao();
    private final ClientesDao clientesDao = new ClientesDao();

    private boolean esAdministrador(HttpServletRequest request) {
        HttpSession sesion = request.getSession(false);

        return sesion != null
                && "Administrador".equalsIgnoreCase(
                    String.valueOf(sesion.getAttribute("rol"))
                );
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        if (!esAdministrador(request)) {
            response.sendError(403, "Acceso exclusivo para administradores.");
            return;
        }

        String accion = request.getParameter("accion");

        try {
            if ("nuevo".equals(accion)) {
                request.setAttribute("cuenta", new Cuenta_bancaria());
                cargarClientes(request);

                request.getRequestDispatcher(
                    "/WEB-INF/vistas/admin/formulario-cuenta.jsp"
                ).forward(request, response);

            } else if ("editar".equals(accion)) {
                String numero = valor(request, "numero");
                Cuenta_bancaria cuenta = buscarCuenta(numero);

                if (cuenta == null) {
                    response.sendError(404, "Cuenta no encontrada.");
                    return;
                }

                request.setAttribute("cuenta", cuenta);
                cargarClientes(request);

                request.getRequestDispatcher(
                    "/WEB-INF/vistas/admin/formulario-cuenta.jsp"
                ).forward(request, response);

            } else {
                listarCuentas(request, response);
            }

        } catch (SQLException e) {
            throw new ServletException("Error al consultar las cuentas.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        if (!esAdministrador(request)) {
            response.sendError(403, "Acceso exclusivo para administradores.");
            return;
        }

        String accion = valor(request, "accion");

        try {
            if ("guardar".equals(accion)) {
                guardarCuenta(request, response);

            } else if ("eliminar".equals(accion)) {
                eliminarCuenta(request, response);

            } else {
                response.sendError(400, "Operación no válida.");
            }

        } catch (SQLException e) {

            if (esRestriccionIntegridad(e)) {
                request.setAttribute("error",
                        "No se puede eliminar esta cuenta porque tiene "
                        + "operaciones asociadas. Se debe conservar su "
                        + "historial de movimientos.");
            } else {
                request.setAttribute("error",
                        "No se pudo completar la operación. "
                        + "Verifique la información ingresada.");
            }

            try {
                listarCuentas(request, response);
            } catch (SQLException ex) {
                throw new ServletException(
                        "No fue posible cargar nuevamente las cuentas.", ex);
            }
        }
    }

    private boolean esRestriccionIntegridad(SQLException e) {
        SQLException actual = e;

        while (actual != null) {
            String estado = actual.getSQLState();

            if (estado != null && estado.startsWith("23")) {
                return true;
            }

            actual = actual.getNextException();
        }

        return false;
    }

    private void listarCuentas(HttpServletRequest request,
                               HttpServletResponse response)
            throws SQLException, ServletException, IOException {

        List<Cuenta_bancaria> cuentas = cuentasDao.listarTodas();

        request.setAttribute("cuentas", cuentas);

        request.getRequestDispatcher(
            "/WEB-INF/vistas/admin/cuentas.jsp"
        ).forward(request, response);
    }

    private void cargarClientes(HttpServletRequest request)
            throws SQLException {

        request.setAttribute("clientes", clientesDao.listarTodos());
    }

    private Cuenta_bancaria buscarCuenta(String numero)
            throws SQLException {

        for (Cuenta_bancaria cuenta : cuentasDao.listarTodas()) {
            if (cuenta.getNumeroCuenta().equals(numero)) {
                return cuenta;
            }
        }

        return null;
    }

    private void guardarCuenta(HttpServletRequest request,
                               HttpServletResponse response)
            throws SQLException, ServletException, IOException {

        String numero = valor(request, "numeroCuenta");
        String dui = valor(request, "dui");
        String tipo = valor(request, "tipoCuenta");
        String saldoTexto = valor(request, "saldo");
        String estado = valor(request, "estado");

        if (!tipo.equals("Ahorro") && !tipo.equals("Corriente")) {
            mostrarErrorFormulario(request, response,
                    "Seleccione un tipo de cuenta válido.");
            return;
        }

        if (!estado.equals("Activa")
                && !estado.equals("Inactiva")
                && !estado.equals("Bloqueada")) {
            mostrarErrorFormulario(request, response,
                    "Seleccione un estado válido.");
            return;
        }

        BigDecimal saldo;

        try {
            saldo = new BigDecimal(saldoTexto);

            if (saldo.compareTo(BigDecimal.ZERO) < 0
                    || saldo.scale() > 2
                    || saldo.precision() > 12) {
                throw new NumberFormatException();
            }

        } catch (NumberFormatException e) {
            mostrarErrorFormulario(request, response,
                    "Ingrese un saldo válido, no negativo y con máximo dos decimales.");
            return;
        }

        if (numero.isEmpty()) {

            if (!dui.matches("\\d{8}-\\d")) {
                mostrarErrorFormulario(request, response,
                        "Ingrese un DUI válido.");
                return;
            }

            Cliente cliente = cuentasDao.buscarClientePorDui(dui);

            if (cliente == null) {
                mostrarErrorFormulario(request, response,
                        "No existe un cliente registrado con ese DUI.");
                return;
            }

            if (!"Activo".equals(cliente.getEstado())) {
                mostrarErrorFormulario(request, response,
                        "El cliente debe estar activo para registrar una cuenta.");
                return;
            }

            Cuenta_bancaria cuenta = new Cuenta_bancaria(
                    null, saldo, tipo, null, estado, cliente
            );

            String numeroGenerado = cuentasDao.insertar(cuenta);

            request.getSession().setAttribute("mensaje",
                    "Cuenta registrada correctamente. Número: "
                    + numeroGenerado);

        } else {

            Cuenta_bancaria cuenta = new Cuenta_bancaria(
                    numero, saldo, tipo, null, estado, null
            );

            boolean actualizado = cuentasDao.actualizar(cuenta);

            if (!actualizado) {
                mostrarErrorFormulario(request, response,
                        "No se encontró la cuenta para actualizar.");
                return;
            }

            request.getSession().setAttribute("mensaje",
                    "Cuenta actualizada correctamente.");
        }

        response.sendRedirect(
                request.getContextPath() + "/admin/cuentas"
        );
    }

    private void eliminarCuenta(HttpServletRequest request,
                                HttpServletResponse response)
            throws SQLException, ServletException, IOException {

        String numero = valor(request, "numeroCuenta");

        if (!numero.matches("\\d{10}")) {
            request.setAttribute("error", "Número de cuenta inválido.");
            listarCuentas(request, response);
            return;
        }

        boolean eliminado = cuentasDao.eliminar(numero);

        request.getSession().setAttribute("mensaje",
                eliminado
                ? "Cuenta eliminada correctamente."
                : "No se encontró la cuenta.");

        response.sendRedirect(
                request.getContextPath() + "/admin/cuentas"
        );
    }

    private void mostrarErrorFormulario(
            HttpServletRequest request,
            HttpServletResponse response,
            String error)
            throws SQLException, ServletException, IOException {

        request.setAttribute("error", error);
        request.setAttribute("cuenta", new Cuenta_bancaria());
        cargarClientes(request);

        request.getRequestDispatcher(
            "/WEB-INF/vistas/admin/formulario-cuenta.jsp"
        ).forward(request, response);
    }

    private String valor(HttpServletRequest request, String nombre) {
        String valor = request.getParameter(nombre);
        return valor == null ? "" : valor.trim();
    }
}
