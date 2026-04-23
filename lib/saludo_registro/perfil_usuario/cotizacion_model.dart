// INICIO ARCHIVO COTIZACION MODEL

/// Modelo pars un item individual dentro de la cotización de Rio
class ItemCotizacion {
  // INICIO: campo codigo (CI001, CI016, etc)
  // Codigo del catalogo Rio o del catalogo "mis productos" del distribuidor.
  // Vacio cuando el item se agrega manualmente desde el dialogo de la
  // pantalla de cotizacion (sin catalogo). Se muestra como primera columna
  // del PDF con formato SUNAT.
  final String codigo;
  // FIN: campo codigo
  final String descripcion;
  final String unidad;
  final double cantidad;
  // OJO: precioUnitario es el precio CON IGV (lo que paga el cliente).
  // Para mostrar V.UNIT sin IGV en el PDF se hace precioUnitario / 1.18.
  final double precioUnitario;

  const ItemCotizacion({
    this.codigo = '',
    required this.descripcion,
    required this.unidad,
    required this.cantidad,
    required this.precioUnitario,
  });

  /// Total por linea CON IGV (cant × precioUnitario)
  double get subtotal => cantidad * precioUnitario;

  Map<String, dynamic> toMap() => {
    'codigo': codigo,
    'descripcion': descripcion,
    'unidad': unidad,
    'cantidad': cantidad,
    'precioUnitario': precioUnitario,
  };

  factory ItemCotizacion.fromMap(Map<String, dynamic> map) => ItemCotizacion(
    codigo: map['codigo'] ?? '',
    descripcion: map['descripcion'] ?? '',
    unidad: map['unidad'] ?? 'und',
    cantidad: (map['cantidad'] ?? 0).toDouble(),
    precioUnitario: (map['precioUnitario'] ?? 0).toDouble(),
  );
}

/// Modelo principal para una cotización profesional (Formato Rio)
class Cotizacion {
  final String id;
  final String numeroCotizacion;
  final DateTime fecha;
  final DateTime? fechaVencimiento;

  // Datos de la empresa (Rio Decoration / Taller)
  final String rucEmisor;
  final String razonSocialEmisor;
  final String direccionEmisor;
  final String telefonoEmisor;
  final String emailEmisor;
  final String? logoEmisor;

  // Datos del Cliente
  final String nombreCliente;
  final String rucCliente;
  final String dniCliente;
  final String direccionCliente;
  final String telefonoCliente;
  final String emailCliente;

  // Listado de materiales/servicios
  final List<ItemCotizacion> items;

  // Términos comerciales
  final String formaPago;
  final String tiempoEntrega;
  final String validezOferta;
  final String garantia;
  final String observaciones;
  final String terminosCondiciones;

  // Firma del responsable (ruta local)
  final String? firmaElectronica;

  // Configuración de impuestos (IGV 18%)
  // Si true: precioUnitario CON IGV (lo que paga el cliente). El PDF
  // descompone en V.UNIT (sin IGV) + IGV.
  // Si false: precioUnitario es el valor neto, no se calcula IGV.
  final bool incluyeIgv;

  // Estado del flujo de venta (interno)
  final String estado; // borrador, enviada, aceptada, rechazada

  // INICIO: campos del nuevo formato SUNAT-like
  /// Nombre del vendedor que se muestra en el pie del PDF. Por defecto
  /// se llena con el primer nombre del usuario logueado al generar el PDF.
  final String vendedor;
  /// Condicion de pago para el pie del PDF: "Contado" / "Credito".
  final String condicionPago;
  /// Estado de pago que se muestra en el cuadro de datos del cliente.
  /// Por defecto "PENDIENTE DE PAGO".
  final String estadoPago;
  // FIN: campos del nuevo formato SUNAT-like

