import 'package:flutter/material.dart';

/// Catálogo de imágenes, logotipos oficiales y estilos por proveedor de GestoPago
class ProviderLogos {
  /// Obtiene la URL del logotipo oficial del proveedor según el nombre del producto o servicio y su categoría
  static String getLogoUrl(String? productName, {String? category}) {
    final lower = '${productName ?? ''} ${category ?? ''}'.toLowerCase();

    // 1. Telecomunicaciones principales
    if (lower.contains('telcel') || lower.contains('amigo sin limite')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/15/Telcel_2014_logo.svg/320px-Telcel_2014_logo.svg.png';
    }
    if (lower.contains('movistar')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/9e/Movistar_logo_2020.svg/320px-Movistar_logo_2020.svg.png';
    }
    if (lower.contains('at&t') || lower.contains('att') || lower.contains('at-t')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/31/AT%26T_logo_2016.svg/320px-AT%26T_logo_2016.svg.png';
    }
    if (lower.contains('unefon') || lower.contains('unefón')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/11/Unef%C3%B3n_Logo.svg/320px-Unef%C3%B3n_Logo.svg.png';
    }
    if (lower.contains('bait')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/8/87/Bait_logo.png/320px-Bait_logo.png';
    }
    if (lower.contains('virgin')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/1d/Virgin_Mobile_logo.svg/320px-Virgin_Mobile_logo.svg.png';
    }
    if (lower.contains('airalo')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c2/Airalo_Logo.png/320px-Airalo_Logo.png';
    }

    // 2. Servicios del Hogar & Energía
    if (lower.contains('cfe') || lower.contains('luz') || lower.contains('electricidad')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/c/cf/Logo_CFE.svg/320px-Logo_CFE.svg.png';
    }
    if (lower.contains('agua') || lower.contains('sacmex') || lower.contains('siapa') || lower.contains('cea') || lower.contains('cespt') || lower.contains('ciapacov')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e4/Agua_de_Puebla_para_Todos_logo.png/320px-Agua_de_Puebla_para_Todos_logo.png';
    }
    if (lower.contains('naturgy') || lower.contains('gas')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/a/a2/Naturgy_Logo.svg/320px-Naturgy_Logo.svg.png';
    }

    // 3. Internet, TV y Telefonía Fija
    if (lower.contains('telmex')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7b/Logo_de_Telmex.svg/320px-Logo_de_Telmex.svg.png';
    }
    if (lower.contains('megacable')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/9f/Megacable_logo.svg/320px-Megacable_logo.svg.png';
    }
    if (lower.contains('izzi')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/8/87/Izzi_telecom_logo.svg/320px-Izzi_telecom_logo.svg.png';
    }
    if (lower.contains('totalplay')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/22/Totalplay_logo.svg/320px-Totalplay_logo.svg.png';
    }
    if (lower.contains('dish')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/4c/Dish_Network_logo.svg/320px-Dish_Network_logo.svg.png';
    }
    if (lower.contains('sky') || lower.contains('vetv')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/94/Sky_Group_logo.svg/320px-Sky_Group_logo.svg.png';
    }

    // 4. Entretenimiento, Cine & Streaming
    if (lower.contains('cinepolis') || lower.contains('cinépolis')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/8/82/Cin%C3%A9polis_logo.svg/320px-Cin%C3%A9polis_logo.svg.png';
    }
    if (lower.contains('cinemex')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/d/df/Cinemex_logo.svg/320px-Cinemex_logo.svg.png';
    }
    if (lower.contains('netflix')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/08/Netflix_2015_logo.svg/320px-Netflix_2015_logo.svg.png';
    }
    if (lower.contains('spotify')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/19/Spotify_logo_without_text.svg/320px-Spotify_logo_without_text.svg.png';
    }
    if (lower.contains('prime video') || (lower.contains('amazon') && lower.contains('prime'))) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/11/Amazon_Prime_Video_logo.svg/320px-Amazon_Prime_Video_logo.svg.png';
    }
    if (lower.contains('youtube')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/b/b8/YouTube_Logo_2017.svg/320px-YouTube_Logo_2017.svg.png';
    }
    if (lower.contains('vix')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/f6/ViX_logo.svg/320px-ViX_logo.svg.png';
    }
    if (lower.contains('crunchyroll')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/75/Crunchyroll_Logo.svg/320px-Crunchyroll_Logo.svg.png';
    }
    if (lower.contains('starbucks')) {
      return 'https://upload.wikimedia.org/wikipedia/en/thumb/d/d3/Starbucks_Corporation_Logo_2011.svg/320px-Starbucks_Corporation_Logo_2011.svg.png';
    }
    if (lower.contains('krispy kreme')) {
      return 'https://upload.wikimedia.org/wikipedia/en/thumb/e/ee/Krispy_Kreme_logo.svg/320px-Krispy_Kreme_logo.svg.png';
    }
    if (lower.contains('google play')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7a/Google_Play_2022_logo.svg/320px-Google_Play_2022_logo.svg.png';
    }

