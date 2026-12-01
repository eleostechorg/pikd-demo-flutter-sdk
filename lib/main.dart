import 'package:flutter/material.dart';
import 'package:pikd_flutter_magnum_experience/pikd_flutter_magnum_experience.dart';
import 'package:pikd_flutter_qr/pikd_flutter_qr.dart';


/// Local values are supplied with `--dart-define-from-file`. The demo does not
/// contain a fallback tenant or fabricated data, so an incomplete setup is
/// always visible instead of looking like a working PIKD integration.
const _baseUrl = String.fromEnvironment('PIKD_BASE');
const _sdkKey = String.fromEnvironment('PIKD_SDK_KEY');
const _userRef = String.fromEnvironment('PIKD_USER');
// `PIKD_LANGUAGE_REF` and `PIKD_UI_LOCALE` can choose the initial dropdown
// value for existing local setups. The launch screen always lets a tester
// select Russian, Kazakh, or English without rebuilding the demo.
const _legacyLanguageRef = String.fromEnvironment('PIKD_LANGUAGE_REF');
const _uiLocaleValue = String.fromEnvironment(
  'PIKD_UI_LOCALE',
  defaultValue: _legacyLanguageRef,
);
final _initialUiLocale =
    PikdLocale.tryParse(_uiLocaleValue) ?? PikdLocale.russian;
const _collectRadiusMetersValue = String.fromEnvironment(
  'PIKD_DEMO_COLLECT_RADIUS_M',
);
final _collectRadiusMeters = double.tryParse(_collectRadiusMetersValue) ?? 5;

/// Opt in to the AR screen's QR scan button (`"PIKD_QR_SCAN": true` in the local config). Off by default,
/// exactly as for a partner: nothing about AR changes unless the host turns it on.
const _qrScan = bool.fromEnvironment('PIKD_QR_SCAN');
// Unset = automatic (the map tab follows the active challenge); "true" / "false" forces it.
const _showMapTabDefine = String.fromEnvironment('PIKD_SHOW_MAP_TAB');
const bool? _showMapTab = _showMapTabDefine == 'true'
    ? true
    : _showMapTabDefine == 'false'
        ? false
        : null;

/// Opt in to poster recognition inside the AR screen (`"PIKD_MARKER_SCAN": true` in the local config).
/// Off by default, and independent of [_qrScan]: needs no scanner package.
const _markerScan = bool.fromEnvironment('PIKD_MARKER_SCAN');

/// Magnum's published palette. Cera Pro is commercially licensed and is not
/// redistributed here, so this demo uses the SDK's bundled OFL-licensed
/// Manrope fallback. A host that licenses Cera Pro can replace the family name
/// with `PikdTypography.poppins.withFontFamily('Cera Pro')`.
final _magnumTheme = PikdTheme.pikdDefault().copyWith(
  colors: PikdColors.dark.copyWith(
    primary: const Color(0xFFF50F64),
    onPrimary: const Color(0xFFFFFFFF),
    activeAccent: const Color(0xFFFA91AF),
    primaryGradient: const [Color(0xFFF50F64), Color(0xFFD1004F)],
    surfaceBrand: const Color(0xFFFA91AF),
    onSurfaceBrand: const Color(0xFF2D2F32),
    background: const Color(0xFF0F0F10),
    surface: const Color(0xFF1A1B1D),
    surfaceVariant: const Color(0xFF2D2F32),
    glass: const Color(0x802D2F32),
    navAccent: const Color(0xFF2D2F32),
    mapSurface: const Color(0xCCFFFFFF),
    onMapSurface: const Color(0xFF2D2F32),
    textSecondary: const Color(0xFF999999),
    textMuted: const Color(0xFF6E6E6E),
    onSurfaceInverse: const Color(0xFF2D2F32),
    border: const Color(0xFF2D2F32),
    success: const Color(0xFF00C387),
    warning: const Color(0xFFFF8200),
    error: const Color(0xFFF9423A),
    info: const Color(0xFF59CBE8),
    rank1: const Color(0xFFFA91AF),
    rank2: const Color(0xFFF9C0CE),
    rank3: const Color(0xFFECECEC),
  ),
  typography: PikdTypography.poppins.withFontFamily('Manrope'),
  brandName: 'Magnum',
);

/// Copy owned by this host-app demo. The PIKD and Magnum brand names remain
/// unchanged; the surrounding launch UI follows the locale passed to the PIKD
/// experience.
class _DemoStrings {
  const _DemoStrings({
    required this.appTitle,
    required this.discoverNearby,
    required this.experienceDescription,
    required this.openPikd,
    required this.configurationRequired,
    required this.configurationDescription,
    required this.experienceUnavailable,
    required this.singleActiveChallengeRequired,
    required this.tryAgainLater,
    required this.unsupportedContentLanguage,
    required this.close,
    required this.language,
  });

