import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pigeon/src/services/ai_byok_service.dart';
import 'package:pigeon/src/services/e2e_encryption_service.dart';
import 'package:pigeon/src/theme/pigeon_colors.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  group('PIGEON 2.0 Architectural Suite Tests', () {
    test('Zero-Cost BYOK Cognitive Intent Detection', () {
      final service = AIByokService.instance;

      // Analytical triggers
      expect(service.detectCognitiveHemisphere('Can you debug this Flutter function?'), 'analytical');
      expect(service.detectCognitiveHemisphere('What is the Big O time complexity?'), 'analytical');
      expect(service.detectCognitiveHemisphere('Check Firestore query index'), 'analytical');

      // Creative triggers
      expect(service.detectCognitiveHemisphere('Tell me an inspiring story about space'), 'creative');
      expect(service.detectCognitiveHemisphere('Hello Jarvis, how are you today?'), 'creative');
    });

    test('Zero-Cost BYOK Offline Intelligence Mode', () async {
      final service = AIByokService.instance;
      final result = await service.complete(prompt: 'Hello Jarvis');

      expect(result.text, isNotEmpty);
      expect(result.provider, contains('Offline'));
      expect(result.isSimulated, isTrue);
    });

    test('Ghostwriter Tone Transformer Heuristics', () async {
      final service = AIByokService.instance;

      final execResult = await service.transformTone(
        text: 'send me the file',
        targetTone: 'executive',
      );
      expect(execResult, contains('Action required'));

      final cyberResult = await service.transformTone(
        text: 'system operational',
        targetTone: 'cyberpunk',
      );
      expect(cyberResult, contains('SYNAPSE_LINK'));

      final casualResult = await service.transformTone(
        text: 'see you soon',
        targetTone: 'casual',
      );
      expect(casualResult, contains('Hey!'));
    });

    test('Brand Color Palette Consistency', () {
      // PIGEON Core Tahoe Palette
      expect(PigeonColors.lightPrimaryBlue.toARGB32(), 0xFF2979FF);
      expect(PigeonColors.lightAccentPink.toARGB32(), 0xFFE91E8C);
      expect(PigeonColors.lightViolet.toARGB32(), 0xFF7B2FFF);

      // JARVIS Multiverse Palette
      expect(PigeonColors.lightAiCyan.toARGB32(), 0xFF00C4EE);
      expect(PigeonColors.darkBgBase.toARGB32(), 0xFF0A0E1F);
    });

    test('Zero-Cost End-to-End Encryption (E2EE) AES-256 Engine', () {
      final e2e = PigeonE2EService.instance;
      final key = e2e.deriveDirectChatKey('user_alice', 'user_bob');

      const plainText = 'Top secret neural blueprint for PIGEON 2.0';
      final cipherText = e2e.encrypt(plainText: plainText, key: key);

      expect(cipherText, isNot(equals(plainText)));
      expect(cipherText.startsWith('E2E::'), isTrue);
      expect(e2e.isEncrypted(cipherText), isTrue);

      final decrypted = e2e.decrypt(cipherText: cipherText, key: key);
      expect(decrypted, equals(plainText));
    });

    test('Zero-Cost BYOK Provider Switching and Key Configuration', () async {
      final service = AIByokService.instance;
      await service.init();

      expect(service.activeProvider, 'gemini');

      await service.setProvider('openai');
      expect(service.activeProvider, 'openai');

      await service.setOpenAiKey('sk-test-openai-key');
      expect(service.openAiApiKey, 'sk-test-openai-key');
      expect(service.hasActiveKey, isTrue);

      await service.setOpenAiKey(null);
      expect(service.openAiApiKey, isNull);
      expect(service.hasActiveKey, isFalse);

      // Restore to gemini
      await service.setProvider('gemini');
      expect(service.activeProvider, 'gemini');
    });
  });
}
