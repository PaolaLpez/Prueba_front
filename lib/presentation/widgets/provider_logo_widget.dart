import 'package:flutter/material.dart';
import '../../core/utils/provider_logos.dart';

/// Widget que despliega el logotipo e identidad visual oficial de cada empresa proveedora
class ProviderLogoWidget extends StatelessWidget {
  final String? logoUrl;
  final String productName;
  final String? category;
  final double size;

  const ProviderLogoWidget({
    super.key,
    this.logoUrl,
    required this.productName,
    this.category,
    this.size = 54,
  });

  @override
  Widget build(BuildContext context) {
    if (logoUrl != null && logoUrl!.startsWith('http')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(size * 0.22),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(size * 0.22),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.18),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Image.network(
            logoUrl!,
            width: size,
            height: size,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return _buildOfficialBrandBadge(productName, category: category);
            },
          ),
        ),
      );
    }

    return _buildOfficialBrandBadge(productName, category: category);
  }

  /// Construye la imagen/logotipo oficial de la empresa correspondiente sin desproporción ni desbordamientos
  Widget _buildOfficialBrandBadge(String name, {String? category}) {
    final lower = '$name ${category ?? ''}'.toLowerCase();

    // 0. Transferencias y Dispersiones
    if (lower.contains('transfer') || lower.contains('dispersi')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF0F2B48),
        borderColor: const Color(0xFF0284C7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.swap_horiz_rounded, color: Color(0xFF38BDF8), size: 22),
            Text(
              'TRANSFER',
              style: TextStyle(
                color: Color(0xFF38BDF8),
                fontWeight: FontWeight.w900,
                fontSize: 7.5,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      );
    }

    // 1. CFE
    if (lower.contains('cfe') || lower.contains('luz') || lower.contains('electricidad')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF006847),
        borderColor: const Color(0xFF00855A),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.bolt_rounded, color: Color(0xFFFFD100), size: 18),
            Text(
              'CFE',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 13,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      );
    }

    // 2. TELCEL
    if (lower.contains('telcel')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF002F6C),
        borderColor: const Color(0xFF0284C7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'telcel',
                style: TextStyle(
                  color: Color(0xFF002F6C),
                  fontWeight: FontWeight.w900,
                  fontSize: 10.5,
                  letterSpacing: -0.4,
                ),
              ),
            ),
            const SizedBox(height: 2),
            const Icon(Icons.cell_tower_rounded, color: Color(0xFF38BDF8), size: 12),
          ],
        ),
      );
    }

    // 3. MOVISTAR
    if (lower.contains('movistar')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF012B54),
        borderColor: const Color(0xFF019DF4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Text(
              'M',
              style: TextStyle(
                color: Color(0xFF5BC500),
                fontWeight: FontWeight.w900,
                fontSize: 20,
                height: 1.0,
              ),
            ),
            Text(
              'movistar',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 8,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
      );
    }

    // 4. AT&T
    if (lower.contains('at&t') || lower.contains('att')) {
      return _brandBadgeContainer(
        bgColor: Colors.white,
        borderColor: const Color(0xFF00A8E0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.public_rounded, color: Color(0xFF00A8E0), size: 16),
            SizedBox(height: 1),
            Text(
              'AT&T',
              style: TextStyle(
                color: Color(0xFF00A8E0),
                fontWeight: FontWeight.w900,
                fontSize: 11,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
      );
    }

    // 5. UNEFÓN
    if (lower.contains('unefon') || lower.contains('unefón')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFFFFCC00),
        borderColor: const Color(0xFFE5B800),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.phone_android_rounded, color: Colors.black87, size: 15),
            Text(
              'unefon',
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.w900,
                fontSize: 10.5,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
      );
    }

    // 6. BAIT
    if (lower.contains('bait')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF0046BE),
        borderColor: const Color(0xFF38BDF8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.signal_cellular_alt_rounded, color: Color(0xFFFFC220), size: 15),
            Text(
              'bait',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 12,
                letterSpacing: -0.4,
              ),
            ),
          ],
        ),
      );
    }

    // 7. VIRGIN MOBILE
    if (lower.contains('virgin')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFFD80000),
        borderColor: const Color(0xFFFF4D4D),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.phone_iphone_rounded, color: Colors.white, size: 15),
            Text(
              'Virgin',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 10.5,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      );
    }

    // 8. IZZI TELECOM
    if (lower.contains('izzi')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF181824),
        borderColor: const Color(0xFFFF007A),
        child: Center(
          child: RichText(
            text: const TextSpan(
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
              children: [
                TextSpan(text: 'i', style: TextStyle(color: Color(0xFFFF007A))),
                TextSpan(text: 'zz', style: TextStyle(color: Colors.white)),
                TextSpan(text: 'i', style: TextStyle(color: Color(0xFFFF007A))),
              ],
            ),
          ),
        ),
      );
    }

    // 9. TOTALPLAY
    if (lower.contains('totalplay')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF0F172A),
        borderColor: const Color(0xFFEF4444),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.circle, size: 4, color: Color(0xFFEF4444)),
                SizedBox(width: 2),
                Icon(Icons.circle, size: 4, color: Color(0xFF3B82F6)),
                SizedBox(width: 2),
                Icon(Icons.circle, size: 4, color: Color(0xFF10B981)),
              ],
            ),
            const SizedBox(height: 2),
            RichText(
              text: const TextSpan(
                style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w900),
                children: [
                  TextSpan(text: 'total', style: TextStyle(color: Colors.white)),
                  TextSpan(text: 'play', style: TextStyle(color: Color(0xFFEF4444))),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // 10. TELMEX
    if (lower.contains('telmex')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF003882),
        borderColor: const Color(0xFF0284C7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.call_rounded, color: Colors.white, size: 15),
            Text(
              'TELMEX',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 9,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      );
    }

    // 11. MEGACABLE
    if (lower.contains('megacable')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF002244),
        borderColor: const Color(0xFFE31B23),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.tv_rounded, color: Color(0xFFE31B23), size: 15),
            Text(
              'MEGA',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 9.5,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      );
    }

    // 12. SKY / VETV
    if (lower.contains('sky') || lower.contains('vetv')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF001F5C),
        borderColor: const Color(0xFF0072CE),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.satellite_alt_rounded, color: Color(0xFF38BDF8), size: 15),
            Text(
              'sky',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 13,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      );
    }

    // 13. DISH
    if (lower.contains('dish')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFFED1C24),
        borderColor: const Color(0xFFFF6B6B),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.live_tv_rounded, color: Colors.white, size: 15),
            Text(
              'dish',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 12,
                letterSpacing: -0.4,
              ),
            ),
          ],
        ),
      );
    }

    // 14. NATURGY GAS NATURAL
    if (lower.contains('naturgy') || lower.contains('gas')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFFFFF7ED),
        borderColor: const Color(0xFFF97316),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.local_fire_department_rounded, color: Color(0xFFF97316), size: 16),
            Text(
              'naturgy',
              style: TextStyle(
                color: Color(0xFFEA580C),
                fontWeight: FontWeight.w900,
                fontSize: 9.5,
              ),
            ),
          ],
        ),
      );
    }

    // 15. AGUA POTABLE (SACMEX / SIAPA / MONTERREY)
    if (lower.contains('agua') || lower.contains('sacmex') || lower.contains('siapa')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF083344),
        borderColor: const Color(0xFF06B6D4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.water_drop_rounded, color: Color(0xFF22D3EE), size: 16),
            Text(
              'SACMEX',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 8.5,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      );
    }

    // 16. COPPEL
    if (lower.contains('coppel')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF003882),
        borderColor: const Color(0xFFFFCC00),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.shopping_bag_rounded, color: Color(0xFFFFCC00), size: 15),
            Text(
              'Coppel',
              style: TextStyle(
                color: Color(0xFFFFCC00),
                fontWeight: FontWeight.w900,
                fontSize: 9.5,
              ),
            ),
          ],
        ),
      );
    }

    // 17. LIVERPOOL / SUBURBIA
    if (lower.contains('liverpool') || lower.contains('suburbia')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFFD81B60),
        borderColor: const Color(0xFFF06292),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.credit_card_rounded, color: Colors.white, size: 15),
            Text(
              'Liverpool',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 8.5,
              ),
            ),
          ],
        ),
      );
    }

    // 18. SPOTIFY
    if (lower.contains('spotify')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF121212),
        borderColor: const Color(0xFF1DB954),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.graphic_eq_rounded, color: Color(0xFF1DB954), size: 16),
            Text(
              'Spotify',
              style: TextStyle(
                color: Color(0xFF1DB954),
                fontWeight: FontWeight.w800,
                fontSize: 8.5,
              ),
            ),
          ],
        ),
      );
    }

    // 19. NETFLIX
    if (lower.contains('netflix')) {
      return _brandBadgeContainer(
        bgColor: Colors.black,
        borderColor: const Color(0xFFE50914),
        child: const Center(
          child: Text(
            'N',
            style: TextStyle(
              color: Color(0xFFE50914),
              fontWeight: FontWeight.w900,
              fontSize: 22,
            ),
          ),
        ),
      );
    }

    // 20. GAMING
    if (lower.contains('playstation') || lower.contains('xbox') || lower.contains('gaming')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF107C10),
        borderColor: const Color(0xFF22C55E),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.sports_esports_rounded, color: Colors.white, size: 16),
            Text(
              'GAMES',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 8,
              ),
            ),
          ],
        ),
      );
    }

    // 21. TAG PEAJES
    if (lower.contains('tag') || lower.contains('pase') || lower.contains('televia')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF005A36),
        borderColor: const Color(0xFF10B981),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.directions_car_filled_rounded, color: Colors.white, size: 15),
            Text(
              'PASE',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 9.5,
              ),
            ),
          ],
        ),
      );
    }

    // 22. AFORE
    if (lower.contains('afore') || lower.contains('sar')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF3B0764),
        borderColor: const Color(0xFFA855F7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.account_balance_rounded, color: Color(0xFFD8B4FE), size: 16),
            Text(
              'AFORE',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 9.5,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      );
    }

    // 23. CATÁLOGO
    if (lower.contains('avon') || lower.contains('betterware') || lower.contains('jafra') || lower.contains('mary kay')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF831843),
        borderColor: const Color(0xFFF472B6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.auto_awesome_rounded, color: Color(0xFFF472B6), size: 15),
            Text(
              'BELLEZA',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 8,
              ),
            ),
          ],
        ),
      );
    }

    // 24. CINÉPOLIS
    if (lower.contains('cinepolis') || lower.contains('cinépolis')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF0A192F),
        borderColor: const Color(0xFFFBBF24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.local_movies_rounded, color: Color(0xFFFBBF24), size: 16),
            Text(
              'Cinépolis',
              style: TextStyle(
                color: Color(0xFFFBBF24),
                fontWeight: FontWeight.w900,
                fontSize: 8.5,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      );
    }

    // 25. AMAZON PRIME / PRIME VIDEO
    if (lower.contains('prime video') || (lower.contains('amazon') && lower.contains('prime'))) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF0F172A),
        borderColor: const Color(0xFF0284C7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.play_arrow_rounded, color: Color(0xFF38BDF8), size: 16),
            Text(
              'prime',
              style: TextStyle(
                color: Color(0xFF38BDF8),
                fontWeight: FontWeight.w900,
                fontSize: 10,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
      );
    }

    // 26. YOUTUBE PREMIUM
    if (lower.contains('youtube')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF18181B),
        borderColor: const Color(0xFFEF4444),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.play_circle_fill_rounded, color: Color(0xFFEF4444), size: 16),
            Text(
              'YouTube',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 8.5,
              ),
            ),
          ],
        ),
      );
    }

    // 27. VIX PREMIUM
    if (lower.contains('vix')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFFEA580C),
        borderColor: const Color(0xFFF97316),
        child: const Center(
          child: Text(
            'ViX',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 14,
              letterSpacing: -0.5,
            ),
          ),
        ),
      );
    }

    // 28. AIRALO
    if (lower.contains('airalo')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF134E4A),
        borderColor: const Color(0xFF14B8A6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.language_rounded, color: Color(0xFF2DD4BF), size: 15),
            Text(
              'airalo',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 9,
              ),
            ),
          ],
        ),
      );
    }

    // 29. ANTIVIRUS & SEGURIDAD (Norton, Kaspersky, Bitdefender)
    if (lower.contains('norton') || lower.contains('kaspersky') || lower.contains('bitdefender')) {
      final isNorton = lower.contains('norton');
      final isKaspersky = lower.contains('kaspersky');
      final color = isNorton
          ? const Color(0xFFEAB308)
          : (isKaspersky ? const Color(0xFF10B981) : const Color(0xFFEF4444));
      final label = isNorton ? 'Norton' : (isKaspersky ? 'Kaspersky' : 'Bitdefender');

      return _brandBadgeContainer(
        bgColor: const Color(0xFF0F172A),
        borderColor: color,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shield_rounded, color: color, size: 15),
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 7.5,
              ),
            ),
          ],
        ),
      );
    }

    // 30. OPERADORES MÓVILES VIRTUALES (Oui, Flash, BigCel, Ultracel, Diri, Pillofon, Bienestar, Netwey)
    if (lower.contains('oui') ||
        lower.contains('flash') ||
        lower.contains('bigcel') ||
        lower.contains('ultracel') ||
        lower.contains('diri') ||
        lower.contains('pillofon') ||
        lower.contains('bienestar') ||
        lower.contains('netwey') ||
        lower.contains('abib') ||
        lower.contains('mimovil') ||
        lower.contains('wimo') ||
        lower.contains('newww') ||
        lower.contains('telmovil')) {
      String omvName = 'MÓVIL';
      Color omvColor = const Color(0xFF38BDF8);
      if (lower.contains('oui')) { omvName = 'OUI'; omvColor = const Color(0xFFEAB308); }
      else if (lower.contains('flash')) { omvName = 'FLASH'; omvColor = const Color(0xFF3B82F6); }
      else if (lower.contains('bigcel')) { omvName = 'BIGCEL'; omvColor = const Color(0xFFEC4899); }
      else if (lower.contains('ultracel')) { omvName = 'ULTRA'; omvColor = const Color(0xFF6366F1); }
      else if (lower.contains('diri')) { omvName = 'DIRI'; omvColor = const Color(0xFF10B981); }
      else if (lower.contains('pillofon')) { omvName = 'PILLO'; omvColor = const Color(0xFFF97316); }
      else if (lower.contains('bienestar')) { omvName = 'BIENESTAR'; omvColor = const Color(0xFF991B1B); }
      else if (lower.contains('netwey')) { omvName = 'NETWEY'; omvColor = const Color(0xFF06B6D4); }
      else if (lower.contains('abib')) { omvName = 'ABIB'; omvColor = const Color(0xFF14B8A6); }

      return _brandBadgeContainer(
        bgColor: const Color(0xFF0F172A),
        borderColor: omvColor,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cell_tower_rounded, color: omvColor, size: 14),
            Text(
              omvName,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 8,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      );
    }

    // 31. CINEMEX
    if (lower.contains('cinemex')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFFC00000),
        borderColor: const Color(0xFFFF4D4D),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.movie_filter_rounded, color: Colors.white, size: 15),
            Text(
              'cinemex',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 9,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
      );
    }

    // 32. GOOGLE PLAY
    if (lower.contains('google play')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF1E293B),
        borderColor: const Color(0xFF34D399),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.play_arrow_rounded, color: Color(0xFF34D399), size: 16),
            Text(
              'Play Store',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 8,
              ),
            ),
          ],
        ),
      );
    }

    // 33. STARBUCKS
    if (lower.contains('starbucks')) {
      return _brandBadgeContainer(
        bgColor: const Color(0xFF006241),
        borderColor: const Color(0xFF00754A),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.coffee_rounded, color: Colors.white, size: 15),
            Text(
              'STARBUCKS',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 7.5,
              ),
            ),
          ],
        ),
      );
    }

    // 34. BANCOS Y FINTECH (BBVA, Santander, Banamex, Azteca, Nu, Mercado Pago)
    if (lower.contains('bbva') ||
        lower.contains('santander') ||
        lower.contains('banamex') ||
        lower.contains('citibanamex') ||
        lower.contains('azteca') ||
        lower.contains('elektra') ||
        lower.contains('mercado pago') ||
        lower.contains('nu') ||
        lower.contains('nubank') ||
        lower.contains('infonavit')) {
      String bankName = 'BANCO';
      Color bankBg = const Color(0xFF0F172A);
      Color bankBorder = const Color(0xFF38BDF8);

      if (lower.contains('bbva')) {
        bankName = 'BBVA';
        bankBg = const Color(0xFF072146);
        bankBorder = const Color(0xFF004481);
      } else if (lower.contains('santander')) {
        bankName = 'Santander';
        bankBg = const Color(0xFFEC0000);
        bankBorder = const Color(0xFFFF4D4D);
      } else if (lower.contains('banamex') || lower.contains('citibanamex')) {
        bankName = 'Citibanamex';
        bankBg = const Color(0xFF002D72);
        bankBorder = const Color(0xFF0072CE);
      } else if (lower.contains('azteca') || lower.contains('elektra')) {
        bankName = 'Azteca';
        bankBg = const Color(0xFF004D40);
        bankBorder = const Color(0xFFFFB300);
      } else if (lower.contains('mercado pago')) {
        bankName = 'Mercado Pago';
        bankBg = const Color(0xFF009EE3);
        bankBorder = const Color(0xFF38BDF8);
      } else if (lower.contains('nu') || lower.contains('nubank')) {
        bankName = 'Nu';
        bankBg = const Color(0xFF820AD1);
        bankBorder = const Color(0xFFA855F7);
      } else if (lower.contains('infonavit')) {
        bankName = 'INFONAVIT';
        bankBg = const Color(0xFFD32F2F);
        bankBorder = const Color(0xFFEF5350);
      }

      return _brandBadgeContainer(
        bgColor: bankBg,
        borderColor: bankBorder,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.account_balance_rounded, color: Colors.white, size: 14),
            Text(
              bankName,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 8,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      );
    }

    // 35. AUTOBUSES (ADO, Estrella Blanca, Primera Plus)
    if (lower.contains('ado') ||
        lower.contains('estrella blanca') ||
        lower.contains('futura') ||
        lower.contains('primera plus') ||
        lower.contains('autobus')) {
      String busName = 'BUS';
      Color busBg = const Color(0xFF1E293B);
      Color busBorder = const Color(0xFF38BDF8);

      if (lower.contains('ado')) {
        busName = 'ADO';
        busBg = const Color(0xFFD32F2F);
        busBorder = const Color(0xFFFFCDD2);
      } else if (lower.contains('estrella blanca') || lower.contains('futura')) {
        busName = 'E. BLANCA';
        busBg = const Color(0xFF0D47A1);
        busBorder = const Color(0xFF90CAF9);
      } else if (lower.contains('primera plus')) {
        busName = '1ra PLUS';
        busBg = const Color(0xFF1B5E20);
        busBorder = const Color(0xFFA5D6A7);
      }

      return _brandBadgeContainer(
        bgColor: busBg,
        borderColor: busBorder,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.directions_bus_rounded, color: Colors.white, size: 14),
            Text(
              busName,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 8,
              ),
            ),
          ],
        ),
      );
    }

    // Fallback general
    final brandColor = ProviderLogos.getBrandColor(name, category: category);
    final fallbackIcon = ProviderLogos.getFallbackIcon(name, category);
    return _brandBadgeContainer(
      bgColor: const Color(0xFF1E293B),
      borderColor: brandColor,
      child: Center(
        child: Icon(fallbackIcon, color: brandColor, size: 20),
      ),
    );
  }

  Widget _brandBadgeContainer({
    required Color bgColor,
    required Color borderColor,
    required Widget child,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(size * 0.22),
        border: Border.all(color: borderColor.withOpacity(0.85), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: bgColor.withOpacity(0.35),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: EdgeInsets.all(size * 0.08),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: child,
        ),
      ),
    );
  }
}
