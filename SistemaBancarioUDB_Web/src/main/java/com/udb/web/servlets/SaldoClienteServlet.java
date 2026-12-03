package com.udb.web.servlets;

import com.udb.web.dao.PortalClienteDao;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/saldo-cliente")
public class SaldoClienteServlet extends HttpServlet {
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
        Object id = sesion.getAttribute("idCliente");
        if (!(id instanceof Number)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }
        String numero = request.getParameter("cuenta");
        if (numero == null || numero.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "Debe indicar una cuenta.");
            return;
        }
        try {
            int idCliente = ((Number) id).intValue();
            request.setAttribute("cuenta", dao.obtenerCuentaCliente(idCliente, numero.trim()));
            if (request.getAttribute("cuenta") == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND,
                        "La cuenta no existe o no pertenece al cliente autenticado.");
                return;
            }
            request.getRequestDispatcher("/WEB-INF/vistas/cliente/saldo.jsp").forward(request, response);
        } catch (Exception ex) {
            throw new ServletException("No fue posible consultar el saldo.", ex);
        }
    }
}
