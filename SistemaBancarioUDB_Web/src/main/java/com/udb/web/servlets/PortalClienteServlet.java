package com.udb.web.servlets;

import com.udb.web.dao.PortalClienteDao;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/portal-cliente")
public class PortalClienteServlet extends HttpServlet {
    private final PortalClienteDao dao = new PortalClienteDao();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession sesion = request.getSession(false);
        if (sesion == null || !"Cliente".equals(sesion.getAttribute("rol"))) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        Object id = sesion.getAttribute("idCliente");
        if (!(id instanceof Number)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "La sesión no tiene un cliente asociado.");
            return;
        }
        if (sesion.getAttribute("csrfToken") == null) {
            sesion.setAttribute("csrfToken", java.util.UUID.randomUUID().toString());
        }
        response.setHeader("Cache-Control", "no-store");
        response.setHeader("Pragma", "no-cache");
        try {
            request.setAttribute("cuentas", dao.listarCuentas(((Number) id).intValue()));
            request.getRequestDispatcher("/WEB-INF/vistas/cliente/cuentas.jsp").forward(request, response);
        } catch (Exception ex) {
            throw new ServletException("No fue posible cargar las cuentas del cliente.", ex);
        }
    }
}
