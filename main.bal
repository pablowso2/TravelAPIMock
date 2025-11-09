import ballerina/http;
import ballerina/uuid;

// In-memory data stores
map<Horario[]> horariosStore = {};
map<Precio[]> preciosStore = {};
map<TicketCompraResponse> ticketsStore = {};

// Valid API keys for authentication
string[] validApiKeys = ["api-key-123", "test-key-456", "demo-key-789"];

// Initialize sample data
function initSampleData() {
    // Sample schedules for Retiro-Tigre route
    Horario[] retiroTigreHorarios = [
        {salida: "06:00", llegada: "06:45"},
        {salida: "08:00", llegada: "08:45"},
        {salida: "10:00", llegada: "10:45"},
        {salida: "12:00", llegada: "12:45"},
        {salida: "14:00", llegada: "14:45"},
        {salida: "16:00", llegada: "16:45"},
        {salida: "18:00", llegada: "18:45"}
    ];
    
    // Sample schedules for Tigre-Retiro route
    Horario[] tigreRetiroHorarios = [
        {salida: "07:00", llegada: "07:45"},
        {salida: "09:00", llegada: "09:45"},
        {salida: "11:00", llegada: "11:45"},
        {salida: "13:00", llegada: "13:45"},
        {salida: "15:00", llegada: "15:45"},
        {salida: "17:00", llegada: "17:45"},
        {salida: "19:00", llegada: "19:45"}
    ];
    
    horariosStore["Retiro-Tigre-2025-11-08"] = retiroTigreHorarios;
    horariosStore["Tigre-Retiro-2025-11-08"] = tigreRetiroHorarios;
    
    // Sample prices for Retiro-Tigre route
    Precio[] retiroTigrePrecios = [
        {hora: "06:00", clase: "Economy", precio: 1200.0},
        {hora: "08:00", clase: "Economy", precio: 1500.0},
        {hora: "08:00", clase: "Premium", precio: 2200.0},
        {hora: "10:00", clase: "Economy", precio: 1200.0},
        {hora: "12:00", clase: "Economy", precio: 1800.0},
        {hora: "12:00", clase: "Premium", precio: 2500.0},
        {hora: "14:00", clase: "Economy", precio: 1500.0},
        {hora: "16:00", clase: "Economy", precio: 1800.0},
        {hora: "18:00", clase: "Economy", precio: 1200.0}
    ];
    
    // Sample prices for Tigre-Retiro route
    Precio[] tigreRetiroPrecios = [
        {hora: "07:00", clase: "Economy", precio: 1200.0},
        {hora: "09:00", clase: "Economy", precio: 1500.0},
        {hora: "09:00", clase: "Premium", precio: 2200.0},
        {hora: "11:00", clase: "Economy", precio: 1200.0},
        {hora: "13:00", clase: "Economy", precio: 1800.0},
        {hora: "15:00", clase: "Economy", precio: 1500.0},
        {hora: "17:00", clase: "Economy", precio: 1800.0},
        {hora: "19:00", clase: "Economy", precio: 1200.0}
    ];
    
    preciosStore["Retiro-Tigre-2025-11-08"] = retiroTigrePrecios;
    preciosStore["Tigre-Retiro-2025-11-08"] = tigreRetiroPrecios;
}

// Authentication interceptor
public service class AuthInterceptor {
    *http:RequestInterceptor;

    resource function 'default [string... path](http:RequestContext ctx, http:Request req) returns http:NextService|http:Unauthorized|error? {
        string|http:HeaderNotFoundError apiKey = req.getHeader("X-API-Key");
        
        if apiKey is http:HeaderNotFoundError {
            http:Unauthorized unauthorized = {
                body: {message: "API Key required in X-API-Key header"}
            };
            return unauthorized;
        }
        
        boolean isValidKey = false;
        foreach string validKey in validApiKeys {
            if apiKey == validKey {
                isValidKey = true;
                break;
            }
        }
        
        if !isValidKey {
            http:Unauthorized unauthorized = {
                body: {message: "Invalid API Key"}
            };
            return unauthorized;
        }
        
        return ctx.next();
    }
}

