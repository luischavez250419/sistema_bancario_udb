
<%@page import="java.util.List"%>
<%@page import="sistema.Cliente"%>
<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%!
    private String escapar(String texto) {
        if (texto == null) return "";
        return texto.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>

<%
    List<Cliente> clientes =
        (List<Cliente>) request.getAttribute("clientes");

    String mensaje = (String) session.getAttribute("mensaje");
    String error = (String) request.getAttribute("error");

    session.removeAttribute("mensaje");
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gestión de clientes</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            font-family: Arial, sans-serif;
            background: #f3f5f9;
            margin: 0;
            padding: 30px;
            color: #263445;
        }

        .contenedor {
            max-width: 1250px;
            margin: auto;
        }

        h1 {
            color: #17365d;
        }

        .encabezado {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 15px;
            flex-wrap: wrap;
            margin-bottom: 25px;
        }

        .boton {
            display: inline-block;
            padding: 11px 17px;
            border: none;
            border-radius: 6px;
            text-decoration: none;
            cursor: pointer;
            font-size: 14px;
            color: white;
            background: #245a91;
        }

        .boton:hover {
            opacity: 0.85;
        }

        .editar {
            background: #2878a8;
        }

        .eliminar {
            background: #b83232;
        }

        .mensaje {
            padding: 12px;
            margin-bottom: 15px;
            border-radius: 6px;
            background: #d9f0df;
            color: #205c32;
        }

        .error {
            padding: 12px;
            margin-bottom: 15px;
            border-radius: 6px;
            background: #f8dddd;
            color: #8a2525;
        }

        .tabla-contenedor {
            background: white;
            padding: 18px;
            border-radius: 10px;
            overflow-x: auto;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            min-width: 950px;
        }

        th, td {
            padding: 12px;
            text-align: left;
            border-bottom: 1px solid #e2e7ee;
        }

        th {
            background: #17365d;
            color: white;
        }

        tr:hover {
            background: #f5f8fc;
        }

        .acciones {
            display: flex;
            gap: 7px;
        }

        .acciones form {
            margin: 0;
        }

        .vacio {
            text-align: center;
            padding: 25px;
            color: #68788a;
        }
    </style>
</head>

<body>

<div class="contenedor">

    <div class="encabezado">
        <div>
            <h1>Gestión de clientes</h1>
            <p>Administración de clientes del sistema bancario.</p>
            
            <a class="boton"
   style="background-color:#193b63"
   href="<%=request.getContextPath()%>/admin/inicioAdmin.jsp">
    ← Volver al panel
</a>
            
        </div>

        <a class="boton"
           href="<%=request.getContextPath()%>/admin/clientes?accion=nuevo">
            + Registrar cliente
            
        </a>
    </div>

    <% if (mensaje != null) { %>
        <div class="mensaje"><%= escapar(mensaje) %></div>
    <% } %>

    <% if (error != null) { %>
        <div class="error"><%= escapar(error) %></div>
    <% } %>

    <div class="tabla-contenedor">

        <table>
            <thead>
                <tr>
                    <th>Código</th>
                    <th>DUI</th>
                    <th>Nombre completo</th>
                    <th>Teléfono</th>
                    <th>Correo</th>
                    <th>Dirección</th>
                    <th>Estado</th>
                    <th>Acciones</th>
                </tr>
            </thead>

            <tbody>

                <% if (clientes != null && !clientes.isEmpty()) {
                    for (Cliente cliente : clientes) { %>

                    <tr>
                        <td><%= escapar(cliente.getCodigoCliente()) %></td>
                        <td><%= escapar(cliente.getDui()) %></td>
                        <td><%= escapar(cliente.getNombreCompleto()) %></td>
                        <td><%= escapar(cliente.getTelefono()) %></td>
                        <td><%= escapar(cliente.getEmail()) %></td>
                        <td><%= escapar(cliente.getDireccion()) %></td>
                        <td><%= escapar(cliente.getEstado()) %></td>

                        <td>
                            <div class="acciones">

                                <a class="boton editar"
                                   href="<%=request.getContextPath()%>/admin/clientes?accion=editar&id=<%=cliente.getCodigoCliente()%>">
                                    Editar
                                </a>

                                <form method="post"
                                      action="<%=request.getContextPath()%>/admin/clientes"
                                      onsubmit="return confirm('¿Está seguro de eliminar este cliente?');">

                                    <input type="hidden"
                                           name="accion"
                                           value="eliminar">

                                    <input type="hidden"
                                           name="id"
                                           value="<%=escapar(cliente.getCodigoCliente())%>">

                                    <button type="submit"
                                            class="boton eliminar">
                                        Eliminar
                                    </button>
                                </form>

                            </div>
                        </td>
                    </tr>

                <%  }
                   } else { %>

                    <tr>
                        <td colspan="8" class="vacio">
                            No hay clientes registrados.
                        </td>
                    </tr>

                <% } %>

            </tbody>
        </table>

    </div>

</div>

</body>
</html>
