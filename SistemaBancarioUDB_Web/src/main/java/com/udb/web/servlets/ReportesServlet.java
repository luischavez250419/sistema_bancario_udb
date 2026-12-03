package com.udb.web.servlets;

import servicios.ReportesServicio;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeParseException;

@WebServlet("/admin/reportes")
public class ReportesServlet extends HttpServlet {

    private final ReportesServicio reportesServicio =
            new ReportesServicio();

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession sesion = request.getSession(false);

        if (sesion == null
                || !"Administrador".equals(sesion.getAttribute("rol"))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String tipoReporte = request.getParameter("tipoReporte");

        request.setAttribute("tipoReporte", tipoReporte);
        request.setAttribute("fechaInicio", request.getParameter("fechaInicio"));
        request.setAttribute("fechaFin", request.getParameter("fechaFin"));
        request.setAttribute("numeroCuenta", request.getParameter("numeroCuenta"));

        if (tipoReporte == null || tipoReporte.isBlank()) {
            request.getRequestDispatcher("/admin/reportes.jsp")
                    .forward(request, response);
            return;
        }

        try {
            String fechaInicioTexto = request.getParameter("fechaInicio");
            String fechaFinTexto = request.getParameter("fechaFin");
            String numeroCuenta = request.getParameter("numeroCuenta");

            LocalDateTime fechaInicio = convertirFechaInicio(fechaInicioTexto);
            LocalDateTime fechaFin = convertirFechaFin(fechaFinTexto);

            if (fechaInicio != null && fechaFin != null
                    && fechaInicio.isAfter(fechaFin)) {
                throw new IllegalArgumentException(
                        "La fecha inicial no puede ser posterior a la fecha final."
                );
            }

            switch (tipoReporte) {

                case "cuentasActivas":
                    request.setAttribute("tituloReporte", "Cuentas activas");
                    request.setAttribute(
                            "resultadoReporte",
                            reportesServicio.obtenerCuentasActivas()
                    );
                    break;

                case "cuentasBloqueadas":
                    request.setAttribute("tituloReporte", "Cuentas bloqueadas");
                    request.setAttribute(
                            "resultadoReporte",
                            reportesServicio.obtenerCuentasBloqueadas()
                    );
                    break;

                case "clientesRegistrados":
                    request.setAttribute("tituloReporte", "Clientes registrados");
                    request.setAttribute(
                            "resultadoReporte",
                            reportesServicio.obtenerClientesRegistrados()
                    );
                    break;

                case "historialTransacciones":
                    request.setAttribute("tituloReporte", "Historial de transacciones");
                    request.setAttribute(
                            "resultadoReporte",
                            reportesServicio.obtenerHistorialTransacciones(
                                    fechaInicio, fechaFin
                            )
                    );
                    break;

                case "transaccionesPorCuenta":
                    request.setAttribute("tituloReporte", "Transacciones por cuenta");
                    request.setAttribute(
                            "resultadoReporte",
                            reportesServicio.obtenerTransaccionesPorCuenta(
                                    numeroCuenta, fechaInicio, fechaFin
                            )
                    );
                    break;

                case "totalDepositado":
                    request.setAttribute("tituloReporte", "Total depositado");
                    request.setAttribute(
                            "totalReporte",
                            reportesServicio.obtenerTotalDepositado(
                                    fechaInicio, fechaFin
                            )
                    );
                    break;

                case "totalRetirado":
                    request.setAttribute("tituloReporte", "Total retirado");
                    request.setAttribute(
                            "totalReporte",
                            reportesServicio.obtenerTotalRetirado(
                                    fechaInicio, fechaFin
                            )
                    );
                    break;

                case "totalTransferido":
                    request.setAttribute("tituloReporte", "Total transferido");
                    request.setAttribute(
                            "totalReporte",
                            reportesServicio.obtenerTotalTransferido(
                                    fechaInicio, fechaFin
                            )
                    );
                    break;

                default:
                    throw new IllegalArgumentException(
                            "El tipo de reporte seleccionado no es válido."
                    );
            }

        } catch (DateTimeParseException e) {
            request.setAttribute(
                    "error",
                    "El formato de las fechas no es válido."
            );
        } catch (IllegalArgumentException e) {
            request.setAttribute("error", e.getMessage());
        } catch (Exception e) {
            throw new ServletException(
                    "Error al generar el reporte.", e
            );
        }

        request.getRequestDispatcher(
                "/admin/reportes.jsp"
        ).forward(request, response);
    }

    private LocalDateTime convertirFechaInicio(String fecha) {
        if (fecha == null || fecha.isBlank()) {
            return null;
        }

        return LocalDate.parse(fecha).atStartOfDay();
    }

    private LocalDateTime convertirFechaFin(String fecha) {
        if (fecha == null || fecha.isBlank()) {
            return null;
        }

        return LocalDate.parse(fecha).atTime(LocalTime.MAX);
    }
}
