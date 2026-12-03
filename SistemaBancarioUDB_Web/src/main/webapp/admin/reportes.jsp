
<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="java.util.List"%>
<%@page import="java.util.Map"%>
<%@page import="java.math.BigDecimal"%>
<%@page import="java.text.DecimalFormat"%>
<%
    if (session.getAttribute("csrfToken") == null) {
        session.setAttribute("csrfToken",
            java.util.UUID.randomUUID().toString());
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
        if (valor == null) return "";

        return valor.toString()
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
    }
%>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Módulo de Reportes | Sistema Bancario UDB</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/dashboard.css">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            background: #f3f6fb;
            color: #172338;
            font-family: Inter, Arial, sans-serif;
        }

        .reportes-header {
            background: #10233f;
            color: white;
            padding: 18px 4%;
            display: flex;
            justify-content: space-between;
            align-items: center;
            box-shadow: 0 4px 16px rgba(16,35,63,.12);
        }

        .marca {
            font-size: 18px;
            font-weight: 800;
        }

        .marca small {
            display: block;
            margin-top: 4px;
            color: #b8c7dc;
            font-size: 11px;
            font-weight: 400;
        }

        .usuario {
            display: flex;
            align-items: center;
            gap: 12px;
            font-size: 13px;
        }

        .avatar {
            width: 36px;
            height: 36px;
            border-radius: 50%;
            background: #24466f;
            display: grid;
            place-items: center;
            font-weight: 800;
        }

        .contenedor {
            width: min(1200px, 92%);
            margin: 38px auto;
        }

        .encabezado {
            margin-bottom: 26px;
        }

        .etiqueta {
            color: #1d4ed8;
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 1.3px;
            text-transform: uppercase;
        }

        h1 {
            color: #10233f;
            font-size: clamp(27px, 4vw, 36px);
            margin: 9px 0;
        }

        .descripcion {
            color: #64748b;
            line-height: 1.6;
            margin: 0;
        }

        .btn-volver {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            margin-top: 18px;
            padding: 10px 16px;
            border-radius: 9px;
            background: #10233f;
            color: white;
            text-decoration: none;
            font-size: 13px;
            font-weight: 700;
            transition: .2s;
        }

        .btn-volver:hover {
            background: #dce8ff;
        }

        .tarjeta {
            background: white;
            border: 1px solid #e5eaf2;
            border-radius: 16px;
            padding: 26px;
            margin-bottom: 22px;
            box-shadow: 0 8px 24px rgba(16,35,63,.04);
        }

        .tarjeta h2 {
            color: #10233f;
            font-size: 20px;
            margin: 0 0 8px;
        }

        .subtitulo {
            color: #64748b;
            font-size: 13px;
            margin-bottom: 22px;
        }

        .formulario {
            display: flex;
            flex-wrap: wrap;
            align-items: end;
            gap: 16px;
        }

        .campo {
            display: flex;
            flex-direction: column;
            gap: 8px;
            flex: 1;
            min-width: 180px;
        }

        .campo label {
            color: #475569;
            font-size: 13px;
            font-weight: 600;
        }

        .campo input,
        .campo select {
            width: 100%;
            padding: 12px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            background: white;
            color: #172338;
            font-size: 13px;
        }

        .campo input:focus,
        .campo select:focus {
            outline: none;
            border-color: #1d4ed8;
            box-shadow: 0 0 0 3px rgba(29,78,216,.10);
        }

        .acciones {
            display: flex;
            gap: 10px;
            align-items: center;
        }

        .btn {
            display: inline-block;
            padding: 12px 18px;
            border-radius: 8px;
            border: none;
            font-size: 13px;
            font-weight: 700;
            text-decoration: none;
            cursor: pointer;
            transition: .2s;
        }

        .btn-generar {
            background: #245a91;
            color: white;
        }

        .btn-generar:hover {
            background: #12556d;
        }

        .btn-limpiar {
            background: #f1f5f9;
            color: #475569;
        }

        .btn-limpiar:hover {
            background: #e2e8f0;
        }

        .btn-salir {
            background: transparent;
            color: white;
            border: 1px solid rgba(255,255,255,.3);
            padding: 9px 14px;
        }

        .resultado-titulo {
            color: #10233f;
            font-size: 20px;
            margin: 0 0 20px;
        }

        .tabla-contenedor {
            width: 100%;
            overflow-x: auto;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            font-size: 13px;
            white-space: nowrap;
        }

        thead {
            background: #10233f;
            color: white;
        }

        th {
            padding: 14px 12px;
            text-align: left;
            font-weight: 700;
        }

        td {
            padding: 13px 12px;
            border-bottom: 1px solid #e5eaf2;
            color: #334155;
        }

        tbody tr:nth-child(even) {
            background: #f8fafc;
        }

        tbody tr:hover {
            background: #eef4ff;
        }

        .sin-resultados {
            text-align: center;
            padding: 28px;
            color: #64748b;
        }

        .total {
            background: #eaf7f6;
            border: 1px solid #ccebe7;
            border-radius: 12px;
            padding: 24px;
            margin-top: 12px;
        }

        .total span {
            display: block;
            color: #155e59;
            font-size: 13px;
            font-weight: 600;
        }

        .total strong {
            display: block;
            margin-top: 8px;
            color: #10233f;
            font-size: 32px;
        }

        .alerta {
            padding: 14px 18px;
            border-radius: 10px;
            margin-bottom: 20px;
            background: #fef2f2;
            border: 1px solid #fecaca;
            color: #b91c1c;
            font-size: 13px;
        }

        .pie {
            text-align: center;
            color: #94a3b8;
            font-size: 12px;
            padding: 24px 0;
        }

        @media(max-width: 650px) {
            .reportes-header {
                align-items: flex-start;
                gap: 12px;
            }

            .contenedor {
                width: 94%;
                margin: 24px auto;
            }

            .tarjeta {
                padding: 18px;
            }

            .formulario {
                flex-direction: column;
                align-items: stretch;
            }

            .acciones {
                flex-wrap: wrap;
            }
        }
    </style>
