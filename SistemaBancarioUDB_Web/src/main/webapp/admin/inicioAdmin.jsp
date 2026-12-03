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
    <title>Panel de Administrador | Sistema Bancario UDB</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/dashboard.css">
</head>
<body>
<header class="topbar">
    <div class="brand">UDB · SISTEMA BANCARIO<small>Plataforma de gestión bancaria</small></div>
    <div class="userbox"><span>Administrador</span><span class="avatar">U</span></div>
</header>
<main>
    <div class="eyebrow">Panel de Administrador</div>
    <h1>Bienvenido, ${sessionScope.nombreUsuario}</h1>
    <p class="lead">Accede a los módulos disponibles según tu perfil de usuario.</p>
    <section class="grid">
        <a class="tile" href="${pageContext.request.contextPath}/admin/clientes">
            <div class="ico">♙</div><h2>Gestión de clientes</h2><p>Consultar, registrar y administrar clientes.</p><span class="arrow">Abrir módulo →</span>
        </a>
<a class="tile" href="${pageContext.request.contextPath}/admin/cuentas">
            <div class="ico">▣</div><h2>Gestión de cuentas</h2><p>Consultar y administrar cuentas bancarias.</p><span class="arrow">Abrir módulo →</span>
        </a>
<a class="tile" href="${pageContext.request.contextPath}/admin/reportes">
            <div class="ico">▤</div><h2>Reportes bancarios</h2><p>Consultar reportes e indicadores del banco.</p><span class="arrow">Abrir módulo →</span>
        </a>
    </section>
    <div class="notice">Desde este panel puedes administrar los registros principales y consultar los reportes del sistema.</div>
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
