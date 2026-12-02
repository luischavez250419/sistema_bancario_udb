<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.text.DecimalFormat"%>
<%
    if (session.getAttribute("csrfToken") == null) {
        session.setAttribute(
            "csrfToken",
            java.util.UUID.randomUUID().toString()
        );
    }

    DecimalFormat formatoMoneda = new DecimalFormat("#,##0.00");

    String tipoReporte = (String) request.getAttribute("tipoReporte");

    List<Map<String, Object>> resultado =
        (List<Map<String, Object>>) request.getAttribute("resultadoReporte");

    BigDecimal total =
        (BigDecimal) request.getAttribute("totalReporte");

    String[] columnas = null;
    String[] encabezados = null;

    if ("cuentasActivas".equals(tipoReporte)
            || "cuentasBloqueadas".equals(tipoReporte)) {

        columnas = new String[]{
            "numero_cuenta", "tipo_cuenta", "saldo", "titular"
        };

        encabezados = new String[]{
            "Número de cuenta", "Tipo de cuenta", "Saldo", "Titular"
        };

    } else if ("clientesRegistrados".equals(tipoReporte)) {

        columnas = new String[]{
            "codigo", "dui", "nombre", "telefono", "estado"
        };

        encabezados = new String[]{
            "Código", "DUI", "Nombre", "Teléfono", "Estado"
        };

    } else if ("historialTransacciones".equals(tipoReporte)
            || "transaccionesPorCuenta".equals(tipoReporte)) {

        columnas = new String[]{
            "id_movimiento", "tipo_movimiento", "cuenta_origen",
            "cuenta_destino", "titular_origen", "titular_destino",
            "monto", "fecha_hora", "descripcion"
        };

        encabezados = new String[]{
            "ID", "Tipo", "Cuenta origen", "Cuenta destino",
            "Titular origen", "Titular destino", "Monto",
            "Fecha", "Descripción"
        };
    }
%>

