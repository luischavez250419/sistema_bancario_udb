
package com.udb.web.servlets;

import excepciones.TransaccionExcepcion;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import servicios.DepositosRetirosServicio;
import sistema.Movimiento;
import java.math.BigDecimal;

@WebServlet(name = "RetirosServlet",
        urlPatterns = {"/cliente/retiros", "/cajero/retiros"})
public class RetirosServlet extends OperacionBaseServlet {

    private final DepositosRetirosServicio servicio =
            new DepositosRetirosServicio();

    @Override
    protected String getVista() {
        return "retiros";
    }

    @Override
    protected void ejecutarOperacion(
            HttpServletRequest request) throws Exception {

        String numeroCuenta = request.getParameter("numeroCuenta");

        if (numeroCuenta == null || numeroCuenta.isBlank()) {
            throw new TransaccionExcepcion(
                    "Debe seleccionar una cuenta.");
        }

        BigDecimal monto = leerMonto(request.getParameter("monto"));

        validarPropiedadSiCliente(request, numeroCuenta);

        Movimiento movimiento = servicio.realizarRetiro(
                numeroCuenta.trim(), monto);

        request.setAttribute(
                "mensajeExito",
                String.format(
                        "Retiro de $%.2f realizado correctamente desde la cuenta %s.",
                        monto, numeroCuenta.trim()));

        request.setAttribute("movimiento", movimiento);
    }
}
