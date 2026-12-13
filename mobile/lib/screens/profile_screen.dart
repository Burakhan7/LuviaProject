import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../main.dart';
import '../models/wardrobe_item.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../utils/auth_errors.dart';
import '../utils/luvia_icons.dart';
import '../utils/wardrobe_labels.dart';
import '../widgets/common.dart';
import 'auth_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  final _api = ApiService();
  final _auth = AuthService();
  late Future<List<WardrobeItem>> _future;

  AppLocalizations get _t => AppLocalizations.of(context)!;

  @override
  void initState() {
    super.initState();
    _future = _api.getWardrobe()..ignore();
  }

  void refresh() {
    setState(() {
      _future = _api.getWardrobe()..ignore();
    });
  }

  Future<bool> _confirm(String title, String body, String action) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(_t.vazgec),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(foregroundColor: context.lv.danger),
            child: Text(action),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _openAuth() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const AuthScreen()));
    if (mounted) refresh();
  }

  Future<void> _signOut() async {
    final ok = await _confirm(
      _t.cikisYap,
      _t.hesabindanCikmakIstedigine,
      _t.cikisYap2,
    );
    if (ok) await _auth.signOut(); // gerisini authStateChanges halleder
  }

  Future<void> _deleteAccount() async {
    final ok = await _confirm(_t.hesabimiSil, _t.hesabinVeTum, _t.hesabimiSil);
    if (!ok || !mounted) return;

    final navigator = Navigator.of(context, rootNavigator: true);
    final messenger = ScaffoldMessenger.of(context);
    final t = _t;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    String? message;
    try {
      // Önce veriler (kullanıcı kimliği hâlâ geçerliyken), sonra hesap
      await _api.deleteAccountData();
      final error = await _auth.deleteAccount();
      message = error == null ? null : t.authError(error);
    } catch (e) {
      debugPrint('Hesap silinemedi: $e');
      message = t.deleteAccountFailed;
    }
    // Hesap silinince bu ekran kapanmış olabilir; yükleme penceresi yine kapanmalı
    navigator.pop();
    if (message != null) {
      messenger.showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 5)),
      );
    }
    if (mounted) refresh();
  }

  // ── Görünüm ──

  @override
  Widget build(BuildContext context) {
    final guest = _auth.isGuest;
    return SafeArea(
      bottom: false,
      child: FutureBuilder<List<WardrobeItem>>(
        future: _future,
        builder: (context, snap) {
          final items = snap.data;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              Text(
                guest ? _t.guestName : (_auth.currentUser?.email ?? ''),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.lv.title.copyWith(fontSize: guest ? 28 : 22),
              ),
              if (items != null)
                Text(_t.pieceCount(items.length), style: context.lv.secondary),
              if (guest) ...[
                const SizedBox(height: 16),
                Panel(
                  color: context.lv.rose,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_t.guestMode, style: context.lv.body),
                      const SizedBox(height: 14),
                      FilledButton(
                        onPressed: _openAuth,
                        child: Text(_t.kaydolVeyaGiris),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 28),
              if (snap.hasError)
                StateMessage.error(context, refresh)
              else if (items == null)
                const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                ..._wardrobe(items),
              const SizedBox(height: 28),
              const Divider(),
              const SizedBox(height: 16),
              _appearanceRow(),
              _languageRow(),
              const SizedBox(height: 8),
              // Misafir çıkış yaparsa kıyafetlerine bir daha ulaşamaz
              if (!guest)
                _actionRow(
                  LuviaIcons.signOut,
                  _t.cikisYap2,
                  context.lv.ink,
                  _signOut,
                ),
              _actionRow(
                LuviaIcons.trash,
                _t.hesabimiSil,
                context.lv.danger,
                _deleteAccount,
              ),
              const SizedBox(height: 16),
              Text(
                _t.luviaV,
                style: context.lv.secondary.copyWith(fontSize: 12),
              ),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _wardrobe(List<WardrobeItem> items) => [
    Text(_t.gardirobun, style: context.lv.section),
    const SizedBox(height: 4),
    Text(_advice(items), style: context.lv.secondary),
    if (items.isNotEmpty) ...[
      const SizedBox(height: 16),
      _groupCounts(items),
      const SizedBox(height: 28),
      Text(_t.renkPaletin, style: context.lv.section),
      const SizedBox(height: 12),
      _colorBar(items),
    ],
  ];

  /// Hangi bölümün dolu, hangisinin eksik olduğu çubuklardan okunur.
  Widget _groupCounts(List<WardrobeItem> items) {
    final counts = {
      for (final g in ItemGroup.values) g: items.inGroup(g).length,
    };
    final max = counts.values.reduce((a, b) => a > b ? a : b);
    return Column(
      spacing: 10,
      children: [
        for (final e in counts.entries)
          Row(
            children: [
              Icon(e.key.icon, size: 22, color: context.lv.inkSoft),
              const SizedBox(width: 10),
              SizedBox(
                width: MediaQuery.textScalerOf(context).scale(84),
                child: Text(_t.groupLabel(e.key), style: context.lv.label),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: max == 0 ? 0 : e.value / max,
                    child: Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: context.lv.primary,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: MediaQuery.textScalerOf(context).scale(32),
                child: Text(
                  '${e.value}',
                  textAlign: TextAlign.right,
                  style: context.lv.label,
                ),
              ),
            ],
          ),
      ],
    );
  }

  /// Gardıroptaki renklerin gerçek oranı, tek şeritte.
  Widget _colorBar(List<WardrobeItem> items) {
    final counts = <String, int>{};
    for (final i in items) {
      counts[i.color] = (counts[i.color] ?? 0) + 1;
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 44,
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.lv.ink.withValues(alpha: 0.15)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in sorted)
                  Expanded(
                    flex: e.value,
                    child: ColoredBox(
                      color: itemColors[e.key] ?? context.lv.line,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          children: [
            for (final e in sorted.take(6))
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  ColorDot(itemColors[e.key] ?? context.lv.line, size: 12),
                  Text(
                    '${_t.colorLabel(e.key)} ${e.value}',
                    style: context.lv.label,
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  String _advice(List<WardrobeItem> items) {
    if (items.isEmpty) return _t.adviceEmpty;
    final upper = items.inGroup(ItemGroup.upper).length;
    final lower = items.inGroup(ItemGroup.lower).length;
    if (upper == 0) return _t.adviceNoUpper;
    if (lower == 0) return _t.adviceNoLower;
    if (items.inGroup(ItemGroup.shoes).isEmpty) return _t.adviceNoShoes;
    if (upper < lower * 2) return _t.adviceMoreUpper;
    return _t.adviceBalanced;
  }

  Widget _appearanceRow() {
    final current = LuviaApp.themeModeOf(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(LuviaIcons.palette, color: context.lv.ink, size: 24),
      title: Text(_t.appearance, style: context.lv.body),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (mode, icon, label) in [
            (ThemeMode.system, LuviaIcons.device, _t.themeSystem),
            (ThemeMode.light, LuviaIcons.sun, _t.themeLight),
            (ThemeMode.dark, LuviaIcons.moon, _t.themeDark),
          ])
            IconButton(
              tooltip: label,
              isSelected: mode == current,
              onPressed: () => LuviaApp.setThemeMode(context, mode),
              style: IconButton.styleFrom(
                backgroundColor: mode == current ? context.lv.ink : null,
                foregroundColor: mode == current
                    ? context.lv.onInk
                    : context.lv.inkSoft,
              ),
              icon: Icon(icon, size: 22),
            ),
        ],
      ),
    );
  }

  Widget _languageRow() {
    final current = Localizations.localeOf(context).languageCode;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(LuviaIcons.globe, color: context.lv.ink, size: 24),
      title: Text(_t.dilLanguage, style: context.lv.body),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          for (final (code, name) in const [
            ('tr', 'Türkçe'),
            ('en', 'English'),
          ])
            ChoicePill(
              label: name,
              selected: code == current,
              onTap: () => LuviaApp.setLocale(context, Locale(code)),
            ),
        ],
      ),
    );
  }

  Widget _actionRow(
    IconData icon,
    String label,
    Color color,
    VoidCallback onTap,
  ) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon, color: color, size: 24),
    title: Text(label, style: context.lv.body.copyWith(color: color)),
    onTap: onTap,
  );
}