<%!
    private String escaparHTML(Object valor) {
        if (valor == null) {
            return "";
        }

        return valor.toString()
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

<!DOCTYPE html>
<html>

    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>Módulo de Reportes</title>
    </head>

    <body>

        <h1>Módulo de Reportes</h1>

        <p>Bienvenido, ${sessionScope.nombreUsuario}</p>

        <p>Consulta y generación de reportes administrativos.</p>

        <p>
            <a href="${pageContext.request.contextPath}/admin/inicioAdmin.jsp">
                Volver al panel principal
            </a>
        </p>

        <form action="${pageContext.request.contextPath}/cerrar-sesion"
              method="POST">

            <input type="hidden"
                   name="csrfToken"
                   value="${sessionScope.csrfToken}">

            <button type="submit">Cerrar sesión</button>

        </form>

        <hr>

        <h2>Seleccionar reporte</h2>

        <form action="${pageContext.request.contextPath}/admin/reportes"
              method="GET">

            <label>Tipo de reporte:</label>

            <select name="tipoReporte" id="tipoReporte"
                    onchange="mostrarFiltros()" required>

                <option value="">Selecciona un reporte</option>

                <option value="cuentasActivas"
                    <%= "cuentasActivas".equals(tipoReporte) ? "selected" : "" %>>
                    Cuentas activas
                </option>

                <option value="cuentasBloqueadas"
                    <%= "cuentasBloqueadas".equals(tipoReporte) ? "selected" : "" %>>
                    Cuentas bloqueadas
                </option>

                <option value="clientesRegistrados"
                    <%= "clientesRegistrados".equals(tipoReporte) ? "selected" : "" %>>
                    Clientes registrados
                </option>

                <option value="historialTransacciones"
                    <%= "historialTransacciones".equals(tipoReporte) ? "selected" : "" %>>
                    Historial de transacciones
                </option>

                <option value="transaccionesPorCuenta"
                    <%= "transaccionesPorCuenta".equals(tipoReporte) ? "selected" : "" %>>
                    Transacciones por cuenta
                </option>

                <option value="totalDepositado"
                    <%= "totalDepositado".equals(tipoReporte) ? "selected" : "" %>>
                    Total depositado
                </option>

                <option value="totalRetirado"
                    <%= "totalRetirado".equals(tipoReporte) ? "selected" : "" %>>
                    Total retirado
                </option>

                <option value="totalTransferido"
                    <%= "totalTransferido".equals(tipoReporte) ? "selected" : "" %>>
                    Total transferido
                </option>

            </select>

            <div id="filtrosFechas" style="display:none;">

                <p>
                    <label>Fecha inicial:</label>
                    <input type="date" name="fechaInicio"
                           value="<%= escaparHTML(request.getAttribute("fechaInicio")) %>">

                    <label>Fecha final:</label>
                    <input type="date" name="fechaFin"
                           value="<%= escaparHTML(request.getAttribute("fechaFin")) %>">
                </p>

            </div>

            <div id="filtroCuenta" style="display:none;">

                <p>
                    <label>Número de cuenta:</label>
                    <input type="text" name="numeroCuenta" id="numeroCuenta"
                           value="<%= escaparHTML(request.getAttribute("numeroCuenta")) %>">
                </p>

            </div>

            <button type="submit">Generar reporte</button>

            <a href="${pageContext.request.contextPath}/admin/reportes">
                Limpiar
            </a>

        </form>

        <hr>

        <%
            String error = (String) request.getAttribute("error");

            if (error != null) {
        %>
            <p style="color:red;">
                <%= escaparHTML(error) %>
            </p>
        <%
            }
        %>

        <% if (tipoReporte != null && error == null) { %>

            <h2>${requestScope.tituloReporte}</h2>

            <% if (columnas != null) { %>

                <table border="1" cellpadding="5">

                    <tr>
                        <% for (String encabezado : encabezados) { %>
                            <th><%= encabezado %></th>
                        <% } %>
                    </tr>

                    <% if (resultado != null && !resultado.isEmpty()) { %>

                        <% for (Map<String, Object> fila : resultado) { %>

                            <tr>
                                <% for (String columna : columnas) { %>

                                    <td>
                                        <%
                                            Object valor = fila.get(columna);

                                            if ("saldo".equals(columna)
                                                    || "monto".equals(columna)) {
                                                valor = valor != null
                                                        ? "$" + formatoMoneda.format(valor)
                                                        : "$0.00";
                                            }

                                            out.print(escaparHTML(valor));
                                        %>
                                    </td>

                                <% } %>
                            </tr>

                        <% } %>

                    <% } else { %>

                        <tr>
                            <td colspan="<%= columnas.length %>">
                                No se encontraron resultados.
                            </td>
                        </tr>

                    <% } %>

                </table>

            <% } else if (total != null) { %>

                <h3>
                    Resultado: $<%= formatoMoneda.format(total) %>
                </h3>

            <% } %>

        <% } %>

        <script>

            function mostrarFiltros() {

                var tipo = document.getElementById("tipoReporte").value;

                var filtrosFechas =
                    document.getElementById("filtrosFechas");

                var filtroCuenta =
                    document.getElementById("filtroCuenta");

                var numeroCuenta =
                    document.getElementById("numeroCuenta");

                var reportesConFecha = [
                    "historialTransacciones",
                    "transaccionesPorCuenta",
                    "totalDepositado",
                    "totalRetirado",
                    "totalTransferido"
                ];

                filtrosFechas.style.display =
                    reportesConFecha.includes(tipo) ? "block" : "none";

                filtroCuenta.style.display =
                    tipo === "transaccionesPorCuenta" ? "block" : "none";

                numeroCuenta.required =
                    tipo === "transaccionesPorCuenta";
            }

            mostrarFiltros();

        </script>

    </body>
</html>
