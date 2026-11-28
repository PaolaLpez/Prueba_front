import '../../core/utils/provider_logos.dart';

/// Modelo de producto / servicio de GestoPago
class ProductModel {
  final String id;
  final String nombre;
  final String? descripcion;
  final double precio;
  final String categoria;
  final bool disponible;
  final int? idServicio;
  final int? idProducto;
  final int? idCatTipoServicio;
  final int? tipoFront;
  final bool hasDigitoVerificador;
  final bool showAyuda;
  final String? tipoReferencia;
  final String logoUrl;
  final String? compania;
  final String? leyenda;

  ProductModel({
    required this.id,
    required this.nombre,
    this.descripcion,
    required this.precio,
    required this.categoria,
    required this.disponible,
    this.idServicio,
    this.idProducto,
    this.idCatTipoServicio,
    this.tipoFront,
    this.hasDigitoVerificador = false,
    this.showAyuda = false,
    this.tipoReferencia,
    required this.logoUrl,
    this.compania,
    this.leyenda,
  });

  /// Leyenda oficial de reclamaciones y aclaraciones de GestoPago
  String get leyendaReclamaciones {
    if (leyenda != null && leyenda!.trim().isNotEmpty) {
      return leyenda!.trim();
    }
    final serv = (categoria.isNotEmpty && categoria != '0' && categoria != 'General') ? categoria.trim() : null;
    final prod = nombre.trim().isNotEmpty ? nombre.trim() : null;
    if (serv != null && prod != null) {
      if (serv.toLowerCase() == prod.toLowerCase()) {
        return 'Para cualquier duda, aclaración o reclamo sobre su servicio $serv, comuníquese directamente al centro de atención a clientes del proveedor o al soporte oficial de GestoPago al 800-GESTOPAGO.';
      } else {
        return 'Para cualquier duda, aclaración o reclamo sobre su servicio $serv ($prod), comuníquese directamente al centro de atención a clientes del proveedor o al soporte oficial de GestoPago al 800-GESTOPAGO.';
      }
    } else if (prod != null) {
      return 'Para cualquier duda, aclaración o reclamo sobre su servicio $prod, comuníquese directamente al centro de atención a clientes del proveedor o al soporte oficial de GestoPago al 800-GESTOPAGO.';
    } else {
      return 'Para cualquier duda, aclaración o reclamo sobre su servicio contratado, comuníquese directamente al centro de atención a clientes del proveedor o al soporte oficial de GestoPago al 800-GESTOPAGO.';
    }
  }

