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
    <title>Panel de Cajero | Sistema Bancario UDB</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/dashboard.css">
</head>
<body>
<header class="topbar">
    <div class="brand">UDB · SISTEMA BANCARIO<small>Plataforma de gestión bancaria</small></div>
    <div class="userbox"><span>Cajero</span><span class="avatar">U</span></div>
</header>
<main>
    <div class="eyebrow">Panel de Cajero</div>
    <h1>Bienvenido, ${sessionScope.nombreUsuario}</h1>
    <p class="lead">Accede a los módulos disponibles según tu perfil de usuario.</p>
    
<section class="grid">
    <a class="tile" href="${pageContext.request.contextPath}/cajero/operaciones">
        <div class="ico">⌕</div>
        <h2>Consulta de operaciones</h2>
        <p>Consulta los movimientos registrados en todas las cuentas.</p>
    </a>
    <a class="tile" href="${pageContext.request.contextPath}/cajero/depositos">
        <div class="ico">＋</div>
        <h2>Depósitos y retiros</h2>
        <p>Registra depósitos y retiros en cuentas bancarias.</p>
    </a>
    <a class="tile" href="${pageContext.request.contextPath}/cajero/transferencias">
        <div class="ico">⇄</div>
        <h2>Transferencias</h2>
        <p>Realiza transferencias entre cuentas bancarias.</p>
    </a>
</section>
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
