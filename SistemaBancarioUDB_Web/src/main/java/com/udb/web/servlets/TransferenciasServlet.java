
package com.udb.web.servlets;

import excepciones.TransaccionExcepcion;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import servicios.TransferenciasServicio;
import sistema.Movimiento;
import java.math.BigDecimal;

@WebServlet(name = "TransferenciasServlet",
        urlPatterns = {"/cliente/transferencias", "/cajero/transferencias"})
public class TransferenciasServlet extends OperacionBaseServlet {

    private final TransferenciasServicio servicio =
            new TransferenciasServicio();

    @Override
    protected String getVista() {
        return "transferencias";
    }

    @Override
    protected void ejecutarOperacion(
            HttpServletRequest request) throws Exception {

        String origen = request.getParameter("cuentaOrigen");
        String destino = request.getParameter("cuentaDestino");
        String descripcion = request.getParameter("descripcion");

        if (origen == null || origen.isBlank()) {
            throw new TransaccionExcepcion(
                    "Debe seleccionar una cuenta de origen.");
        }

        if (destino == null || destino.isBlank()) {
            throw new TransaccionExcepcion(
                    "Debe ingresar la cuenta de destino.");
        }

        BigDecimal monto = leerMonto(request.getParameter("monto"));

        validarPropiedadSiCliente(request, origen);

        Movimiento movimiento;

        if (descripcion == null || descripcion.isBlank()) {
            movimiento = servicio.realizarTransferencia(
                    origen.trim(), destino.trim(), monto);
        } else {
            movimiento = servicio.realizarTransferencia(
                    origen.trim(),
                    destino.trim(),
                    monto,
                    descripcion.trim());
        }

        request.setAttribute(
                "mensajeExito",
                String.format(
                        "Transferencia de $%.2f realizada desde %s hacia %s.",
                        monto, origen.trim(), destino.trim()));

        request.setAttribute("movimiento", movimiento);
    }
}