  final String appTitle;
  final String discoverNearby;
  final String experienceDescription;
  final String openPikd;
  final String configurationRequired;
  final String configurationDescription;
  final String experienceUnavailable;
  final String singleActiveChallengeRequired;
  final String tryAgainLater;
  final String unsupportedContentLanguage;
  final String close;
  final String language;

  static _DemoStrings forLocale(PikdLocale locale) => switch (locale) {
    PikdLocale.russian => const _DemoStrings(
      appTitle: 'Демонстрация Flutter-опыта PIKD',
      discoverNearby: 'Откройте коллекционные предметы рядом с вами',
      experienceDescription:
          'Откройте полный опыт PIKD: Исследование, механика, сбор в AR, рейтинг и мои коллекции.',
      openPikd: 'Открыть PIKD',
      configurationRequired: 'Требуется настройка',
      configurationDescription:
          'Скопируйте config/pikd.example.json в config/pikd.local.json и укажите:',
      experienceUnavailable: 'Опыт PIKD недоступен',
      singleActiveChallengeRequired:
          'PIKD можно открыть, когда для арендатора активен ровно один челлендж. Обратитесь в PIKD.',
      tryAgainLater: 'PIKD сейчас не удаётся открыть. Повторите попытку позже.',
      unsupportedContentLanguage:
          'Контент Magnum недоступен на английском. Выберите русский или казахский.',
      close: 'Закрыть',
      language: 'Язык',
    ),
    PikdLocale.kazakh => const _DemoStrings(
      appTitle: 'Демо Flutter тәжірибесі PIKD',
      discoverNearby: 'Жақын маңдағы коллекциялық заттарды табыңыз',
      experienceDescription:
          'PIKD-тің толық тәжірибесін ашыңыз: зерттеу, механика, AR арқылы жинау, рейтинг және менің коллекцияларым.',
      openPikd: 'PIKD ашу',
      configurationRequired: 'Конфигурация қажет',
      configurationDescription:
          'config/pikd.example.json файлын config/pikd.local.json ретінде көшіріп, мыналарды толтырыңыз:',
      experienceUnavailable: 'PIKD тәжірибесі қолжетімсіз',
      singleActiveChallengeRequired:
          'PIKD қызметін жалға алушы үшін дәл бір белсенді челлендж болғанда ашуға болады. PIKD компаниясына хабарласыңыз.',
      tryAgainLater: 'PIKD қазір ашылмады. Кейінірек қайталап көріңіз.',
      unsupportedContentLanguage:
          'Magnum мазмұны ағылшын тілінде қолжетімсіз. Орыс немесе қазақ тілін таңдаңыз.',
      close: 'Жабу',
      language: 'Тіл',
    ),
    _ => const _DemoStrings(
      appTitle: 'PIKD Flutter experience demo',
      discoverNearby: 'Discover collectibles around you',
      experienceDescription:
          'Open the complete PIKD experience: Explore, Mechanics, AR Collect, leaderboard, and My Collections.',
      openPikd: 'Open PIKD',
      configurationRequired: 'Configuration required',
      configurationDescription:
          'Copy config/pikd.example.json to config/pikd.local.json and provide:',
      experienceUnavailable: 'PIKD experience unavailable',
      singleActiveChallengeRequired:
          'PIKD can open when this tenant has exactly one active challenge. Please contact PIKD.',
      tryAgainLater: 'PIKD could not open right now. Please try again later.',
      unsupportedContentLanguage:
          'Magnum content is unavailable in English. Select Russian or Kazakh.',
      close: 'Close',
      language: 'Language',
    ),
  };
}


void main() => runApp(const PikdExperienceDemoApp());

class PikdExperienceDemoApp extends StatelessWidget {
  const PikdExperienceDemoApp({super.key, this.initialLocale});

  final PikdLocale? initialLocale;

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: _DemoStrings.forLocale(initialLocale ?? _initialUiLocale).appTitle,
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true),
    home: _DemoHome(initialLocale: initialLocale ?? _initialUiLocale),
  );
}

class _DemoHome extends StatefulWidget {
  const _DemoHome({required this.initialLocale});

  final PikdLocale initialLocale;

  @override
  State<_DemoHome> createState() => _DemoHomeState();
}

class _DemoHomeState extends State<_DemoHome> {
  late PikdLocale _locale;

  @override
  void initState() {
    super.initState();
    _locale = widget.initialLocale;
  }

  List<String> get _missing => [
    if (_baseUrl.trim().isEmpty) 'PIKD_BASE',
    if (_sdkKey.trim().isEmpty) 'PIKD_SDK_KEY',
    if (_userRef.trim().isEmpty) 'PIKD_USER',
  ];