</head>

<body>

<header class="reportes-header">
    <div class="marca">
        UDB · SISTEMA BANCARIO
        <small>Plataforma de gestión bancaria</small>
    </div>

    <div class="usuario">
        <span>Administrador</span>
        <span class="avatar">U</span>
    </div>
</header>

<main class="contenedor">

    <section class="encabezado">
        <div class="etiqueta">Administración del sistema</div>

        <h1>Módulo de Reportes</h1>

        <p class="descripcion">
            Consulta y generación de reportes administrativos.
            Visualiza información relevante de las operaciones bancarias.
        </p>

        <a class="btn-volver"
           href="${pageContext.request.contextPath}/admin/inicioAdmin.jsp">
            ← Volver al panel de administrador
        </a>
    </section>

    <section class="tarjeta">

        <h2>Seleccionar reporte</h2>

        <p class="subtitulo">
            Selecciona el tipo de información que deseas consultar.
        </p>

        <form action="${pageContext.request.contextPath}/admin/reportes"
              method="GET">

            <div class="formulario">

                <div class="campo">
                    <label for="tipoReporte">Tipo de reporte</label>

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
                </div>

                <div id="filtrosFechas" class="campo"
                     style="display:none;">

                    <label for="fechaInicio">Fecha inicial</label>

                    <input type="date" id="fechaInicio"
                           name="fechaInicio"
                           value="<%= escaparHTML(request.getAttribute("fechaInicio")) %>">

                    <label for="fechaFin">Fecha final</label>

                    <input type="date" id="fechaFin"
                           name="fechaFin"
                           value="<%= escaparHTML(request.getAttribute("fechaFin")) %>">
                </div>

                <div id="filtroCuenta" class="campo"
                     style="display:none;">

                    <label for="numeroCuenta">Número de cuenta</label>

                    <input type="text" name="numeroCuenta"
                           id="numeroCuenta"
                           placeholder="Ej. 7123681428"
                           value="<%= escaparHTML(request.getAttribute("numeroCuenta")) %>">
                </div>

                <div class="acciones">

                    <button type="submit" class="btn btn-generar">
                        Generar reporte
                    </button>

                    <a class="btn btn-limpiar"
                       href="${pageContext.request.contextPath}/admin/reportes">
                        Limpiar
                    </a>

                </div>

            </div>
        </form>
    </section>

    <%
        String error = (String) request.getAttribute("error");

        if (error != null) {
    %>

        <div class="alerta">
            <strong>No se pudo generar el reporte:</strong>
            <%= escaparHTML(error) %>
        </div>

    <%
        }
    %>

    <% if (tipoReporte != null && error == null) { %>

        <section class="tarjeta">

            <h2 class="resultado-titulo">
                <%= escaparHTML(request.getAttribute("tituloReporte")) %>
            </h2>

            <% if (columnas != null) { %>

                <div class="tabla-contenedor">

                    <table>
                        <thead>
                            <tr>
                                <% for (String encabezado : encabezados) { %>
                                    <th><%= encabezado %></th>
                                <% } %>
                            </tr>
                        </thead>

                        <tbody>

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
                                    <td colspan="<%= columnas.length %>"
                                        class="sin-resultados">
                                        No se encontraron resultados para este reporte.
                                    </td>
                                </tr>

                            <% } %>

                        </tbody>
                    </table>

                </div>

            <% } else if (total != null) { %>

                <div class="total">
                    <span>Resultado total del reporte</span>

                    <strong>
                        $<%= formatoMoneda.format(total) %>
                    </strong>
                </div>

            <% } %>

        </section>

    <% } %>

    <form action="${pageContext.request.contextPath}/cerrar-sesion"
          method="POST">

        <input type="hidden"
               name="csrfToken"
               value="${sessionScope.csrfToken}">

        <button type="submit" class="btn btn-salir">
            Cerrar sesión
        </button>

    </form>

    <footer class="pie">
        Sistema Bancario UDB · Módulo de administración
    </footer>

</main>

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
            reportesConFecha.includes(tipo) ? "flex" : "none";

        filtroCuenta.style.display =
            tipo === "transaccionesPorCuenta" ? "flex" : "none";

        numeroCuenta.required =
            tipo === "transaccionesPorCuenta";
    }

    mostrarFiltros();
</script>

</body>
</html>
