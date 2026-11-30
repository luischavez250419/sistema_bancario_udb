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
import servicios.TransferenciasServicio;
import sistema.Cuenta_bancaria;
import sistema.Movimiento;

@WebServlet(name = "TransferenciasServlet", urlPatterns = {"/cliente/transferencias"})
public class TransferenciasServlet extends HttpServlet {

    private final TransferenciasServicio servicio = new TransferenciasServicio();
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
            List<Cuenta_bancaria> cuentas = cuentasDao.obtenerCuentasPorCliente(idCliente);
            request.setAttribute("cuentas", cuentas);
        } catch (Exception e) {
            request.setAttribute("mensajeError", "Error al cargar sus cuentas bancarias: " + e.getMessage());
        }

        request.getRequestDispatcher("/WEB-INF/vistas/operaciones/transferencias.jsp")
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

        String cuentaOrigen = request.getParameter("cuentaOrigen");
        String cuentaDestino = request.getParameter("cuentaDestino");
        String montoStr = request.getParameter("monto");
        String descripcion = request.getParameter("descripcion");

        try {
            if (cuentaOrigen == null || cuentaOrigen.trim().isEmpty()) {
                throw new TransaccionExcepcion("Debe seleccionar una cuenta de origen.");
            }
            if (cuentaDestino == null || cuentaDestino.trim().isEmpty()) {
                throw new TransaccionExcepcion("Debe ingresar la cuenta de destino.");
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

            // Paso 14: Validar que la cuenta de ORIGEN pertenezca al cliente autenticado
            List<Cuenta_bancaria> cuentasCliente = cuentasDao.obtenerCuentasPorCliente(idCliente);
            boolean esPropietarioOrigen = cuentasCliente.stream()
                    .anyMatch(c -> c.getNumeroCuenta().trim().equals(cuentaOrigen.trim()));

            if (!esPropietarioOrigen) {
                throw new TransaccionExcepcion("Operación denegada: la cuenta de origen no pertenece a su usuario.");
            }

            // Paso 11: Invocar TransferenciasServicio.realizarTransferencia()
            Movimiento mov;
            if (descripcion == null || descripcion.trim().isEmpty()) {
                mov = servicio.realizarTransferencia(cuentaOrigen.trim(), cuentaDestino.trim(), monto);
            } else {
                mov = servicio.realizarTransferencia(cuentaOrigen.trim(), cuentaDestino.trim(), monto, descripcion.trim());
            }

            request.setAttribute("mensajeExito",
                    String.format("Transferencia de $%.2f realizada desde %s hacia %s.",
                            monto, cuentaOrigen.trim(), cuentaDestino.trim()));
            request.setAttribute("movimiento", mov);

        } catch (TransaccionExcepcion e) {
            request.setAttribute("mensajeError", e.getMessage());
        } catch (Exception e) {
            request.setAttribute("mensajeError", "Error al procesar la transferencia: " + e.getMessage());
        }

        try {
            request.setAttribute("cuentas", cuentasDao.obtenerCuentasPorCliente(idCliente));
        } catch (Exception ignored) {
        }

        request.getRequestDispatcher("/WEB-INF/vistas/operaciones/transferencias.jsp")
               .forward(request, response);
    }
}
