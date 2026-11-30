import 'package:material_ui/material_ui.dart';
import 'main.dart';
import 'services/app_settings_service.dart';
import 'services/database_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  DatabaseService.instance.seedPreviewDataIfEmpty();
  await AppSettingsService.instance.init();
  runApp(const IosScreenPreviewShell());
}

class _IosDeviceSpec {
  final String name;
  final Size logicalSize;
  final double topInset;
  final double bottomInset;
  final double screenRadius;
  final bool hasDynamicIsland;

  const _IosDeviceSpec({
    required this.name,
    required this.logicalSize,
    required this.topInset,
    required this.bottomInset,
    required this.screenRadius,
    required this.hasDynamicIsland,
  });
}

const List<_IosDeviceSpec> _iosDevices = [
  _IosDeviceSpec(
    name: 'iPhone 16 Pro (393×852)',
    logicalSize: Size(393, 852),
    topInset: 59,
    bottomInset: 34,
    screenRadius: 48,
    hasDynamicIsland: true,
  ),
  _IosDeviceSpec(
    name: 'iPhone 16 Pro Max (440×956)',
    logicalSize: Size(440, 956),
    topInset: 62,
    bottomInset: 34,
    screenRadius: 52,
    hasDynamicIsland: true,
  ),
  _IosDeviceSpec(
    name: 'iPhone SE (375×667)',
    logicalSize: Size(375, 667),
    topInset: 20,
    bottomInset: 0,
    screenRadius: 8,
    hasDynamicIsland: false,
  ),
];

class IosScreenPreviewShell extends StatefulWidget {
  const IosScreenPreviewShell({super.key});

  @override
  State<IosScreenPreviewShell> createState() => _IosScreenPreviewShellState();
}

class _IosScreenPreviewShellState extends State<IosScreenPreviewShell> {
  int _selectedIndex = 0;
  int _resetCounter = 0;

  @override
  Widget build(BuildContext context) {
    final device = _iosDevices[_selectedIndex];

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'iOS Screen Preview - Rice Weight Manager',
      theme: ThemeData.dark(useMaterial3: true),
      home: Scaffold(
        backgroundColor: const Color(0xFF0F1419),
        body: Column(
          children: [
            // Preview control bar (outside the iPhone frame)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: const BoxDecoration(
                color: Color(0xFF171E26),
                border: Border(bottom: BorderSide(color: Color(0xFF26323E))),
              ),
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.phone_iphone, color: Color(0xFF81C784), size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'iOS Manual Testing Preview',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1B5E20).withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFF4CAF50).withValues(alpha: 0.5)),
                        ),
                        child: const Text(
                          'TargetPlatform.iOS',
                          style: TextStyle(fontSize: 11, color: Color(0xFFA5D6A7)),
                        ),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (int i = 0; i < _iosDevices.length; i++)
                        ChoiceChip(
                          label: Text(
                            _iosDevices[i].name,
                            style: const TextStyle(fontSize: 12),
                          ),
                          selected: _selectedIndex == i,
                          selectedColor: const Color(0xFF1B5E20),
                          onSelected: (_) => setState(() => _selectedIndex = i),
                        ),
                      OutlinedButton.icon(
                        onPressed: () {
                          DatabaseService.instance.seedPreviewDataIfEmpty(reset: true);
                          setState(() => _resetCounter++);
                        },
                        icon: const Icon(Icons.refresh, size: 16),
                        label: const Text('Reset Demo Data', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Centered scalable iPhone device frame
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: _IphoneBezel(
                      device: device,
                      child: ListenableBuilder(
                        listenable: AppSettingsService.instance,
                        builder: (context, _) {
                          final isDark = AppSettingsService.instance.themeMode == ThemeMode.dark;
                          return MediaQuery(
                            data: MediaQueryData(
                              size: device.logicalSize,
                              devicePixelRatio: 3.0,
                              padding: EdgeInsets.only(
                                top: device.topInset,
                                bottom: device.bottomInset,
                              ),
                              viewPadding: EdgeInsets.only(
                                top: device.topInset,
                                bottom: device.bottomInset,
                              ),
                            ),
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: RiceWeightManagerApp(
                                    key: ValueKey(_resetCounter),
                                    platformOverride: TargetPlatform.iOS,
                                  ),
                                ),
                                // iOS Status bar overlay
                                Positioned(
                                  top: 0,
                                  left: 0,
                                  right: 0,
                                  height: device.topInset,
                                  child: IgnorePointer(
                                    child: _IosStatusBar(
                                      isDark: isDark,
                                      hasDynamicIsland: device.hasDynamicIsland,
                                    ),
                                  ),
                                ),
                                // Home indicator bar for Face ID iPhones
                                if (device.bottomInset > 0)
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    bottom: 8,
                                    child: IgnorePointer(
                                      child: Center(
                                        child: Container(
                                          width: 134,
                                          height: 5,
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? Colors.white.withValues(alpha: 0.65)
                                                : Colors.black.withValues(alpha: 0.75),
                                            borderRadius: BorderRadius.circular(3),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IphoneBezel extends StatelessWidget {
  final _IosDeviceSpec device;
  final Widget child;

  const _IphoneBezel({required this.device, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(device.screenRadius + 14),
        border: Border.all(color: const Color(0xFF48484A), width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.65),
            blurRadius: 36,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(device.screenRadius),
        child: SizedBox(
          width: device.logicalSize.width,
          height: device.logicalSize.height,
          child: child,
        ),
      ),
    );
  }
}

class _IosStatusBar extends StatelessWidget {
  final bool isDark;
  final bool hasDynamicIsland;

  const _IosStatusBar({
    required this.isDark,
    required this.hasDynamicIsland,
  });

  @override
  Widget build(BuildContext context) {
    final fg = isDark ? Colors.white : Colors.black;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hasDynamicIsland ? 26 : 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '9:41',
            style: TextStyle(
              color: fg,
              fontSize: hasDynamicIsland ? 14 : 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (hasDynamicIsland)
            Container(
              width: 120,
              height: 32,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.signal_cellular_alt, size: 14, color: fg),
              const SizedBox(width: 4),
              Icon(Icons.wifi, size: 14, color: fg),
              const SizedBox(width: 4),
              Icon(Icons.battery_full, size: 16, color: fg),
            ],
          ),
        ],
      ),
    );
  }
}
