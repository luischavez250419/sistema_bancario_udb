
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Transferencias Bancarias</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<div class="container-fluid mt-4 px-4">
    <h3 class="mb-4">Operaciones Bancarias</h3>

    <div class="mb-4 d-flex gap-2 flex-wrap">
        <a class="btn btn-outline-success" href="${rutaDepositos}">Depósitos</a>
        <a class="btn btn-outline-warning" href="${rutaRetiros}">Retiros</a>
        <a class="btn btn-primary" href="${rutaTransferencias}">Transferencias</a>
    </div>

    <c:if test="${not empty mensajeExito}">
        <div class="alert alert-success alert-dismissible fade show">
            ${mensajeExito}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <c:if test="${not empty mensajeError}">
        <div class="alert alert-danger alert-dismissible fade show">
            ${mensajeError}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <div class="row g-4">

        <!-- FORMULARIO DE TRANSFERENCIA -->
        <div class="col-lg-5">
            <div class="card shadow-sm h-100">
                <div class="card-header bg-primary text-white">
                    <h5 class="mb-0">Transferencia entre Cuentas</h5>
                </div>

                <div class="card-body">
                    <form action="${rutaOperacion}" method="post">

                        <div class="mb-3">
                            <label for="cuentaOrigen" class="form-label">Cuenta de origen</label>
                            <select class="form-select" id="cuentaOrigen" name="cuentaOrigen" required>
                                <option value="" selected disabled>Seleccione cuenta de origen</option>
                                <c:forEach var="cuenta" items="${cuentas}">
                                    <option value="${cuenta.numeroCuenta}">
                                        ${cuenta.numeroCuenta} - ${cuenta.tipoCuenta}
                                    </option>
                                </c:forEach>
                            </select>
                        </div>

                        <div class="mb-3">
                            <label for="cuentaDestino" class="form-label">Cuenta de destino</label>
                            <input type="text" class="form-control"
                                   id="cuentaDestino" name="cuentaDestino"
                                   placeholder="Número de cuenta destino" required>
                        </div>

                        <div class="mb-3">
                            <label for="monto" class="form-label">Monto a transferir ($)</label>
                            <input type="number" step="0.01" min="0.01"
                                   class="form-control" id="monto" name="monto"
                                   placeholder="Ej. 75.00" required>
                        </div>

                        <div class="mb-3">
                            <label for="descripcion" class="form-label">Descripción</label>
                            <textarea class="form-control" id="descripcion"
                                      name="descripcion" rows="2" maxlength="150"
                                      placeholder="Ej. Pago o transferencia personal"></textarea>
                        </div>

                        <div class="d-flex justify-content-between">
                            <a href="${rutaRegreso}" class="btn btn-secondary">Volver</a>
                            <button type="submit" class="btn btn-primary">
                                Realizar Transferencia
                            </button>
                        </div>

                    </form>
                </div>
            </div>
        </div>

        <!-- LISTADO DE CUENTAS -->
        <div class="col-lg-7">
            <div class="card shadow-sm h-100">
                <div class="card-header bg-dark text-white">
                    <h5 class="mb-0">Cuentas de los Clientes</h5>
                </div>

                <div class="card-body">
                    <p class="text-muted small">
                        Seleccione una cuenta para utilizarla como origen o destino.
                    </p>

                    <div class="table-responsive">
                        <table class="table table-hover table-striped align-middle">
                            <thead class="table-light">
                                <tr>
                                    <th>Número de cuenta</th>
                                    <th>Tipo</th>
                                    <th>Saldo</th>
                                    <th>Estado</th>
                                    <th>Acción</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="cuenta" items="${cuentas}">
                                    <tr>
                                        <td>${cuenta.numeroCuenta}</td>
                                        <td>${cuenta.tipoCuenta}</td>
                                        <td>$${cuenta.saldo}</td>
                                        <td>${cuenta.estado}</td>
                                        <td>
                                            <div class="d-flex gap-1 flex-wrap">
                                                <button type="button"
                                                        class="btn btn-sm btn-outline-primary"
                                                        onclick="seleccionarOrigen('${cuenta.numeroCuenta}')">
                                                    Origen
                                                </button>

                                                <button type="button"
                                                        class="btn btn-sm btn-outline-success"
                                                        onclick="seleccionarDestino('${cuenta.numeroCuenta}')">
                                                    Destino
                                                </button>
                                            </div>
                                        </td>
                                    </tr>
                                </c:forEach>

                                <c:if test="${empty cuentas}">
                                    <tr>
                                        <td colspan="5" class="text-center text-muted">
                                            No hay cuentas disponibles.
                                        </td>
                                    </tr>
                                </c:if>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>

    </div>
</div>

<script>
function seleccionarOrigen(numero) {
    document.getElementById("cuentaOrigen").value = numero;
    document.getElementById("cuentaOrigen").focus();
}

function seleccionarDestino(numero) {
    document.getElementById("cuentaDestino").value = numero;
    document.getElementById("cuentaDestino").focus();
}
</script>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