    // 5. Gaming
    if (lower.contains('playstation') || lower.contains('psn')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/4e/Playstation_logo_colour.svg/320px-Playstation_logo_colour.svg.png';
    }
    if (lower.contains('xbox')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/f9/Xbox_one_logo.svg/320px-Xbox_one_logo.svg.png';
    }
    if (lower.contains('nintendo')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/0d/Nintendo.svg/320px-Nintendo.svg.png';
    }
    if (lower.contains('free fire')) {
      return 'https://upload.wikimedia.org/wikipedia/en/thumb/a/ae/Garena_Free_Fire_Logo.svg/320px-Garena_Free_Fire_Logo.svg.png';
    }
    if (lower.contains('roblox')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/3a/Roblox_player_icon_black.svg/320px-Roblox_player_icon_black.svg.png';
    }

    // 6. TAGs y Peajes
    if (lower.contains('pase') || lower.contains('tag')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/4b/Logo_PASE.png/320px-Logo_PASE.png';
    }

    // 7. Tiendas Departamentales & Bancos
    if (lower.contains('coppel')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/2/23/Coppel_logo.svg/320px-Coppel_logo.svg.png';
    }
    if (lower.contains('liverpool') || lower.contains('suburbia')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/a/a2/Liverpool_logo.svg/320px-Liverpool_logo.svg.png';
    }
    if (lower.contains('bbva')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/7b/BBVA_2019.svg/320px-BBVA_2019.svg.png';
    }
    if (lower.contains('santander')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/b/b8/Banco_Santander_Logotipo.svg/320px-Banco_Santander_Logotipo.svg.png';
    }
    if (lower.contains('banamex') || lower.contains('citibanamex')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/13/Citibanamex_logo.svg/320px-Citibanamex_logo.svg.png';
    }
    if (lower.contains('azteca') || lower.contains('elektra')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/77/Banco_Azteca_logo.svg/320px-Banco_Azteca_logo.svg.png';
    }
    if (lower.contains('mercado pago')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/52/Mercado_Pago_logo.svg/320px-Mercado_Pago_logo.svg.png';
    }
    if (lower.contains('nu') || lower.contains('nubank')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/f7/Nubank_logo_2021.svg/320px-Nubank_logo_2021.svg.png';
    }
    if (lower.contains('infonavit')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/8/87/Infonavit_logo.svg/320px-Infonavit_logo.svg.png';
    }

    // 8. Pronósticos y Lotería
    if (lower.contains('pronostico') || lower.contains('tris') || lower.contains('chispazo') || lower.contains('melate') || lower.contains('loteria') || lower.contains('gana gato')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/1e/Pron%C3%B3sticos_para_la_Asistencia_P%C3%BAblica_logo.png/320px-Pron%C3%B3sticos_para_la_Asistencia_P%C3%BAblica_logo.png';
    }

    // 9. Ciberseguridad & Antivirus
    if (lower.contains('norton')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/07/NortonLifeLock_logo.svg/320px-NortonLifeLock_logo.svg.png';
    }
    if (lower.contains('kaspersky')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/77/Kaspersky_Lab_logo.svg/320px-Kaspersky_Lab_logo.svg.png';
    }
    if (lower.contains('bitdefender')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c5/Bitdefender_Logo.svg/320px-Bitdefender_Logo.svg.png';
    }
    if (lower.contains('mcafee')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/02/McAfee_logo.svg/320px-McAfee_logo.svg.png';
    }

    // 10. Catálogo y Belleza
    if (lower.contains('avon')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/4/42/Avon_Products_logo.svg/320px-Avon_Products_logo.svg.png';
    }
    if (lower.contains('natura')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/3/36/Natura_Cosmeticos_logo.svg/320px-Natura_Cosmeticos_logo.svg.png';
    }
    if (lower.contains('herbalife')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/17/Herbalife_Nutrition_logo.svg/320px-Herbalife_Nutrition_logo.svg.png';
    }

    // 11. Autobuses y Viajes
    if (lower.contains('ado') || lower.contains('autobuses de oriente')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/90/ADO_logo.svg/320px-ADO_logo.svg.png';
    }
    if (lower.contains('estrella blanca') || lower.contains('futura')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/e/e4/Grupo_Estrella_Blanca_logo.png/320px-Grupo_Estrella_Blanca_logo.png';
    }
    if (lower.contains('primera plus')) {
      return 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/02/Primera_Plus_logo.png/320px-Primera_Plus_logo.png';
    }