  const Cotizacion({
    required this.id,
    required this.numeroCotizacion,
    required this.fecha,
    this.fechaVencimiento,
    required this.rucEmisor,
    required this.razonSocialEmisor,
    required this.direccionEmisor,
    required this.telefonoEmisor,
    required this.emailEmisor,
    this.logoEmisor,
    required this.nombreCliente,
    this.rucCliente = '',
    this.dniCliente = '',
    this.direccionCliente = '',
    this.telefonoCliente = '',
    this.emailCliente = '',
    required this.items,
    this.formaPago = '50% adelanto, 50% contra entrega',
    this.tiempoEntrega = '15 días hábiles',
    this.validezOferta = '15 días',
    this.garantia = '1 año por defectos de fabricación',
    this.observaciones = '',
    this.terminosCondiciones = '',
    this.firmaElectronica,
    this.incluyeIgv = true,
    this.estado = 'borrador',
    this.vendedor = '',
    this.condicionPago = 'Contado',
    this.estadoPago = 'PENDIENTE DE PAGO',
  });

  // INICIO: getters de totales segun el formato SUNAT-like
  // precioUnitario en items esta CON IGV. Por eso:
  //   totalConIgv = sum(item.subtotal)           // 510.00
  //   opGravadas  = totalConIgv / 1.18            // 432.20
  //   igv         = totalConIgv - opGravadas      // 77.80
  //   total       = totalConIgv                   // 510.00
  // Si incluyeIgv=false (no contribuyente) el "total" es la suma directa.

  /// Total bruto sumando los precios CON IGV de cada item.
  double get totalConIgv => items.fold(0.0, (sum, item) => sum + item.subtotal);

  /// Operaciones gravadas (valor neto sin IGV).
  double get opGravadas => incluyeIgv ? totalConIgv / 1.18 : totalConIgv;

  /// Subtotal alias de opGravadas (compatibilidad con UI vieja).
  double get subtotalGeneral => opGravadas;

  /// IGV del 18% calculado a partir del precio CON IGV.
  double get igv => incluyeIgv ? totalConIgv - opGravadas : 0.0;

  /// Total a pagar = total con IGV.
  double get totalGeneral => totalConIgv;
  // FIN: getters de totales

  Map<String, dynamic> toMap() => {
    'id': id,
    'numeroCotizacion': numeroCotizacion,
    'fecha': fecha.toIso8601String(),
    'fechaVencimiento': fechaVencimiento?.toIso8601String(),
    'rucEmisor': rucEmisor,
    'razonSocialEmisor': razonSocialEmisor,
    'direccionEmisor': direccionEmisor,
    'telefonoEmisor': telefonoEmisor,
    'emailEmisor': emailEmisor,
    'logoEmisor': logoEmisor,
    'nombreCliente': nombreCliente,
    'rucCliente': rucCliente,
    'dniCliente': dniCliente,
    'direccionCliente': direccionCliente,
    'telefonoCliente': telefonoCliente,
    'emailCliente': emailCliente,
    'items': items.map((i) => i.toMap()).toList(),
    'formaPago': formaPago,
    'tiempoEntrega': tiempoEntrega,
    'validezOferta': validezOferta,
    'garantia': garantia,
    'observaciones': observaciones,
    'terminosCondiciones': terminosCondiciones,
    'firmaElectronica': firmaElectronica,
    'incluyeIgv': incluyeIgv,
    'estado': estado,
    'vendedor': vendedor,
    'condicionPago': condicionPago,
    'estadoPago': estadoPago,
  };

