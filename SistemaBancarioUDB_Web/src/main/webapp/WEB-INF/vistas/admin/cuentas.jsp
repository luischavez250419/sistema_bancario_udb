
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="sistema.Cuenta_bancaria"%>
<%@page import="sistema.Cliente"%>

<%!
    private String escapar(String texto) {
        if (texto == null) {
            return "";
        }

        return texto.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>

<%
    List<Cuenta_bancaria> cuentas =
            (List<Cuenta_bancaria>) request.getAttribute("cuentas");

    String mensaje = (String) session.getAttribute("mensaje");
    String error = (String) request.getAttribute("error");

    if (mensaje != null) {
        session.removeAttribute("mensaje");
    }
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gestión de cuentas</title>

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            padding: 35px;
            font-family: Arial, sans-serif;
            background-color: #f1f4f9;
            color: #193b63;
        }

        .contenedor {
            max-width: 1250px;
            margin: auto;
        }

        .encabezado {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 35px;
            gap: 20px;
        }

        h1 {
            margin: 0 0 15px;
            font-size: 32px;
        }

        .descripcion {
            margin: 0;
            font-size: 16px;
        }

        .boton {
            display: inline-block;
            padding: 12px 18px;
            border: none;
            border-radius: 6px;
            text-decoration: none;
            color: white;
            font-size: 14px;
            cursor: pointer;
        }

        .boton-nuevo {
            background-color: #285e96;
        }

        .boton-editar {
            background-color: #287fa9;
        }

        .boton-eliminar {
            background-color: #bd3030;
        }

        .tabla-contenedor {
            background-color: white;
            padding: 18px;
            border-radius: 12px;
            overflow-x: auto;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            min-width: 850px;
        }

        th {
            padding: 13px 12px;
            background-color: #193b63;
            color: white;
            text-align: left;
        }

        td {
            padding: 15px 12px;
            border-bottom: 1px solid #dce3ec;
        }

        .acciones {
            display: flex;
            gap: 8px;
        }

        .mensaje {
            padding: 13px;
            margin-bottom: 20px;
            background-color: #d8f0df;
            color: #205b32;
            border-radius: 6px;
        }

        .error {
            padding: 13px;
            margin-bottom: 20px;
            background-color: #f8dddd;
            color: #922b2b;
            border-radius: 6px;
        }

        .vacio {
            text-align: center;
            padding: 25px;
            color: #666;
        }

        @media (max-width: 650px) {
            body {
                padding: 18px;
            }

            .encabezado {
                align-items: flex-start;
                flex-direction: column;
            }
        }
    </style>
</head>

<body>

<div class="contenedor">

    <div class="encabezado">
        <div>
            <h1>Gestión de cuentas</h1>
            <p>Administración de cuentas bancarias del sistema.</p>
            
            <a class="boton"
   style="background-color:#193b63"
   href="<%=request.getContextPath()%>/admin/inicioAdmin.jsp">
    ← Volver al panel
</a>
            
        </div>
       
        
        
        <a class="boton boton-nuevo"
           href="<%= request.getContextPath() %>/admin/cuentas?accion=nuevo">
            + Registrar cuenta
        </a>
            
           
    </div>

    <% if (mensaje != null) { %>
        <div class="mensaje">
            <%= escapar(mensaje) %>
        </div>
    <% } %>

    <% if (error != null) { %>
        <div class="error">
            <%= escapar(error) %>
        </div>
    <% } %>
    

    <div class="tabla-contenedor">

        <table>
            <thead>
                <tr>
                    <th>Número de cuenta</th>
                    <th>Propietario</th>
                    <th>Tipo de cuenta</th>
                    <th>Saldo</th>
                    <th>Estado</th>
                    <th>Acciones</th>
                </tr>
            </thead>

            <tbody>

                <% if (cuentas != null && !cuentas.isEmpty()) { %>

                    <% for (Cuenta_bancaria cuenta : cuentas) { %>

                        <%
                            Cliente propietario = cuenta.getCliente();

                            String nombrePropietario =
                                    propietario != null
                                    ? propietario.getNombreCompleto()
                                    : "Sin propietario";
                        %>

                        <tr>
                            <td>
                                <%= escapar(cuenta.getNumeroCuenta()) %>
                            </td>

                            <td>
                                <%= escapar(nombrePropietario) %>
                            </td>

                            <td>
                                <%= escapar(cuenta.getTipoCuenta()) %>
                            </td>

                            <td>
                                $<%= cuenta.getSaldo() != null
                                        ? cuenta.getSaldo().toPlainString()
                                        : "0.00" %>
                            </td>

                            <td>
                                <%= escapar(cuenta.getEstado()) %>
                            </td>

                            <td>
                                <div class="acciones">

                                    <a class="boton boton-editar"
                                       href="<%= request.getContextPath() %>/admin/cuentas?accion=editar&amp;numero=<%= escapar(cuenta.getNumeroCuenta()) %>">
                                        Editar
                                    </a>

                                    <form method="POST"
                                          action="<%= request.getContextPath() %>/admin/cuentas"
                                          onsubmit="return confirm('¿Está seguro de eliminar esta cuenta?');">

                                        <input type="hidden"
                                               name="accion"
                                               value="eliminar">

                                        <input type="hidden"
                                               name="numeroCuenta"
                                               value="<%= escapar(cuenta.getNumeroCuenta()) %>">

                                        <button type="submit"
                                                class="boton boton-eliminar">
                                            Eliminar
                                        </button>

                                    </form>

                                </div>
                            </td>
                        </tr>

                    <% } %>

                <% } else { %>

                    <tr>
                        <td colspan="6" class="vacio">
                            No hay cuentas bancarias registradas.
                        </td>
                    </tr>

                <% } %>

            </tbody>
        </table>

    </div>

</div>

</body>
</html>
