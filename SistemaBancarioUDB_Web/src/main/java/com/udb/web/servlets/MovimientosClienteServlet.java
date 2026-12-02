package com.udb.web.servlets;

import com.udb.web.dao.PortalClienteDao;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/movimientos-cliente")
public class MovimientosClienteServlet extends HttpServlet {
    private final PortalClienteDao dao = new PortalClienteDao();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession sesion = request.getSession(false);
        if (sesion == null || !"Cliente".equals(sesion.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        response.setHeader("Cache-Control", "no-store");
        response.setHeader("Pragma", "no-cache");
        if (sesion.getAttribute("csrfToken") == null) {
            sesion.setAttribute("csrfToken", java.util.UUID.randomUUID().toString());
        }
        Object id = sesion.getAttribute("idcliente");
        if (!(id instanceof Number)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        String cuenta = request.getParameter("cuenta");
        try {
            int idCliente = ((Number) id).intValue();
            request.setAttribute("cuentas", dao.listarCuentas(idCliente));
            request.setAttribute("movimientos", dao.listarMovimientos(idCliente, cuenta));
            request.setAttribute("cuentaSeleccionada", cuenta == null ? "" : cuenta);
            request.getRequestDispatcher("/WEB-INF/vistas/cliente/movimientos.jsp").forward(request, response);
        } catch (Exception ex) {
            throw new ServletException("No fue posible consultar los movimientos.", ex);
        }
    }
}