  /// Identifica la compañía o empresa proveedora de manera inteligente
  String get companiaDetectada {
    if (compania != null && compania!.isNotEmpty) return compania!;
    final lower = '$nombre $categoria'.toLowerCase();
    if (lower.contains('cfe') || lower.contains('luz') || lower.contains('electricidad')) return 'CFE';
    if (lower.contains('telcel')) return 'Telcel';
    if (lower.contains('movistar')) return 'Movistar';
    if (lower.contains('at&t') || lower.contains('att') || lower.contains('at-t')) return 'AT&T';
    if (lower.contains('unefon') || lower.contains('unefón')) return 'Unefón';
    if (lower.contains('bait')) return 'BAIT';
    if (lower.contains('virgin')) return 'Virgin Mobile';
    if (lower.contains('airalo')) return 'Airalo';
    if (lower.contains('pase')) return 'PASE';
    if (lower.contains('televia') || lower.contains('televía')) return 'TeleVía';
    if (lower.contains('easytrip')) return 'EasyTrip';
    if (lower.contains('tag') || lower.contains('iave')) return 'TAG Peajes';
    if (lower.contains('cinepolis') || lower.contains('cinépolis')) return 'Cinépolis';
    if (lower.contains('oui')) return 'Oui Móvil';
    if (lower.contains('flash')) return 'Flash Mobile';
    if (lower.contains('bigcel')) return 'BigCel';
    if (lower.contains('ultracel')) return 'Ultracel';
    if (lower.contains('telmovil') || lower.contains('telmóvil')) return 'Telmovil';
    if (lower.contains('diri')) return 'Diri';
    if (lower.contains('pillofon') || lower.contains('pillofón')) return 'Pillofon';
    if (lower.contains('bienestar')) return 'Internet Bienestar';
    if (lower.contains('beneleit')) return 'Beneleit Móvil';
    if (lower.contains('netwey')) return 'Netwey';
    if (lower.contains('mimovil') || lower.contains('mimóvil')) return 'MiMóvil';
    if (lower.contains('wimo')) return 'WiMo Móvil';
    if (lower.contains('newww')) return 'Newww';
    if (lower.contains('abib')) return 'ABIB';
    if (lower.contains('macropay')) return 'Macropay';
    if (lower.contains('norton')) return 'Norton';
    if (lower.contains('kaspersky')) return 'Kaspersky';
    if (lower.contains('bitdefender')) return 'Bitdefender';
    if (lower.contains('prime') || lower.contains('amazon')) return 'Amazon Prime';
    if (lower.contains('netflix')) return 'Netflix';
    if (lower.contains('spotify')) return 'Spotify';
    if (lower.contains('youtube')) return 'YouTube';
    if (lower.contains('vix')) return 'ViX';
    if (lower.contains('telmex')) return 'Telmex';
    if (lower.contains('izzi')) return 'Izzi';
    if (lower.contains('totalplay')) return 'Totalplay';
    if (lower.contains('megacable')) return 'Megacable';
    if (lower.contains('sky') || lower.contains('vetv')) return 'Sky / VeTV';
    if (lower.contains('dish')) return 'Dish';
    if (lower.contains('sacmex') || lower.contains('agua') || lower.contains('siapa') || lower.contains('cea') || lower.contains('cespt') || lower.contains('drenaje') || lower.contains('comapa')) return 'Agua Potable';
    if (lower.contains('naturgy') || lower.contains('gas') || lower.contains('engie') || lower.contains('ecogas')) return 'Gas Natural';
    if (lower.contains('coppel')) return 'Coppel';
    if (lower.contains('liverpool') || lower.contains('suburbia')) return 'Liverpool';
    if (lower.contains('playstation') || lower.contains('xbox') || lower.contains('nintendo') || lower.contains('gaming')) return 'Gaming';
    if (lower.contains('afore') || lower.contains('sar')) return 'AFORE';
    if (lower.contains('pronostico') || lower.contains('tris') || lower.contains('chispazo') || lower.contains('melate') || lower.contains('loteria') || lower.contains('lotería') || lower.contains('gana gato')) return 'Pronósticos';
    if (lower.contains('fuller')) return 'Fuller';
    if (lower.contains('avon') || lower.contains('betterware') || lower.contains('jafra') || lower.contains('mary kay') || lower.contains('tupperware') || lower.contains('natura') || lower.contains('stanhome') || lower.contains('arabela')) return 'Catálogo y Belleza';
    if (lower.contains('recorcholis') || lower.contains('recórcholis')) return '¡Recórcholis!';
    if (lower.contains('caliente')) return 'Caliente';
    if (categoria.isNotEmpty && categoria != '0' && categoria != 'General') return categoria;
    return 'Otros Servicios';
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final nombre = (json['producto'] != null && json['producto'].toString().trim().isNotEmpty)
        ? json['producto'].toString().trim()
        : (json['nombre']?.toString().trim() ?? 'Servicio');

    final cat = (json['servicio'] != null && json['servicio'].toString().trim().isNotEmpty)
        ? json['servicio'].toString().trim()
        : (json['categoria']?.toString().trim() ?? 'General');

    final rawPrecio = json['precio'];
    double precioParsed = 0.0;
    if (rawPrecio is num) {
      precioParsed = rawPrecio.toDouble();
    } else if (rawPrecio != null) {
      precioParsed = double.tryParse(rawPrecio.toString()) ?? 0.0;
    }

    final logo = ProviderLogos.getLogoUrl(nombre, category: cat);

    return ProductModel(
      id: json['id']?.toString() ?? json['idProducto']?.toString() ?? '1',
      nombre: nombre,
      descripcion: json['descripcion']?.toString(),
      precio: precioParsed,
      categoria: cat.isEmpty ? 'General' : cat,
      disponible: json['disponible'] is bool ? json['disponible'] : true,
      idServicio: json['idServicio'] is int ? json['idServicio'] : int.tryParse(json['idServicio']?.toString() ?? '1'),
      idProducto: json['idProducto'] is int ? json['idProducto'] : int.tryParse(json['idProducto']?.toString() ?? '1'),
      idCatTipoServicio: json['idCatTipoServicio'] is int ? json['idCatTipoServicio'] : int.tryParse(json['idCatTipoServicio']?.toString() ?? ''),
      tipoFront: json['tipoFront'] is int ? json['tipoFront'] : int.tryParse(json['tipoFront']?.toString() ?? ''),
      hasDigitoVerificador: json['hasDigitoVerificador'] == true,
      showAyuda: json['showAyuda'] == true,
      tipoReferencia: json['tipoReferencia']?.toString(),
      logoUrl: logo,
      leyenda: json['leyenda']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'categoria': categoria,
      'disponible': disponible,
      'idServicio': idServicio,
      'idProducto': idProducto,
      'idCatTipoServicio': idCatTipoServicio,
      'tipoFront': tipoFront,
      'hasDigitoVerificador': hasDigitoVerificador,
      'showAyuda': showAyuda,
      'tipoReferencia': tipoReferencia,
      'logoUrl': logoUrl,
      'leyenda': leyenda,
    };
  }
}
