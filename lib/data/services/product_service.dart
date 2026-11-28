import '../../core/constants/api_constants.dart';
import '../../core/utils/provider_logos.dart';
import '../models/product_model.dart';
import 'api_client.dart';

/// Servicio para consultar el catálogo oficial de productos de GestoPago
class ProductService {
  final ApiClient _apiClient;

  ProductService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  /// Obtiene el catálogo completo de productos oficiales de GestoPago desde la API
  Future<List<ProductModel>> getProducts({String? token}) async {
    try {
      final response = await _apiClient.get(
        ApiConstants.productosEndpoint,
        token: token,
      );

      List<dynamic> items = [];
      if (response is Map<String, dynamic>) {
        final datos = response['datos'];
        if (datos is List) {
          items = datos;
        } else if (response['data'] is List) {
          items = response['data'];
        }
      } else if (response is List) {
        items = response;
      }

      if (items.isNotEmpty) {
        final List<ProductModel> products = [];
        for (final item in items) {
          if (item is Map<String, dynamic>) {
            final p = ProductModel.fromJson(item);
            // Si viniera el placeholder genérico '1' con nombre genérico, se descarta
            if (p.id == '1' && p.nombre.toLowerCase().contains('recarga telefónica y pagos de servicios')) {
              continue;
            }
            products.add(p);
          }
        }
        if (products.isNotEmpty) {
          return products;
        }
      }
    } catch (_) {}

    // Catálogo oficial de respaldo únicamente en caso de falla de conexión o modo offline
    return _getCatalogoOficialCompleto();
  }

