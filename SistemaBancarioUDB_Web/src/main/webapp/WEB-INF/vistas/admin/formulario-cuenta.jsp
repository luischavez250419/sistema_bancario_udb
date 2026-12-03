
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
    Cuenta_bancaria cuenta =
            (Cuenta_bancaria) request.getAttribute("cuenta");

    List<Cliente> clientes =
            (List<Cliente>) request.getAttribute("clientes");

    String error = (String) request.getAttribute("error");

    if (cuenta == null) {
        cuenta = new Cuenta_bancaria();
    }

    boolean editar = cuenta.getNumeroCuenta() != null
            && !cuenta.getNumeroCuenta().isEmpty();

    String numero = cuenta.getNumeroCuenta() == null
            ? "" : cuenta.getNumeroCuenta();

    String tipo = cuenta.getTipoCuenta() == null
            ? "" : cuenta.getTipoCuenta();

    String estado = cuenta.getEstado() == null
            ? "Activa" : cuenta.getEstado();

    String saldo = cuenta.getSaldo() == null
            ? "0.00" : cuenta.getSaldo().toPlainString();

    Cliente propietario = cuenta.getCliente();

    String duiPropietario = propietario == null
            ? "" : propietario.getDui();
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title><%= editar ? "Editar cuenta" : "Registrar cuenta" %></title>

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
            max-width: 700px;
            margin: 25px auto;
            background-color: white;
            padding: 35px;
            border-radius: 12px;
        }

        h1 {
            margin-top: 0;
            margin-bottom: 12px;
        }

        .descripcion {
            margin-bottom: 28px;
        }

        .campo {
            margin-bottom: 20px;
        }

        label {
            display: block;
            margin-bottom: 8px;
            font-weight: bold;
        }

        input, select {
            width: 100%;
            padding: 12px;
            border: 1px solid #ccd5e0;
            border-radius: 6px;
            font-size: 15px;
            color: #193b63;
            background-color: white;
        }

        input:focus, select:focus {
            outline: none;
            border-color: #287fa9;
        }

        input[readonly] {
            background-color: #edf1f5;
        }

        .botones {
            display: flex;
            gap: 12px;
            margin-top: 28px;
        }

        .boton {
            display: inline-block;
            padding: 12px 20px;
            border: none;
            border-radius: 6px;
            text-decoration: none;
            color: white;
            font-size: 14px;
            cursor: pointer;
        }

        .guardar {
            background-color: #285e96;
        }

        .cancelar {
            background-color: #687789;
        }

        .error {
            padding: 13px;
            margin-bottom: 20px;
            background-color: #f8dddd;
            color: #922b2b;
            border-radius: 6px;
        }

        .ayuda {
            color: #687789;
            font-size: 13px;
            margin-top: 6px;
        }
    </style>
</head>

<body>

<div class="contenedor">

    <h1>
        <%= editar ? "Editar cuenta bancaria" : "Registrar cuenta bancaria" %>
    </h1>

    <p class="descripcion">
        <%= editar
                ? "Actualice la información de la cuenta."
                : "Complete los datos para registrar una nueva cuenta." %>
    </p>

    <% if (error != null) { %>
        <div class="error">
            <%= escapar(error) %>
        </div>
    <% } %>

    <form method="POST"
          action="<%= request.getContextPath() %>/admin/cuentas">

        <input type="hidden" name="accion" value="guardar">

        <input type="hidden"
               name="numeroCuenta"
               value="<%= escapar(numero) %>">

        <% if (editar) { %>

            <div class="campo">
                <label>Número de cuenta</label>
                <input type="text"
                       value="<%= escapar(numero) %>"
                       readonly>
            </div>

            <div class="campo">
                <label>Propietario</label>
                <input type="text"
                       value="<%= escapar(propietario != null
                               ? propietario.getNombreCompleto()
                               : "Sin propietario") %>"
                       readonly>
                <p class="ayuda">
                    El propietario se conserva al editar la cuenta.
                </p>
            </div>

        <% } else { %>

            <div class="campo">
                <label for="dui">Propietario de la cuenta</label>

                <select id="dui" name="dui" required>

                    <option value="">Seleccione un cliente</option>

                    <% if (clientes != null) { %>
                        <% for (Cliente cliente : clientes) { %>

                            <% if ("Activo".equals(cliente.getEstado())) { %>

                                <option value="<%= escapar(cliente.getDui()) %>">
                                    <%= escapar(cliente.getNombreCompleto()) %>
                                    - <%= escapar(cliente.getDui()) %>
                                </option>

                            <% } %>

                        <% } %>
                    <% } %>

                </select>

                <p class="ayuda">
                    Solo se muestran clientes activos.
                </p>
            </div>

        <% } %>

        <div class="campo">
            <label for="tipoCuenta">Tipo de cuenta</label>

            <select id="tipoCuenta" name="tipoCuenta" required>

                <option value="">Seleccione el tipo de cuenta</option>

                <option value="Ahorro"
                    <%= "Ahorro".equals(tipo) ? "selected" : "" %>>
                    Ahorro
                </option>

                <option value="Corriente"
                    <%= "Corriente".equals(tipo) ? "selected" : "" %>>
                    Corriente
                </option>

            </select>
        </div>

        <div class="campo">
            <label for="saldo">Saldo</label>

            <input type="number"
                   id="saldo"
                   name="saldo"
                   min="0"
                   max="9999999999.99"
                   step="0.01"
                   value="<%= escapar(saldo) %>"
                   required>
        </div>

        <div class="campo">
            <label for="estado">Estado de la cuenta</label>

            <select id="estado" name="estado" required>

                <option value="Activa"
                    <%= "Activa".equals(estado) ? "selected" : "" %>>
                    Activa
                </option>

                <option value="Inactiva"
                    <%= "Inactiva".equals(estado) ? "selected" : "" %>>
                    Inactiva
                </option>

                <option value="Bloqueada"
                    <%= "Bloqueada".equals(estado) ? "selected" : "" %>>
                    Bloqueada
                </option>

            </select>
        </div>

        <div class="botones">

            <button type="submit" class="boton guardar">
                <%= editar ? "Guardar cambios" : "Registrar cuenta" %>
            </button>

            <a class="boton cancelar"
               href="<%= request.getContextPath() %>/admin/cuentas">
                ← Volver a cuentas
            </a>

        </div>

    </form>

</div>

</body>
</html>
