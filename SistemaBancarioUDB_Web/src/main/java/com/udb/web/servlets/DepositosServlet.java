package com.udb.web.servlets;

import dao.CuentasDao;
import excepciones.TransaccionExcepcion;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import servicios.DepositosRetirosServicio;
import sistema.Cuenta_bancaria;
import sistema.Movimiento;

@WebServlet(name = "DepositosServlet", urlPatterns = {"/cliente/depositos"})
public class DepositosServlet extends HttpServlet {

    private final DepositosRetirosServicio servicio = new DepositosRetirosServicio();
    private final CuentasDao cuentasDao = new CuentasDao();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession sesion = request.getSession(false);
        Integer idCliente = (sesion != null) ? (Integer) sesion.getAttribute("idCliente") : null;

        if (idCliente == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        try {
            // Ajusta el nombre del método si en tu CuentasDao se llama distinto (ej. listarPorCliente)
            List<Cuenta_bancaria> cuentas = cuentasDao.obtenerCuentasPorCliente(idCliente);
            request.setAttribute("cuentas", cuentas);
        } catch (Exception e) {
            request.setAttribute("mensajeError", "Error al cargar sus cuentas bancarias: " + e.getMessage());
        }

        request.getRequestDispatcher("/WEB-INF/vistas/operaciones/depositos.jsp")
               .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession sesion = request.getSession(false);
        Integer idCliente = (sesion != null) ? (Integer) sesion.getAttribute("idCliente") : null;

        if (idCliente == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String numeroCuenta = request.getParameter("numeroCuenta");
        String montoStr = request.getParameter("monto");

        try {
            if (numeroCuenta == null || numeroCuenta.trim().isEmpty()) {
                throw new TransaccionExcepcion("Debe seleccionar una cuenta.");
            }
            if (montoStr == null || montoStr.trim().isEmpty()) {
                throw new TransaccionExcepcion("Debe ingresar un monto.");
            }

            BigDecimal monto;
            try {
                monto = new BigDecimal(montoStr.trim());
            } catch (NumberFormatException e) {
                throw new TransaccionExcepcion("El formato del monto ingresado no es válido.");
            }

            // Paso 14: Validar que el cliente solamente opere sobre sus propias cuentas
            List<Cuenta_bancaria> cuentasCliente = cuentasDao.obtenerCuentasPorCliente(idCliente);
            boolean esPropietario = cuentasCliente.stream()
                    .anyMatch(c -> c.getNumeroCuenta().trim().equals(numeroCuenta.trim()));

            if (!esPropietario) {
                throw new TransaccionExcepcion("Operación denegada: la cuenta seleccionada no pertenece a su usuario.");
            }

            // Paso 4: Invocar realizarDeposito() de DepositosRetirosServicio
            Movimiento mov = servicio.realizarDeposito(numeroCuenta.trim(), monto);

            request.setAttribute("mensajeExito",
                    String.format("Depósito de $%.2f realizado con éxito en la cuenta %s.", monto, numeroCuenta.trim()));
            request.setAttribute("movimiento", mov);

        } catch (TransaccionExcepcion e) {
            request.setAttribute("mensajeError", e.getMessage());
        } catch (Exception e) {
            request.setAttribute("mensajeError", "Error al procesar el depósito: " + e.getMessage());
        }

        // Recargar las cuentas con el saldo actualizado
        try {
            request.setAttribute("cuentas", cuentasDao.obtenerCuentasPorCliente(idCliente));
        } catch (Exception ignored) {
        }

        request.getRequestDispatcher("/WEB-INF/vistas/operaciones/depositos.jsp")
               .forward(request, response);
    }
}