    return '';
  }

  /// Obtiene el color de identidad corporativa según el proveedor
  static Color getBrandColor(String? productName, {String? category}) {
    final lower = '${productName ?? ''} ${category ?? ''}'.toLowerCase();

    if (lower.contains('cfe') || lower.contains('luz') || lower.contains('electricidad')) return const Color(0xFFF59E0B);
    if (lower.contains('telcel')) return const Color(0xFF0284C7);
    if (lower.contains('movistar')) return const Color(0xFF019DF4);
    if (lower.contains('at&t') || lower.contains('att') || lower.contains('at-t')) return const Color(0xFF00A8E0);
    if (lower.contains('unefon')) return const Color(0xFFFBBF24);
    if (lower.contains('bait')) return const Color(0xFF2563EB);
    if (lower.contains('virgin')) return const Color(0xFFDC2626);
    if (lower.contains('airalo')) return const Color(0xFF0D9488);
    if (lower.contains('cinepolis') || lower.contains('cinépolis')) return const Color(0xFF1E3A8A);
    if (lower.contains('afore') || lower.contains('sar')) return const Color(0xFF8B5CF6);
    if (lower.contains('caliente')) return const Color(0xFFEF4444);
    if (lower.contains('dish')) return const Color(0xFFED1C24);
    if (lower.contains('sky')) return const Color(0xFF2563EB);
    if (lower.contains('izzi')) return const Color(0xFFFF007A);
    if (lower.contains('totalplay')) return const Color(0xFFEF4444);
    if (lower.contains('naturgy') || lower.contains('gas')) return const Color(0xFFF97316);
    if (lower.contains('agua') || lower.contains('sacmex') || lower.contains('ciapacov') || lower.contains('cea')) return const Color(0xFF06B6D4);
    if (lower.contains('pronostico') || lower.contains('tris') || lower.contains('chispazo') || lower.contains('melate') || lower.contains('loteria')) return const Color(0xFFE11D48);
    if (lower.contains('norton')) return const Color(0xFFEAB308);
    if (lower.contains('kaspersky')) return const Color(0xFF059669);
    if (lower.contains('bitdefender')) return const Color(0xFFDC2626);
    if (lower.contains('coppel')) return const Color(0xFFFACC15);
    if (lower.contains('liverpool')) return const Color(0xFFEC4899);
    if (lower.contains('prime') || lower.contains('amazon')) return const Color(0xFF0284C7);
    if (lower.contains('youtube')) return const Color(0xFFDC2626);
    if (lower.contains('netflix')) return const Color(0xFFE50914);
    if (lower.contains('spotify')) return const Color(0xFF10B981);
    if (lower.contains('pase') || lower.contains('televia') || lower.contains('easytrip')) return const Color(0xFF10B981);

    return const Color(0xFF0EA5E9);
  }

  /// Obtiene un icono representativo si no hay imagen de red
  static IconData getFallbackIcon(String? productName, String? category) {
    final lower = '${productName ?? ''} ${category ?? ''}'.toLowerCase();

    if (lower.contains('afore') || lower.contains('sar') || lower.contains('retiro')) {
      return Icons.savings_rounded;
    }
    if (lower.contains('caliente') || lower.contains('apuesta') || lower.contains('casino')) {
      return Icons.local_fire_department_rounded;
    }
    if (lower.contains('saldo') || lower.contains('consulta')) {
      return Icons.account_balance_wallet_rounded;
    }
    if (lower.contains('cinepolis') || lower.contains('cinépolis') || lower.contains('boleto') || lower.contains('cine')) {
      return Icons.local_movies_rounded;
    }
    if (lower.contains('recarga') || lower.contains('telcel') || lower.contains('movil') || lower.contains('telefono') || lower.contains('at&t') || lower.contains('unefon') || lower.contains('bait') || lower.contains('datos')) {
      return Icons.phone_android_rounded;
    }
    if (lower.contains('cfe') || lower.contains('luz') || lower.contains('energia') || lower.contains('electricidad')) {
      return Icons.bolt_rounded;
    }
    if (lower.contains('agua') || lower.contains('sacmex') || lower.contains('drenaje') || lower.contains('ciapacov') || lower.contains('cea')) {
      return Icons.water_drop_rounded;
    }
    if (lower.contains('gas') || lower.contains('naturgy')) {
      return Icons.local_fire_department_rounded;
    }
    if (lower.contains('tv') || lower.contains('cable') || lower.contains('sky') || lower.contains('dish') || lower.contains('izzi')) {
      return Icons.tv_rounded;
    }
    if (lower.contains('internet') || lower.contains('fibra') || lower.contains('totalplay') || lower.contains('netwey')) {
      return Icons.wifi_rounded;
    }
    if (lower.contains('juegos') || lower.contains('xbox') || lower.contains('playstation') || lower.contains('gaming')) {
      return Icons.sports_esports_rounded;
    }
    if (lower.contains('tag') || lower.contains('pase') || lower.contains('televia') || lower.contains('easytrip')) {
      return Icons.directions_car_filled_rounded;
    }
    if (lower.contains('antivirus') || lower.contains('norton') || lower.contains('kaspersky') || lower.contains('bitdefender')) {
      return Icons.shield_rounded;
    }
    if (lower.contains('pronostico') || lower.contains('tris') || lower.contains('chispazo') || lower.contains('melate') || lower.contains('loteria') || lower.contains('gana gato')) {
      return Icons.confirmation_number_rounded;
    }
    if (lower.contains('streaming') || lower.contains('netflix') || lower.contains('spotify') || lower.contains('youtube') || lower.contains('vix') || lower.contains('prime')) {
      return Icons.play_circle_fill_rounded;
    }
    if (lower.contains('belleza') || lower.contains('avon') || lower.contains('natura') || lower.contains('fuller') || lower.contains('jafra')) {
      return Icons.auto_awesome_rounded;
    }
    return Icons.credit_card_rounded;
  }
}
