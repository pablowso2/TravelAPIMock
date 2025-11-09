// Schedule related types
public type Horario record {
    string salida;
    string llegada;
};

public type HorariosResponse record {
    string origen;
    string destino;
    string fecha;
    Horario[] horarios;
};

// Price related types
public type Precio record {
    string hora;
    string clase;
    decimal precio;
};

public type PreciosResponse record {
    string origen;
    string destino;
    string fecha;
    Precio[] precios;
};

// Ticket purchase types
public type TicketCompraRequest record {
    string origen;
    string destino;
    string fecha;
    string hora;
    string nombre;
    string apellido;
    string dni;
};

public type TicketDetalle record {
    string origen;
    string destino;
    string fecha;
    string hora;
    string pasajero;
    string dni;
    decimal precio;
};

public type TicketCompraResponse record {
    string ticket_id;
    string estado;
    TicketDetalle detalle;
};

// Error response type
public type ErrorResponse record {
    string message;
    string code?;
};