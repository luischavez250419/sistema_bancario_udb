
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Retiros Bancarios</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">

<div class="container-fluid mt-4 px-4">
    <h3 class="mb-4">Operaciones Bancarias</h3>

    <div class="mb-4 d-flex gap-2 flex-wrap">
        <a class="btn btn-outline-success" href="${rutaDepositos}">Depósitos</a>
        <a class="btn btn-warning" href="${rutaRetiros}">Retiros</a>
        <a class="btn btn-outline-primary" href="${rutaTransferencias}">Transferencias</a>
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

        <!-- FORMULARIO DE RETIRO -->
        <div class="col-lg-5">
            <div class="card shadow-sm h-100">
                <div class="card-header bg-warning text-dark">
                    <h5 class="mb-0">Realizar Retiro</h5>
                </div>

                <div class="card-body">
                    <form action="${rutaOperacion}" method="post">

                        <div class="mb-3">
                            <label for="numeroCuenta" class="form-label">Número de cuenta</label>
                            <select class="form-select" id="numeroCuenta" name="numeroCuenta" required>
                                <option value="" selected disabled>Seleccione una cuenta</option>
                                <c:forEach var="cuenta" items="${cuentas}">
                                    <option value="${cuenta.numeroCuenta}">
                                        ${cuenta.numeroCuenta} - ${cuenta.tipoCuenta}
                                    </option>
                                </c:forEach>
                            </select>
                        </div>

                        <div class="mb-3">
                            <label for="monto" class="form-label">Monto a retirar ($)</label>
                            <input type="text" inputmode="decimal"
                                   class="form-control" id="monto" name="monto"
                                   placeholder="Ej. 50.00"
                                   pattern="[0-9]+(\.[0-9]{1,2})?" required>
                        </div>

                        <div class="d-flex justify-content-between">
                            <a href="${rutaRegreso}" class="btn btn-secondary">Volver</a>
                            <button type="submit" class="btn btn-warning">
                                Confirmar Retiro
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
                                            <button type="button"
                                                    class="btn btn-sm btn-outline-warning"
                                                    onclick="seleccionarCuenta('${cuenta.numeroCuenta}')">
                                                Seleccionar
                                            </button>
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
function seleccionarCuenta(numero) {
    document.getElementById("numeroCuenta").value = numero;
    document.getElementById("numeroCuenta").focus();
}
</script>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