service http:InterceptableService /v1 on new http:Listener(8080) {
    
    public function createInterceptors() returns AuthInterceptor {
        return new AuthInterceptor();
    }
    
    function init() {
        initSampleData();
    }
    
    // GET /horarios - Query train schedules
    resource function get horarios(string origen, string destino, string fecha) returns HorariosResponse|http:BadRequest|http:InternalServerError {
        // Validate required parameters
        if origen.trim() == "" || destino.trim() == "" || fecha.trim() == "" {
            http:BadRequest badRequest = {
                body: {message: "Missing required parameters: origen, destino, fecha"}
            };
            return badRequest;
        }
        
        string routeKey = origen + "-" + destino + "-" + fecha;
        Horario[]? horarios = horariosStore[routeKey];
        
        if horarios is Horario[] {
            HorariosResponse response = {
                origen: origen,
                destino: destino,
                fecha: fecha,
                horarios: horarios
            };
            return response;
        } else {
            // Return empty horarios if route not found
            HorariosResponse response = {
                origen: origen,
                destino: destino,
                fecha: fecha,
                horarios: []
            };
            return response;
        }
    }
    
    // GET /tickets/precios - Query ticket prices
    resource function get tickets/precios(string origen, string destino, string fecha) returns PreciosResponse|http:BadRequest|http:InternalServerError {
        // Validate required parameters
        if origen.trim() == "" || destino.trim() == "" || fecha.trim() == "" {
            http:BadRequest badRequest = {
                body: {message: "Missing required parameters: origen, destino, fecha"}
            };
            return badRequest;
        }
        
        string routeKey = origen + "-" + destino + "-" + fecha;
        Precio[]? precios = preciosStore[routeKey];
        
        if precios is Precio[] {
            PreciosResponse response = {
                origen: origen,
                destino: destino,
                fecha: fecha,
                precios: precios
            };
            return response;
        } else {
            // Return empty precios if route not found
            PreciosResponse response = {
                origen: origen,
                destino: destino,
                fecha: fecha,
                precios: []
            };
            return response;
        }
    }
    
    // POST /tickets/comprar - Purchase train ticket
    resource function post tickets/comprar(@http:Payload TicketCompraRequest compraRequest) returns TicketCompraResponse|http:BadRequest|http:InternalServerError {
        // Validate required fields
        if compraRequest.origen.trim() == "" || compraRequest.destino.trim() == "" || 
           compraRequest.fecha.trim() == "" || compraRequest.hora.trim() == "" ||
           compraRequest.nombre.trim() == "" || compraRequest.apellido.trim() == "" ||
           compraRequest.dni.trim() == "" {
            http:BadRequest badRequest = {
                body: {message: "All fields are required: origen, destino, fecha, hora, nombre, apellido, dni"}
            };
            return badRequest;
        }
        
        // Check if the route and time exist in our pricing data
        string routeKey = compraRequest.origen + "-" + compraRequest.destino + "-" + compraRequest.fecha;
        Precio[]? precios = preciosStore[routeKey];
        
        decimal ticketPrice = 1500.0; // Default price
        
        if precios is Precio[] {
            // Find price for the specific time
            foreach Precio precio in precios {
                if precio.hora == compraRequest.hora {
                    ticketPrice = precio.precio;
                    break;
                }
            }
        }
        
        // Generate ticket ID
        string ticketId = "TCK" + uuid:createType1AsString().substring(0, 8).toUpperAscii();
        
        // Create ticket response
        TicketDetalle detalle = {
            origen: compraRequest.origen,
            destino: compraRequest.destino,
            fecha: compraRequest.fecha,
            hora: compraRequest.hora,
            pasajero: compraRequest.nombre + " " + compraRequest.apellido,
            dni: compraRequest.dni,
            precio: ticketPrice
        };
        
        TicketCompraResponse ticketResponse = {
            ticket_id: ticketId,
            estado: "confirmado",
            detalle: detalle
        };
        
        // Store the ticket
        ticketsStore[ticketId] = ticketResponse;
        
        return ticketResponse;
    }
}