  factory Cotizacion.fromMap(Map<String, dynamic> map) => Cotizacion(
    id: map['id'] ?? '',
    numeroCotizacion: map['numeroCotizacion'] ?? '',
    fecha: DateTime.tryParse(map['fecha'] ?? '') ?? DateTime.now(),
    fechaVencimiento: map['fechaVencimiento'] != null
        ? DateTime.tryParse(map['fechaVencimiento'])
        : null,
    rucEmisor: map['rucEmisor'] ?? '',
    razonSocialEmisor: map['razonSocialEmisor'] ?? '',
    direccionEmisor: map['direccionEmisor'] ?? '',
    telefonoEmisor: map['telefonoEmisor'] ?? '',
    emailEmisor: map['emailEmisor'] ?? '',
    logoEmisor: map['logoEmisor'],
    nombreCliente: map['nombreCliente'] ?? '',
    rucCliente: map['rucCliente'] ?? '',
    dniCliente: map['dniCliente'] ?? '',
    direccionCliente: map['direccionCliente'] ?? '',
    telefonoCliente: map['telefonoCliente'] ?? '',
    emailCliente: map['emailCliente'] ?? '',
    items: (map['items'] as List<dynamic>?)
        ?.map((i) => ItemCotizacion.fromMap(Map<String, dynamic>.from(i)))
        .toList() ?? [],
    formaPago: map['formaPago'] ?? '50% adelanto, 50% contra entrega',
    tiempoEntrega: map['tiempoEntrega'] ?? '15 días hábiles',
    validezOferta: map['validezOferta'] ?? '15 días',
    garantia: map['garantia'] ?? '1 año por defectos de fabricación',
    observaciones: map['observaciones'] ?? '',
    terminosCondiciones: map['terminosCondiciones'] ?? '',
    firmaElectronica: map['firmaElectronica'],
    incluyeIgv: map['incluyeIgv'] ?? true,
    estado: map['estado'] ?? 'borrador',
    vendedor: map['vendedor'] ?? '',
    condicionPago: map['condicionPago'] ?? 'Contado',
    estadoPago: map['estadoPago'] ?? 'PENDIENTE DE PAGO',
  );

  Cotizacion copyWith({
    String? id,
    String? numeroCotizacion,
    DateTime? fecha,
    DateTime? fechaVencimiento,
    String? rucEmisor,
    String? razonSocialEmisor,
    String? direccionEmisor,
    String? telefonoEmisor,
    String? emailEmisor,
    String? logoEmisor,
    String? nombreCliente,
    String? rucCliente,
    String? dniCliente,
    String? direccionCliente,
    String? telefonoCliente,
    String? emailCliente,
    List<ItemCotizacion>? items,
    String? formaPago,
    String? tiempoEntrega,
    String? validezOferta,
    String? garantia,
    String? observaciones,
    String? terminosCondiciones,
    String? firmaElectronica,
    bool? incluyeIgv,
    String? estado,
    String? vendedor,
    String? condicionPago,
    String? estadoPago,
  }) {
    return Cotizacion(
      id: id ?? this.id,
      numeroCotizacion: numeroCotizacion ?? this.numeroCotizacion,
      fecha: fecha ?? this.fecha,
      fechaVencimiento: fechaVencimiento ?? this.fechaVencimiento,
      rucEmisor: rucEmisor ?? this.rucEmisor,
      razonSocialEmisor: razonSocialEmisor ?? this.razonSocialEmisor,
      direccionEmisor: direccionEmisor ?? this.direccionEmisor,
      telefonoEmisor: telefonoEmisor ?? this.telefonoEmisor,
      emailEmisor: emailEmisor ?? this.emailEmisor,
      logoEmisor: logoEmisor ?? this.logoEmisor,
      nombreCliente: nombreCliente ?? this.nombreCliente,
      rucCliente: rucCliente ?? this.rucCliente,
      dniCliente: dniCliente ?? this.dniCliente,
      direccionCliente: direccionCliente ?? this.direccionCliente,
      telefonoCliente: telefonoCliente ?? this.telefonoCliente,
      emailCliente: emailCliente ?? this.emailCliente,
      items: items ?? this.items,
      formaPago: formaPago ?? this.formaPago,
      tiempoEntrega: tiempoEntrega ?? this.tiempoEntrega,
      validezOferta: validezOferta ?? this.validezOferta,
      garantia: garantia ?? this.garantia,
      observaciones: observaciones ?? this.observaciones,
      terminosCondiciones: terminosCondiciones ?? this.terminosCondiciones,
      firmaElectronica: firmaElectronica ?? this.firmaElectronica,
      incluyeIgv: incluyeIgv ?? this.incluyeIgv,
      estado: estado ?? this.estado,
      vendedor: vendedor ?? this.vendedor,
      condicionPago: condicionPago ?? this.condicionPago,
      estadoPago: estadoPago ?? this.estadoPago,
    );
  }
}
// FIN ARCHIVO COTIZACION MODEL
