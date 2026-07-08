package com.almacen.movimientos;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

public class MovimientoService {
    private static final Logger logger = LoggerFactory.getLogger(MovimientoService.class);

    public void registrarMovimiento(Movimiento mov) throws StockInsuficienteException {
        logger.info("Iniciando registro de {} para el producto ID: {}, Cantidad: {}", 
                    mov.getTipoMovimiento(), mov.getProducto().getId(), mov.getCantidad());
        
        if ("SALIDA".equals(mov.getTipoMovimiento()) && mov.getProducto().getCantidad() < mov.getCantidad()) {
            logger.error("Error transaccional: Stock insuficiente para el producto {}. Stock actual: {}, Solicitado: {}", 
                         mov.getProducto().getNombre(), mov.getProducto().getCantidad(), mov.getCantidad());
            throw new StockInsuficienteException("No se permiten salidas con stock insuficiente."); // Req 3.3
        }
        
        // Proceder con la lógica persistente...
        logger.debug("Persistiendo movimiento en base de datos de manera exitosa.");
    }
}