  /// Catálogo maestro de todos los servicios oficiales de GestoPago México
  List<ProductModel> _getCatalogoOficialCompleto() {
    return [
      // ==========================================
      // 1. LUZ (CFE)
      // ==========================================
      ProductModel(
        id: '1',
        nombre: 'CFE Suministrador de Servicios Básicos',
        descripcion: 'Pago de recibo de luz con acreditación inmediata 24/7.',
        precio: 450.00,
        categoria: 'Luz (CFE)',
        disponible: true,
        idServicio: 1,
        idProducto: 1,
        compania: 'CFE',
        logoUrl: ProviderLogos.getLogoUrl('CFE'),
      ),
      ProductModel(
        id: '39',
        nombre: 'CFE Aviso Vencido / Reconexión',
        descripcion: 'Pago extemporáneo con reconexión prioritaria en línea.',
        precio: 580.00,
        categoria: 'Luz (CFE)',
        disponible: true,
        idServicio: 1,
        idProducto: 39,
        compania: 'CFE',
        logoUrl: ProviderLogos.getLogoUrl('CFE'),
      ),

      // ==========================================
      // 2. TELCEL
      // ==========================================
      ProductModel(
        id: '2020',
        nombre: 'Telcel Amigo Sin Límite 20',
        descripcion: '100 MB + WhatsApp y minutos por 1 día.',
        precio: 20.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 2,
        idProducto: 2020,
        compania: 'Telcel',
        logoUrl: ProviderLogos.getLogoUrl('Telcel'),
      ),
      ProductModel(
        id: '2030',
        nombre: 'Telcel Tiempo Aire \$30',
        descripcion: 'Recarga de saldo \$30 tiempo aire Telcel.',
        precio: 30.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 2,
        idProducto: 2030,
        compania: 'Telcel',
        logoUrl: ProviderLogos.getLogoUrl('Telcel'),
      ),
      ProductModel(
        id: '2050',
        nombre: 'Telcel Amigo Sin Límite 50',
        descripcion: '500 MB + Redes sociales y minutos ilimitados por 7 días.',
        precio: 50.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 2,
        idProducto: 2050,
        compania: 'Telcel',
        logoUrl: ProviderLogos.getLogoUrl('Telcel'),
      ),
      ProductModel(
        id: '2100',
        nombre: 'Telcel Amigo Sin Límite 100',
        descripcion: '1.5 GB + Redes sociales ilimitadas por 15 días.',
        precio: 100.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 2,
        idProducto: 2100,
        compania: 'Telcel',
        logoUrl: ProviderLogos.getLogoUrl('Telcel'),
      ),
      ProductModel(
        id: '2150',
        nombre: 'Telcel Amigo Sin Límite 150',
        descripcion: '2.5 GB + Redes sociales ilimitadas por 26 días.',
        precio: 150.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 2,
        idProducto: 2150,
        compania: 'Telcel',
        logoUrl: ProviderLogos.getLogoUrl('Telcel'),
      ),
      ProductModel(
        id: '2',
        nombre: 'Telcel Paquete Amigo Sin Límite 200',
        descripcion: '3.5 GB + Redes sociales ilimitadas por 30 días.',
        precio: 200.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 2,
        idProducto: 2,
        compania: 'Telcel',
        logoUrl: ProviderLogos.getLogoUrl('Telcel'),
      ),
      ProductModel(
        id: '2300',
        nombre: 'Telcel Amigo Sin Límite 300',
        descripcion: '5 GB + Redes sociales ilimitadas por 30 días.',
        precio: 300.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 2,
        idProducto: 2300,
        compania: 'Telcel',
        logoUrl: ProviderLogos.getLogoUrl('Telcel'),
      ),
      ProductModel(
        id: '2500',
        nombre: 'Telcel Amigo Sin Límite 500',
        descripcion: '8 GB + Redes sociales ilimitadas por 30 días.',
        precio: 500.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 2,
        idProducto: 2500,
        compania: 'Telcel',
        logoUrl: ProviderLogos.getLogoUrl('Telcel'),
      ),

      // ==========================================
      // 3. MOVISTAR
      // ==========================================
      ProductModel(
        id: '3020',
        nombre: 'Movistar Recarga \$20',
        descripcion: 'Recarga electrónica saldo \$20 Movistar.',
        precio: 20.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 3,
        idProducto: 3020,
        compania: 'Movistar',
        logoUrl: ProviderLogos.getLogoUrl('Movistar'),
      ),
      ProductModel(
        id: '3050',
        nombre: 'Movistar Prepago Ilimitado 50',
        descripcion: '1 GB + Redes y llamadas por 7 días.',
        precio: 50.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 3,
        idProducto: 3050,
        compania: 'Movistar',
        logoUrl: ProviderLogos.getLogoUrl('Movistar'),
      ),
      ProductModel(
        id: '3100',
        nombre: 'Movistar Prepago Ilimitado 100',
        descripcion: '4 GB + Redes y llamadas por 15 días.',
        precio: 100.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 3,
        idProducto: 3100,
        compania: 'Movistar',
        logoUrl: ProviderLogos.getLogoUrl('Movistar'),
      ),
      ProductModel(
        id: '3',
        nombre: 'Movistar Prepago y Facturación 150',
        descripcion: 'Recargas electrónicas y abono a factura mensual.',
        precio: 150.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 3,
        idProducto: 3,
        compania: 'Movistar',
        logoUrl: ProviderLogos.getLogoUrl('Movistar'),
      ),

      // ==========================================
      // 4. AT&T
      // ==========================================
      ProductModel(
        id: '4020',
        nombre: 'AT&T Más \$20',
        descripcion: 'Recarga de tiempo aire \$20 prepago AT&T.',
        precio: 20.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 4,
        idProducto: 4020,
        compania: 'AT&T',
        logoUrl: ProviderLogos.getLogoUrl('AT&T'),
      ),
      ProductModel(
        id: '4050',
        nombre: 'AT&T Más 50',
        descripcion: 'Redes sociales y minutos ilimitados por 5 días.',
        precio: 50.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 4,
        idProducto: 4050,
        compania: 'AT&T',
        logoUrl: ProviderLogos.getLogoUrl('AT&T'),
      ),
      ProductModel(
        id: '4100',
        nombre: 'AT&T Más 100',
        descripcion: '1.5 GB + Redes sociales por 14 días.',
        precio: 100.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 4,
        idProducto: 4100,
        compania: 'AT&T',
        logoUrl: ProviderLogos.getLogoUrl('AT&T'),
      ),
      ProductModel(
        id: '4',
        nombre: 'AT&T México 200',
        descripcion: '3 GB + Redes sociales ilimitadas por 30 días.',
        precio: 200.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 4,
        idProducto: 4,
        compania: 'AT&T',
        logoUrl: ProviderLogos.getLogoUrl('AT&T'),
      ),

      // ==========================================
      // 5. UNEFÓN
      // ==========================================
      ProductModel(
        id: '3620',
        nombre: 'Unefón Recarga \$20',
        descripcion: 'Recarga electrónica \$20 tiempo aire Unefón.',
        precio: 20.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 14,
        idProducto: 3620,
        compania: 'Unefón',
        logoUrl: ProviderLogos.getLogoUrl('Unefon'),
      ),
      ProductModel(
        id: '3650',
        nombre: 'Unefón Ilimitado 50',
        descripcion: 'Datos y llamadas ilimitadas por 5 días.',
        precio: 50.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 14,
        idProducto: 3650,
        compania: 'Unefón',
        logoUrl: ProviderLogos.getLogoUrl('Unefon'),
      ),
      ProductModel(
        id: '14',
        nombre: 'Unefón México Recarga 100',
        descripcion: 'Recarga de saldo y datos ilimitados por 10 días.',
        precio: 100.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 14,
        idProducto: 14,
        compania: 'Unefón',
        logoUrl: ProviderLogos.getLogoUrl('Unefon'),
      ),

      // ==========================================
      // 6. BAIT
      // ==========================================
      ProductModel(
        id: '3720',
        nombre: 'BAIT Recarga \$20',
        descripcion: '500 MB + llamadas y redes por 3 días.',
        precio: 20.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 15,
        idProducto: 3720,
        compania: 'BAIT',
        logoUrl: ProviderLogos.getLogoUrl('Bait'),
      ),
      ProductModel(
        id: '3750',
        nombre: 'BAIT Ilimitado 50',
        descripcion: '10 GB + Redes sociales por 7 días.',
        precio: 50.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 15,
        idProducto: 3750,
        compania: 'BAIT',
        logoUrl: ProviderLogos.getLogoUrl('Bait'),
      ),
      ProductModel(
        id: '15',
        nombre: 'BAIT Ilimitado 100',
        descripcion: '20 GB + Redes sociales por 15 días.',
        precio: 100.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 15,
        idProducto: 15,
        compania: 'BAIT',
        logoUrl: ProviderLogos.getLogoUrl('Bait'),
      ),
      ProductModel(
        id: '37200',
        nombre: 'BAIT Ilimitado 200',
        descripcion: 'Internet y datos ilimitados por 30 días.',
        precio: 200.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 15,
        idProducto: 37200,
        compania: 'BAIT',
        logoUrl: ProviderLogos.getLogoUrl('Bait'),
      ),

      // ==========================================
      // 7. VIRGIN MOBILE
      // ==========================================
      ProductModel(
        id: '16',
        nombre: 'Virgin Mobile México 150',
        descripcion: 'Recargas y paquetes de datos móviles sin contrato.',
        precio: 150.00,
        categoria: 'Telefonía',
        disponible: true,
        idServicio: 16,
        idProducto: 16,
        compania: 'Virgin Mobile',
        logoUrl: ProviderLogos.getLogoUrl('Virgin'),
      ),

      // ==========================================
      // 8. AGUA POTABLE
      // ==========================================
      ProductModel(
        id: '5',
        nombre: 'Agua Potable SACMEX CDMX',
        descripcion: 'Pago de suministro agua potable Ciudad de México.',
        precio: 240.00,
        categoria: 'Agua',
        disponible: true,
        idServicio: 5,
        idProducto: 5,
        compania: 'Agua Potable',
        logoUrl: ProviderLogos.getLogoUrl('Agua'),
      ),
      ProductModel(
        id: '17',
        nombre: 'Agua y Drenaje de Monterrey',
        descripcion: 'Pago de suministro y alcantarillado Nuevo León.',
        precio: 280.00,
        categoria: 'Agua',
        disponible: true,
        idServicio: 5,
        idProducto: 17,
        compania: 'Agua Potable',
        logoUrl: ProviderLogos.getLogoUrl('Agua'),
      ),
      ProductModel(
        id: '18',
        nombre: 'CEA Comisión Estatal del Agua Querétaro',
        descripcion: 'Pago en línea de recibo de agua potable en Querétaro.',
        precio: 310.00,
        categoria: 'Agua',
        disponible: true,
        idServicio: 5,
        idProducto: 18,
        compania: 'Agua Potable',
        logoUrl: ProviderLogos.getLogoUrl('Agua'),
      ),
      ProductModel(
        id: '43',
        nombre: 'SIAPA Guadalajara Agua Potable',
        descripcion: 'Pago en línea de agua y alcantarillado Guadalajara.',
        precio: 360.00,
        categoria: 'Agua',
        disponible: true,
        idServicio: 5,
        idProducto: 43,
        compania: 'Agua Potable',
        logoUrl: ProviderLogos.getLogoUrl('Agua'),
      ),

      // ==========================================
      // 9. GAS NATURAL
      // ==========================================
      ProductModel(
        id: '9',
        nombre: 'Naturgy Gas Natural',
        descripcion: 'Pago de suministro de gas natural doméstico y comercial.',
        precio: 380.00,
        categoria: 'Gas Natural',
        disponible: true,
        idServicio: 9,
        idProducto: 9,
        compania: 'Gas Natural',
        logoUrl: ProviderLogos.getLogoUrl('Naturgy'),
      ),

      // ==========================================
      // 10. INTERNET, TELEFONÍA FIJA Y TELEVISIÓN
      // ==========================================
      ProductModel(
        id: '11',
        nombre: 'Telmex Infinitum (Recibo)',
        descripcion: 'Pago mensual de telefonía fija e internet Infinitum.',
        precio: 389.00,
        categoria: 'Internet & TV',
        disponible: true,
        idServicio: 11,
        idProducto: 11,
        compania: 'Telmex',
        logoUrl: ProviderLogos.getLogoUrl('Telmex'),
      ),
      ProductModel(
        id: '6',
        nombre: 'Izzi Telecom',
        descripcion: 'Pago de servicio de Internet de alta velocidad, telefonía y TV.',
        precio: 550.00,
        categoria: 'Internet & TV',
        disponible: true,
        idServicio: 6,
        idProducto: 6,
        compania: 'Izzi',
        logoUrl: ProviderLogos.getLogoUrl('Izzi'),
      ),
      ProductModel(
        id: '7',
        nombre: 'Totalplay Telecomunicaciones',
        descripcion: 'Abono mensual a paquetes de fibra óptica y televisión interactiva.',
        precio: 680.00,
        categoria: 'Internet & TV',
        disponible: true,
        idServicio: 7,
        idProducto: 7,
        compania: 'Totalplay',
        logoUrl: ProviderLogos.getLogoUrl('Totalplay'),
      ),
      ProductModel(
        id: '12',
        nombre: 'Megacable Comunicaciones',
        descripcion: 'Pago de paquete triple play televisión, teléfono e internet.',
        precio: 450.00,
        categoria: 'Internet & TV',
        disponible: true,
        idServicio: 12,
        idProducto: 12,
        compania: 'Megacable',
        logoUrl: ProviderLogos.getLogoUrl('Megacable'),
      ),
      ProductModel(
        id: '40',
        nombre: 'VeTV Recarga Quincenal',
        descripcion: '15 días de programación básica satelital.',
        precio: 109.00,
        categoria: 'Internet & TV',
        disponible: true,
        idServicio: 8,
        idProducto: 40,
        compania: 'Sky / VeTV',
        logoUrl: ProviderLogos.getLogoUrl('Sky'),
      ),
      ProductModel(
        id: '8',
        nombre: 'Sky México Mensualidad',
        descripcion: 'Recargas de televisión satelital y mensualidades.',
        precio: 260.00,
        categoria: 'Internet & TV',
        disponible: true,
        idServicio: 8,
        idProducto: 8,
        compania: 'Sky / VeTV',
        logoUrl: ProviderLogos.getLogoUrl('Sky'),
      ),
      ProductModel(
        id: '13',
        nombre: 'Dish México',
        descripcion: 'Pago mensual y recargas de televisión satelital Dish.',
        precio: 290.00,
        categoria: 'Internet & TV',
        disponible: true,
        idServicio: 13,
        idProducto: 13,
        compania: 'Dish',
        logoUrl: ProviderLogos.getLogoUrl('Dish'),
      ),

      // ==========================================
      // 11. TAG Y PEAJES
      // ==========================================
      ProductModel(
        id: '19',
        nombre: 'TAG Pase Peajes',
        descripcion: 'Recarga de telepeaje para autopistas urbanas y carreteras.',
        precio: 200.00,
        categoria: 'Servicios',
        disponible: true,
        idServicio: 19,
        idProducto: 19,
        compania: 'TAG Peajes',
        logoUrl: ProviderLogos.getLogoUrl('TAG Pase'),
      ),
      ProductModel(
        id: '46',
        nombre: 'TAG Televía Autopistas',
        descripcion: 'Recarga saldo dispositivo Televía para casetas.',
        precio: 250.00,
        categoria: 'Servicios',
        disponible: true,
        idServicio: 19,
        idProducto: 46,
        compania: 'TAG Peajes',
        logoUrl: ProviderLogos.getLogoUrl('TAG Pase'),
      ),

      // ==========================================
      // 12. TIENDAS DEPARTAMENTALES Y CRÉDITOS
      // ==========================================
      ProductModel(
        id: '20',
        nombre: 'Abono a Crédito Coppel',
        descripcion: 'Pago mensual de compras y préstamos en Coppel.',
        precio: 500.00,
        categoria: 'Servicios',
        disponible: true,
        idServicio: 20,
        idProducto: 20,
        compania: 'Coppel',
        logoUrl: ProviderLogos.getLogoUrl('Coppel'),
      ),
      ProductModel(
        id: '21',
        nombre: 'Tarjeta Departamental Liverpool',
        descripcion: 'Pago de saldo a tarjeta rosa y premium Liverpool.',
        precio: 600.00,
        categoria: 'Servicios',
        disponible: true,
        idServicio: 21,
        idProducto: 21,
        compania: 'Liverpool',
        logoUrl: ProviderLogos.getLogoUrl('Liverpool'),
      ),
      ProductModel(
        id: '45',
        nombre: 'Crédito Banco Azteca / Elektra',
        descripcion: 'Abono semanal y liquidación de préstamos Banco Azteca.',
        precio: 350.00,
        categoria: 'Servicios',
        disponible: true,
        idServicio: 45,
        idProducto: 45,
        compania: 'Coppel',
        logoUrl: ProviderLogos.getLogoUrl('Coppel'),
      ),

      // ==========================================
      // 13. STREAMING Y GAMING
      // ==========================================
      ProductModel(
        id: '23',
        nombre: 'Spotify Premium México',
        descripcion: 'Código prepago de música streaming sin anuncios.',
        precio: 129.00,
        categoria: 'Internet & TV',
        disponible: true,
        idServicio: 23,
        idProducto: 23,
        compania: 'Spotify',
        logoUrl: ProviderLogos.getLogoUrl('Spotify'),
      ),
      ProductModel(
        id: '22',
        nombre: 'Tarjeta Regalo Netflix',
        descripcion: 'Pin y saldo para suscripción mensual a Netflix.',
        precio: 300.00,
        categoria: 'Internet & TV',
        disponible: true,
        idServicio: 22,
        idProducto: 22,
        compania: 'Netflix',
        logoUrl: ProviderLogos.getLogoUrl('Netflix'),
      ),
      ProductModel(
        id: '24',
        nombre: 'PlayStation Network (PSN Card)',
        descripcion: 'Saldo digital para comprar juegos y PS Plus.',
        precio: 200.00,
        categoria: 'Internet & TV',
        disponible: true,
        idServicio: 24,
        idProducto: 24,
        compania: 'Gaming',
        logoUrl: ProviderLogos.getLogoUrl('Playstation'),
      ),
      ProductModel(
        id: '25',
        nombre: 'Xbox Game Pass / Tarjeta Regalo',
        descripcion: 'Suscripción Ultimate y saldo en Xbox Store.',
        precio: 249.00,
        categoria: 'Internet & TV',
        disponible: true,
        idServicio: 25,
        idProducto: 25,
        compania: 'Gaming',
        logoUrl: ProviderLogos.getLogoUrl('Xbox'),
      ),

      // ==========================================
      // 14. VENTA POR CATÁLOGO
      // ==========================================
      ProductModel(
        id: '47',
        nombre: 'Avon Pedido en Línea',
        descripcion: 'Pago de campaña y órdenes de venta directa Avon.',
        precio: 400.00,
        categoria: 'Servicios',
        disponible: true,
        idServicio: 47,
        idProducto: 47,
        compania: 'Catálogo',
        logoUrl: ProviderLogos.getLogoUrl('Catálogo'),
      ),
      ProductModel(
        id: '48',
        nombre: 'Betterware México Catálogo',
        descripcion: 'Pago de saldo distribuidora y pedidos Betterware.',
        precio: 350.00,
        categoria: 'Servicios',
        disponible: true,
        idServicio: 48,
        idProducto: 48,
        compania: 'Catálogo',
        logoUrl: ProviderLogos.getLogoUrl('Catálogo'),
      ),
      ProductModel(
        id: '49',
        nombre: 'Jafra Cosmetics México',
        descripcion: 'Pago en línea de consultoras y compras Jafra.',
        precio: 500.00,
        categoria: 'Servicios',
        disponible: true,
        idServicio: 49,
        idProducto: 49,
        compania: 'Catálogo',
        logoUrl: ProviderLogos.getLogoUrl('Catálogo'),
      ),
      ProductModel(
        id: '50',
        nombre: 'Mary Kay Cosméticos',
        descripcion: 'Pago de pedidos y órdenes de belleza Mary Kay.',
        precio: 600.00,
        categoria: 'Servicios',
        disponible: true,
        idServicio: 50,
        idProducto: 50,
        compania: 'Catálogo',
        logoUrl: ProviderLogos.getLogoUrl('Catálogo'),
      ),

      // ==========================================
      // 15. AFORE
      // ==========================================
      ProductModel(
        id: '10',
        nombre: 'Aportación Voluntaria AFORE',
        descripcion: 'Depósito a cuenta individual de retiro y ahorro para el retiro.',
        precio: 500.00,
        categoria: 'AFORE',
        disponible: true,
        idServicio: 10,
        idProducto: 10,
        compania: 'AFORE',
        logoUrl: ProviderLogos.getLogoUrl('Afore'),
      ),
    ];
  }
}
