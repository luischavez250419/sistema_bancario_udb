
package com.udb.web.servlets;

import excepciones.TransaccionExcepcion;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import servicios.DepositosRetirosServicio;
import sistema.Movimiento;
import java.math.BigDecimal;

@WebServlet(name = "DepositosServlet",
        urlPatterns = {"/cliente/depositos", "/cajero/depositos"})
public class DepositosServlet extends OperacionBaseServlet {

    private final DepositosRetirosServicio servicio =
            new DepositosRetirosServicio();

    @Override
    protected String getVista() {
        return "depositos";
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

        Movimiento movimiento = servicio.realizarDeposito(
                numeroCuenta.trim(), monto);

        request.setAttribute(
                "mensajeExito",
                String.format(
                        "Depósito de $%.2f realizado correctamente en la cuenta %s.",
                        monto, numeroCuenta.trim()));

        request.setAttribute("movimiento", movimiento);
    }
}
