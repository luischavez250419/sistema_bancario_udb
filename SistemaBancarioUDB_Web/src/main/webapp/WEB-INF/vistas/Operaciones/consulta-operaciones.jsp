
<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core"%>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Consulta de operaciones | Sistema Bancario UDB</title>

<style>
*{box-sizing:border-box}
body{margin:0;background:#eef3f9;color:#17365d;font-family:Arial,sans-serif}
.bar{background:#102a43;color:white;padding:20px 5%;display:flex;justify-content:space-between;align-items:center}
.wrap{max-width:1200px;margin:32px auto;padding:0 20px}
.panel{background:white;border-radius:14px;padding:24px;box-shadow:0 4px 18px #102a4310}
.filter{display:flex;gap:12px;align-items:center;flex-wrap:wrap;margin:20px 0}
.filter select,.filter button,.back{padding:10px 14px;border-radius:7px;border:1px solid #cbd5e1}
.filter button{background:#2563a6;color:white;border:0;cursor:pointer}
.back{display:inline-block;background:#173b63;color:white;text-decoration:none}
.tablewrap{overflow-x:auto}
table{width:100%;border-collapse:collapse}
th,td{text-align:left;padding:12px;border-bottom:1px solid #dbe4ef;font-size:14px}
th{background:#1b3d65;color:white}
.empty{padding:20px;color:#64748b}
</style>
</head>

<body>

<header class="bar">
    <strong>UDB · SISTEMA BANCARIO</strong>
    <span>Panel de Cajero</span>
</header>

<main class="wrap">
<section class="panel">

<h1>Consulta de operaciones</h1>

<p>Historial general de depósitos, retiros y transferencias.</p>

<form class="filter" method="get"
      action="${pageContext.request.contextPath}/cajero/operaciones">

    <label for="cuenta">Filtrar por cuenta:</label>

    <select id="cuenta" name="cuenta">
        <option value="">Todas las cuentas</option>

        <c:forEach var="c" items="${cuentas}">
            <option value="${c.numeroCuenta}"
                <c:if test="${cuentaSeleccionada eq c.numeroCuenta}">
                    selected
                </c:if>>
                <c:out value="${c.numeroCuenta}"/>
                - <c:out value="${c.cliente.nombreCompleto}"/>
            </option>
        </c:forEach>
    </select>

    <button type="submit">Filtrar</button>

    <a href="${pageContext.request.contextPath}/cajero/operaciones">
        Limpiar
    </a>
</form>

<c:choose>

    <c:when test="${empty movimientos}">
        <div class="empty">
            No se encontraron operaciones.
        </div>
    </c:when>

    <c:otherwise>

        <div class="tablewrap">
        <table>

            <thead>
                <tr>
                    <th>Fecha y hora</th>
                    <th>Tipo</th>
                    <th>Cuenta origen</th>
                    <th>Cuenta destino</th>
                    <th>Monto</th>
                    <th>Descripción</th>
                </tr>
            </thead>

            <tbody>
                <c:forEach var="m" items="${movimientos}">
                    <tr>
                        <td><c:out value="${m.fechaHora}"/></td>
                        <td><c:out value="${m.tipo}"/></td>
                        <td><c:out value="${m.cuentaOrigen}"/></td>
                        <td><c:out value="${m.cuentaDestino}"/></td>
                        <td>$<c:out value="${m.monto}"/></td>
                        <td><c:out value="${m.descripcion}"/></td>
                    </tr>
                </c:forEach>
            </tbody>

        </table>
        </div>

    </c:otherwise>

</c:choose>

<p style="margin-top:24px">
    <a class="back"
       href="${pageContext.request.contextPath}/cajero/inicioCajero.jsp">
        ← Volver al panel
    </a>
</p>

</section>
</main>

</body>
</html>
