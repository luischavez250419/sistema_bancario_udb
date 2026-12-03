
package com.udb.web.servlets;

import com.udb.web.dao.PortalClienteDao;
import dao.CuentasDao;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/cajero/operaciones")
public class CajeroOperacionesServlet extends HttpServlet {

    private final PortalClienteDao movimientosDao =
            new PortalClienteDao();

    private final CuentasDao cuentasDao = new CuentasDao();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sesion = request.getSession(false);

        if (sesion == null
                || !"Cajero".equals(sesion.getAttribute("rol"))) {

            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        try {
            String cuenta = request.getParameter("cuenta");

            request.setAttribute(
                    "cuentas",
                    cuentasDao.listarTodas());

            request.setAttribute(
                    "movimientos",
                    movimientosDao.listarTodosMovimientos(cuenta));

            request.setAttribute(
                    "cuentaSeleccionada",
                    cuenta == null ? "" : cuenta);

            request.getRequestDispatcher(
                    "/WEB-INF/vistas/Operaciones/consulta-operaciones.jsp")
                    .forward(request, response);

        } catch (Exception ex) {
            throw new ServletException(
                    "No fue posible consultar las operaciones.", ex);
        }
    }
}