  Future<void> _open(BuildContext context, _DemoStrings strings) async {
    try {
      await PikdMagnumExperience.open(
        context,
        configuration: PikdMagnumExperienceConfiguration(
          baseUrl: _baseUrl,
          sdkKey: _sdkKey,
          userRef: _userRef,
          locale: _locale,
          contentLanguageRef: _locale.languageCode,
          collectRadiusMeters: _collectRadiusMeters,
          theme: _magnumTheme,
          showMapTab: _showMapTab,
          enableQrScan: _qrScan,
          qrScanner: _qrScan ? const PikdMobileScannerQrScanner() : null,
          enableMarkerScan: _markerScan,
        ),
      );
    } on StateError catch (error) {
      if (!context.mounted) return;
      final message = error.message.toString().contains('active challenge')
          ? strings.singleActiveChallengeRequired
          : strings.tryAgainLater;
      await _showLaunchError(context, strings, message);
    } on UnsupportedError {
      if (!context.mounted) return;
      await _showLaunchError(
        context,
        strings,
        strings.unsupportedContentLanguage,
      );
    } catch (error, stackTrace) {
      debugPrint('PIKD launch failed: $error\n$stackTrace');
      if (!context.mounted) return;
      await _showLaunchError(context, strings, strings.tryAgainLater);
    }
  }

  Future<void> _showLaunchError(
    BuildContext context,
    _DemoStrings strings,
    String message,
  ) => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(strings.experienceUnavailable),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(strings.close),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final missing = _missing;
    final strings = _DemoStrings.forLocale(_locale);
    return Scaffold(
      backgroundColor: _magnumTheme.colors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _DemoLanguageSelector(
                    locale: _locale,
                    label: strings.language,
                    onChanged: (locale) => setState(() => _locale = locale),
                  ),
                  const SizedBox(height: 16),
                  if (missing.isNotEmpty)
                    _MissingConfiguration(values: missing, strings: strings)
                  else
                    _PikdLaunchCard(
                      onOpen: () => _open(context, strings),
                      strings: strings,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DemoLanguageSelector extends StatelessWidget {
  const _DemoLanguageSelector({
    required this.locale,
    required this.label,
    required this.onChanged,
  });

  final PikdLocale locale;
  final String label;
  final ValueChanged<PikdLocale> onChanged;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: _magnumTheme.colors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: _magnumTheme.colors.border),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: DropdownButtonFormField<PikdLocale>(
        key: const Key('demo-language-selector'),
        initialValue: locale,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          border: InputBorder.none,
        ),
        items: const [
          DropdownMenuItem(
            value: PikdLocale.russian,
            child: Text('Русский'),
          ),
          DropdownMenuItem(
            value: PikdLocale.kazakh,
            child: Text('Қазақша'),
          ),
          DropdownMenuItem(
            value: PikdLocale.english,
            child: Text('English'),
          ),
        ],
        onChanged: (locale) {
          if (locale != null) onChanged(locale);
        },
      ),
    ),
  );
}

class _PikdLaunchCard extends StatefulWidget {
  const _PikdLaunchCard({required this.onOpen, required this.strings});

  final Future<void> Function() onOpen;
  final _DemoStrings strings;

  @override
  State<_PikdLaunchCard> createState() => _PikdLaunchCardState();
}

class _PikdLaunchCardState extends State<_PikdLaunchCard> {
  bool _opening = false;

  Future<void> _open() async {
    if (_opening) return;
    setState(() => _opening = true);
    try {
      await widget.onOpen();
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: _magnumTheme.colors.surface,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: _magnumTheme.colors.border),
    ),
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'magnum club',
            style: TextStyle(
              color: _magnumTheme.colors.primary,
              fontFamily: _magnumTheme.typography.fontFamily,
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            widget.strings.discoverNearby,
            style: _magnumTheme.typography.headingL.copyWith(
              color: _magnumTheme.colors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.strings.experienceDescription,
            style: _magnumTheme.typography.body.copyWith(
              color: _magnumTheme.colors.textSecondary,
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _opening ? null : _open,
              icon: _opening
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.explore_outlined),
              label: Text(widget.strings.openPikd),
              style: FilledButton.styleFrom(
                backgroundColor: _magnumTheme.colors.primary,
                foregroundColor: _magnumTheme.colors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: _magnumTheme.typography.title,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _MissingConfiguration extends StatelessWidget {
  const _MissingConfiguration({required this.values, required this.strings});

  final List<String> values;
  final _DemoStrings strings;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: _magnumTheme.colors.surface,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: _magnumTheme.colors.warning),
    ),
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.settings_outlined,
            color: _magnumTheme.colors.warning,
            size: 32,
          ),
          const SizedBox(height: 16),
          Text(
            strings.configurationRequired,
            style: _magnumTheme.typography.headingL.copyWith(
              color: _magnumTheme.colors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            strings.configurationDescription,
            style: _magnumTheme.typography.body.copyWith(
              color: _magnumTheme.colors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          for (final value in values)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '• $value',
                style: _magnumTheme.typography.body.copyWith(
                  color: _magnumTheme.colors.textPrimary,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
