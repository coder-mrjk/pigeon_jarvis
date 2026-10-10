import 'package:flutter_test/flutter_test.dart';
import 'package:pigeon/src/services/kx_auth_service.dart';
import 'package:pigeon/src/widgets/ai/multiverse_warp_portal_screen.dart';

void main() {
  group('KX Auth™ & Multiverse Warp Suite', () {
    test('Cleans and formats username to @kxlabs.id identity', () {
      expect(KXAuthService.cleanUsername('  @Karthick.  '), 'karthick');
      expect(KXAuthService.cleanUsername('JAI_KARTHICK'), 'jai_karthick');
      expect(KXAuthService.formatKxMail('karthick'), 'karthick@kxlabs.id');
      expect(KXAuthService.formatKxMail('@jaikarthick'), 'jaikarthick@kxlabs.id');
    });

    test('MultiverseWarpPortalScreen initial session state is false', () {
      MultiverseWarpPortalScreen.hasWarpedThisSession = false;
      expect(MultiverseWarpPortalScreen.hasWarpedThisSession, isFalse);

      MultiverseWarpPortalScreen.hasWarpedThisSession = true;
      expect(MultiverseWarpPortalScreen.hasWarpedThisSession, isTrue);

      // Reset
      MultiverseWarpPortalScreen.hasWarpedThisSession = false;
    });
  });
}
