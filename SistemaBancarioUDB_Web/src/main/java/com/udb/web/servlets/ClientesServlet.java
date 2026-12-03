
package com.udb.web.servlets;

import dao.ClientesDao;
import sistema.Cliente;
import com.udb.web.dao.UsuariosDao;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet(name = "ClientesServlet", urlPatterns = {"/admin/clientes"})
public class ClientesServlet extends HttpServlet {

    private final ClientesDao clientesDao = new ClientesDao();
    private final UsuariosDao usuariosDao = new UsuariosDao();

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
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Acceso exclusivo para administradores.");
            return;
        }

        String accion = request.getParameter("accion");

        try {
            if ("nuevo".equals(accion)) {
                request.setAttribute("cliente", new Cliente());
                request.getRequestDispatcher(
                        "/WEB-INF/vistas/admin/formulario-cliente.jsp"
                ).forward(request, response);

            } else if ("editar".equals(accion)) {
                String codigo = request.getParameter("id");

                if (codigo == null || !codigo.matches("\\d+")) {
                    response.sendError(400, "Código de cliente inválido.");
                    return;
                }

                Cliente cliente = buscarCliente(Integer.parseInt(codigo));

                if (cliente == null) {
                    response.sendError(404, "Cliente no encontrado.");
                    return;
                }

                request.setAttribute("cliente", cliente);
                request.getRequestDispatcher(
                        "/WEB-INF/vistas/admin/formulario-cliente.jsp"
                ).forward(request, response);

           } else if ("generarUsuariosPendientes".equals(accion)) {

    String resultado = usuariosDao.crearUsuariosPendientes();

    request.getSession().setAttribute("mensaje", resultado);

    response.sendRedirect(
            request.getContextPath() + "/admin/clientes"
    );
    return;

} else {
    listarClientes(request, response);
}

        } catch (SQLException e) {
            throw new ServletException("Error al consultar clientes.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        if (!esAdministrador(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN,
                    "Acceso exclusivo para administradores.");
            return;
        }

        String accion = request.getParameter("accion");

        try {
            if ("guardar".equals(accion)) {
                guardarCliente(request, response);

            } else if ("eliminar".equals(accion)) {
                eliminarCliente(request, response);

            } else {
                response.sendError(400, "Operación no válida.");
            }

        } catch (SQLException e) {

            if ("eliminar".equals(accion) && esRestriccionIntegridad(e)) {
                request.setAttribute("error",
                        "No se puede eliminar el cliente porque tiene cuentas bancarias asociadas.");
            } else {
                request.setAttribute("error",
                        "No se pudo completar la operación. Verifique los datos ingresados.");
            }

            try {
                listarClientes(request, response);
            } catch (SQLException ex) {
                throw new ServletException(
                        "No se pudo cargar la lista de clientes.", ex);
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

        Throwable causa = e.getCause();

        while (causa != null) {
            if (causa instanceof SQLException) {
                SQLException sql = (SQLException) causa;
                String estado = sql.getSQLState();

                if (estado != null && estado.startsWith("23")) {
                    return true;
                }
            }

            causa = causa.getCause();
        }

        return false;
    }

    private void listarClientes(HttpServletRequest request,
                                HttpServletResponse response)
            throws SQLException, ServletException, IOException {

        List<Cliente> clientes = clientesDao.listarTodos();

        request.setAttribute("clientes", clientes);

        request.getRequestDispatcher(
                "/WEB-INF/vistas/admin/clientes.jsp"
        ).forward(request, response);
    }

    private Cliente buscarCliente(int id) throws SQLException {

        List<Cliente> clientes = clientesDao.listarTodos();

        for (Cliente cliente : clientes) {
            if (Integer.parseInt(cliente.getCodigoCliente()) == id) {
                return cliente;
            }
        }

        return null;
    }

    private void guardarCliente(HttpServletRequest request,
                                HttpServletResponse response)
            throws SQLException, ServletException, IOException {

        String id = valor(request, "id");
        String dui = valor(request, "dui");
        String nombre = valor(request, "nombreCompleto");
        String telefono = valor(request, "telefono");
        String correo = valor(request, "correo");
        String direccion = valor(request, "direccion");
        String estado = valor(request, "estado");

        String error = validarCliente(
                id, dui, nombre, telefono, correo, direccion, estado
        );

        if (error != null) {
            request.setAttribute("error", error);
            request.setAttribute("cliente", crearCliente(
                    id, dui, nombre, telefono, correo, direccion, estado
            ));

            request.getRequestDispatcher(
                    "/WEB-INF/vistas/admin/formulario-cliente.jsp"
            ).forward(request, response);
            return;
        }

        Cliente cliente = crearCliente(
                id, dui, nombre, telefono, correo, direccion, estado
        );

        if (id.isEmpty()) {

            // Registrar primero el cliente y obtener su ID.
            int idCliente = clientesDao.insertar(cliente);

            if (idCliente <= 0) {
                throw new SQLException(
                        "No se pudo obtener el código del cliente registrado."
                );
            }

            try {
                // Crear automáticamente su usuario de acceso.
                String[] credenciales = usuariosDao.crearUsuarioCliente(
                        idCliente, nombre, estado
                );

                mensaje(request,
                        "Cliente registrado correctamente. "
                        + "Usuario: " + credenciales[0]
                        + " | Contraseña temporal: " + credenciales[1]
                        + " | Entregue estas credenciales al cliente.");

            } catch (SQLException e) {

                // Si falla la creación del usuario, intentar revertir
                // el registro del cliente recién creado.
                try {
                    clientesDao.eliminar(idCliente);
                } catch (SQLException errorEliminacion) {
                    e.addSuppressed(errorEliminacion);
                }

                throw e;
            }

        } else {

            boolean actualizado = clientesDao.actualizar(cliente);

            if (!actualizado) {
                request.setAttribute("error",
                        "No se encontró el cliente para actualizar.");
                listarClientes(request, response);
                return;
            }

            mensaje(request, "Cliente actualizado correctamente.");
        }

        response.sendRedirect(
                request.getContextPath() + "/admin/clientes"
        );
    }

    private void eliminarCliente(HttpServletRequest request,
                                 HttpServletResponse response)
            throws SQLException, ServletException, IOException {

        String id = valor(request, "id");

        if (!id.matches("\\d+")) {
            request.setAttribute("error", "Código de cliente inválido.");
            listarClientes(request, response);
            return;
        }

        boolean eliminado = clientesDao.eliminar(Integer.parseInt(id));

        if (eliminado) {
            mensaje(request, "Cliente eliminado correctamente.");
        } else {
            mensaje(request, "No se encontró el cliente.");
        }

        response.sendRedirect(
                request.getContextPath() + "/admin/clientes"
        );
    }

    private Cliente crearCliente(String id, String dui, String nombre,
                                 String telefono, String correo,
                                 String direccion, String estado) {

        return new Cliente(
                id, dui, estado, nombre, telefono, correo, direccion
        );
    }

    private String validarCliente(String id, String dui, String nombre,
                                  String telefono, String correo,
                                  String direccion, String estado) {

        if (dui.isEmpty() || nombre.isEmpty()
                || telefono.isEmpty() || direccion.isEmpty()
                || estado.isEmpty()) {
            return "Complete todos los campos obligatorios.";
        }

        if (!dui.matches("\\d{8}-\\d")) {
            return "El DUI debe tener el formato 00000000-0.";
        }

        if (nombre.length() > 100 || telefono.length() > 15
                || correo.length() > 100 || direccion.length() > 200) {
            return "Uno o más campos superan la longitud permitida.";
        }

        if (!correo.isEmpty()
                && !correo.matches("^[\\w.+-]+@[\\w.-]+\\.[A-Za-z]{2,}$")) {
            return "Ingrese un correo electrónico válido.";
        }

        if (!telefono.matches("[0-9+() -]{8,15}")) {
            return "Ingrese un teléfono válido.";
        }

        if (!estado.equals("Activo")
                && !estado.equals("Inactivo")
                && !estado.equals("Bloqueado")) {
            return "Seleccione un estado válido.";
        }

        if (!id.isEmpty() && !id.matches("\\d+")) {
            return "Código de cliente inválido.";
        }

        return null;
    }

    private String valor(HttpServletRequest request, String nombre) {
        String valor = request.getParameter(nombre);
        return valor == null ? "" : valor.trim();
    }

    private void mensaje(HttpServletRequest request, String texto) {
        request.getSession().setAttribute("mensaje", texto);
    }
}
