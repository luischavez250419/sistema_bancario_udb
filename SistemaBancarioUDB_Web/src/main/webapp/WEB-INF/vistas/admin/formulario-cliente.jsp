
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
    Cliente cliente = (Cliente) request.getAttribute("cliente");

    if (cliente == null) {
        cliente = new Cliente();
    }

    boolean editar = cliente.getCodigoCliente() != null
            && !cliente.getCodigoCliente().isEmpty();

    String error = (String) request.getAttribute("error");
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= editar ? "Editar cliente" : "Registrar cliente" %></title>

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

        .formulario {
            max-width: 650px;
            margin: 25px auto;
            padding: 30px;
            background: white;
            border-radius: 10px;
        }

        h1 {
            color: #17365d;
        }

        label {
            display: block;
            margin-top: 16px;
            margin-bottom: 7px;
            font-weight: bold;
        }

        input, select {
            width: 100%;
            padding: 11px;
            border: 1px solid #cbd4df;
            border-radius: 6px;
            font-size: 14px;
        }

        input:focus, select:focus {
            outline: 2px solid #9bbce0;
        }

        .botones {
            display: flex;
            gap: 12px;
            margin-top: 25px;
        }

        button, .volver {
            padding: 12px 18px;
            border: none;
            border-radius: 6px;
            color: white;
            cursor: pointer;
            text-decoration: none;
            font-size: 14px;
        }

        button {
            background: #245a91;
        }

        .volver {
            background: #68788a;
        }

        .error {
            background: #f8dddd;
            color: #8a2525;
            padding: 12px;
            border-radius: 6px;
        }
    </style>
</head>

<body>

<div class="formulario">

    <h1>
        <%= editar ? "Modificar cliente" : "Registrar cliente" %>
    </h1>

    <p>Complete la información del cliente.</p>

    <% if (error != null) { %>
        <div class="error"><%= escapar(error) %></div>
    <% } %>

    <form method="post"
          action="<%=request.getContextPath()%>/admin/clientes">

        <input type="hidden" name="accion" value="guardar">

        <input type="hidden"
               name="id"
               value="<%=escapar(cliente.getCodigoCliente())%>">

        <label for="dui">DUI *</label>
        <input type="text"
               id="dui"
               name="dui"
               placeholder="00000000-0"
               maxlength="10"
               pattern="[0-9]{8}-[0-9]"
               value="<%=escapar(cliente.getDui())%>"
               required>

        <label for="nombreCompleto">Nombre completo *</label>
        <input type="text"
               id="nombreCompleto"
               name="nombreCompleto"
               maxlength="100"
               value="<%=escapar(cliente.getNombreCompleto())%>"
               required>

        <label for="telefono">Teléfono *</label>
        <input type="tel"
               id="telefono"
               name="telefono"
               maxlength="15"
               value="<%=escapar(cliente.getTelefono())%>"
               required>

        <label for="correo">Correo electrónico</label>
        <input type="email"
               id="correo"
               name="correo"
               maxlength="100"
               value="<%=escapar(cliente.getEmail())%>">

        <label for="direccion">Dirección *</label>
        <input type="text"
               id="direccion"
               name="direccion"
               maxlength="200"
               value="<%=escapar(cliente.getDireccion())%>"
               required>

        <label for="estado">Estado *</label>

        <select id="estado" name="estado" required>
            <option value="Activo"
                <%= "Activo".equals(cliente.getEstado()) ? "selected" : "" %>>
                Activo
            </option>

            <option value="Inactivo"
                <%= "Inactivo".equals(cliente.getEstado()) ? "selected" : "" %>>
                Inactivo
            </option>

            <option value="Bloqueado"
                <%= "Bloqueado".equals(cliente.getEstado()) ? "selected" : "" %>>
                Bloqueado
            </option>
        </select>

        <div class="botones">

            <button type="submit">
                <%= editar ? "Guardar cambios" : "Registrar cliente" %>
            </button>

            <a class="volver"
               href="<%=request.getContextPath()%>/admin/clientes">
                Volver a clientes
            </a>

        </div>

    </form>

</div>

</body>
</html>
