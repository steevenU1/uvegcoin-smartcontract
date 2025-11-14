// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

// Contrato que representa una moneda sencilla llamada UVEG Coin
contract UVEGCoin {

    // Dirección del creador del contrato
    address public creador;

    // Mapeo de direcciones a saldos (cuántas monedas tiene cada cuenta)
    mapping (address => uint256) public saldos;

    // Nombre y símbolo de la moneda
    string public nombre = "UVEG Coin";
    string public simbolo = "UC";

    /*
        Nueva funcionalidad: comisión por transferencia
        ------------------------------------------------
        Cada vez que se llama a la función enviar(...),
        se cobra un porcentaje de comisión que se envía
        a una cuenta especial llamada cuentaComision.
    */

    // Dirección que recibe las comisiones
    address public cuentaComision;

    // Porcentaje de comisión (por ejemplo 1 = 1%)
    uint256 public porcentajeComision = 1;

    // Evento que se emite cuando se realiza un envío de monedas
    event Enviar(address cuentaOrigen, address cuentaDestino, uint256 cantidadNeta, uint256 comision);

    // Evento que se emite cuando se generan nuevas monedas
    event Generar(address cuentaDestino, uint256 cantidad);

    // El constructor se ejecuta una sola vez, cuando el contrato es desplegado
    constructor() {
        creador = msg.sender;          // La cuenta que despliega el contrato es el creador
        cuentaComision = msg.sender;   // Por defecto, el creador recibe las comisiones

        // Toda cuenta creadora inicia con 1000 monedas
        saldos[msg.sender] = 1000;
    }

    /*
        Función para cambiar la cuenta que recibirá las comisiones.
        Solo el creador del contrato puede modificarla.
    */
    function cambiarCuentaComision(address nuevaCuenta) public {
        require(msg.sender == creador, "Solo el creador puede cambiar la cuenta de comision");
        require(nuevaCuenta != address(0), "La cuenta de comision no puede ser cero");
        cuentaComision = nuevaCuenta;
    }

    /*
        Función para actualizar el porcentaje de comisión.
        Solo el creador puede cambiarlo y se limita a máximo 10% para evitar abusos.
    */
    function actualizarPorcentajeComision(uint256 nuevoPorcentaje) public {
        require(msg.sender == creador, "Solo el creador puede cambiar el porcentaje");
        require(nuevoPorcentaje <= 10, "La comision no puede ser mayor a 10%");
        porcentajeComision = nuevoPorcentaje;
    }

    /*
        Genera y envía monedas a una cuenta.
        Solo puede ser invocada por el creador del contrato.
    */
    function generar(address receptor, uint256 cantidad) public {
        require(msg.sender == creador, "Solo el creador puede generar monedas");
        require(cantidad < 1e60, "Cantidad demasiado grande");

        saldos[receptor] += cantidad;

        emit Generar(receptor, cantidad);
    }

    /*
        Realiza un traspaso de monedas de una cuenta a otra,
        aplicando una comisión sobre la cantidad enviada.
    */
    function enviar(address receptor, uint256 cantidad) public {
        require(cantidad <= saldos[msg.sender], "Saldo insuficiente");

        // Calculamos la comisión sobre la cantidad enviada
        uint256 comision = (cantidad * porcentajeComision) / 100;

        // Cantidad neta que realmente recibira el destinatario
        uint256 cantidadNeta = cantidad - comision;

        // Validamos que la cantidad neta no sea cero (por ejemplo, si la cantidad es muy pequeña)
        require(cantidadNeta > 0, "La cantidad es muy pequena para aplicar la comision");

        // Se descuenta la cantidad total (cantidad + comision) del remitente
        saldos[msg.sender] -= cantidad;

        // Se abona la cantidad neta al receptor
        saldos[receptor] += cantidadNeta;

        // Se abona la comision a la cuentaComision
        saldos[cuentaComision] += comision;

        // Emitimos el evento con la informacion de la transferencia
        emit Enviar(msg.sender, receptor, cantidadNeta, comision);
    }

    /*
        Devuelve el saldo de una cuenta
    */
    function obtenerSaldo(address cuenta) public view returns (uint256) {
        return saldos[cuenta];
    }
}
