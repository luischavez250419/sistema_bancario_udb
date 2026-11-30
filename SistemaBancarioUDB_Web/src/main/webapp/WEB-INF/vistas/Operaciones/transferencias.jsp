<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Transferencias Bancarias</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
<div class="container mt-5" style="max-width: 650px;">
    <div class="card shadow-sm">
        <div class="card-header bg-primary text-white">
            <h4 class="mb-0">Transferencia entre Cuentas</h4>
        </div>
        <div class="card-body">
            <c:if test="${not empty mensajeExito}">
                <div class="alert alert-success alert-dismissible fade show" role="alert">
                    ${mensajeExito}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>
            <c:if test="${not empty mensajeError}">
                <div class="alert alert-danger alert-dismissible fade show" role="alert">
                    ${mensajeError}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>

            <form action="${pageContext.request.contextPath}/cliente/transferencias" method="post">
                <div class="mb-3">
                    <label for="cuentaOrigen" class="form-label">Cuenta de origen</label>
                    <select class="form-select" id="cuentaOrigen" name="cuentaOrigen" required>
                        <option value="" selected disabled>-- Seleccione su cuenta de origen --</option>
                        <c:forEach var="cuenta" items="${cuentas}">
                            <option value="${cuenta.numeroCuenta}">
                                ${cuenta.numeroCuenta} - ${cuenta.tipoCuenta} (Disponible: $${cuenta.saldo}) [${cuenta.estado}]
                            </option>
                        </c:forEach>
                    </select>
                </div>

                <div class="mb-3">
                    <label for="cuentaDestino" class="form-label">Cuenta de destino</label>
                    <input type="text" class="form-control" id="cuentaDestino" name="cuentaDestino"
                           placeholder="Ingrese el número de cuenta destino" required>
                </div>

                <div class="mb-3">
                    <label for="monto" class="form-label">Monto a transferir ($)</label>
                    <input type="number" step="0.01" min="0.01" class="form-control"
                           id="monto" name="monto" placeholder="Ej. 75.00" required>
                </div>

                <div class="mb-3">
                    <label for="descripcion" class="form-label">Descripción</label>
                    <textarea class="form-control" id="descripcion" name="descripcion" rows="2"
                              maxlength="150" placeholder="Ej. Pago o transferencia personal"></textarea>
                </div>

                <div class="d-flex justify-content-between">
                    <a href="${pageContext.request.contextPath}/cliente/inicioCliente.jsp" class="btn btn-secondary">Volver</a>
                    <button type="submit" class="btn btn-primary">Realizar Transferencia</button>
                </div>
            </form>
        </div>
    </div>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
