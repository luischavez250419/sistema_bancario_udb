<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("csrfToken") == null) {
        session.setAttribute("csrfToken", java.util.UUID.randomUUID().toString());
    }
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Portal de Cliente | Sistema Bancario UDB</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/dashboard.css">
</head>
<body>
<header class="topbar">
    <div class="brand">UDB · SISTEMA BANCARIO<small>Plataforma de gestión bancaria</small></div>
    <div class="userbox"><span>Cliente</span><span class="avatar">C</span></div>
</header>
<main>
    <div class="eyebrow">Panel de Cliente</div>
    <h1>Bienvenido, ${sessionScope.nombreUsuario}</h1>
    <p class="lead">Accede a los módulos disponibles según tu perfil de usuario.</p>
    <section class="grid">
        <a class="tile" href="${pageContext.request.contextPath}/portal-cliente">
            <div class="ico">▣</div><h2>Mis cuentas, saldos y movimientos</h2><p>Consulta tus cuentas y selecciona una para ver su saldo o historial.</p><span class="arrow">Abrir módulo →</span>
        </a>
    </section>
    <div class="notice">Solo puedes consultar la información de las cuentas vinculadas a tu usuario.</div>
    <div class="footer">
        <span style="color:#64748b;font-size:12px">Sesión protegida · Sistema Bancario UDB</span>
        <form action="${pageContext.request.contextPath}/cerrar-sesion" method="POST">
            <input type="hidden" name="csrfToken" value="${sessionScope.csrfToken}">
            <button class="btn btn-logout" type="submit">Cerrar sesión</button>
        </form>
    </div>
</main>
</body>
</html>
