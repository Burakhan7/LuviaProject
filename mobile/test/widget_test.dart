import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mobile/main.dart';
import 'package:mobile/widgets/common.dart';
import 'support/fake_backend.dart';

final _pixel = Uint8List.fromList(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
  ),
);

Future<void> _settle(WidgetTester t) async {
  // Yükleniyor göstergeleri hiç durmadığı için pumpAndSettle kullanılamaz
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _openTab(WidgetTester t, int i) async {
  await t.tap(find.byType(NavigationDestination).at(i));
  await _settle(t);
}

void _appTest(
  String name,
  FakeBackend backend,
  Future<void> Function(WidgetTester) body, {
  bool guest = false,
}) {
  testWidgets(name, (t) async {
    await setUpFakes(guest: guest);
    ItemImage.testProvider = (_) => MemoryImage(_pixel);
    addTearDown(() => ItemImage.testProvider = null);
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    t.platformDispatcher.localesTestValue = const [Locale('tr')];
    addTearDown(t.platformDispatcher.clearAllTestValues);

    await http.runWithClient(() async {
      await t.pumpWidget(const LuviaApp());
      await _settle(t);
      await body(t);
    }, backend.client);
  });
}

void main() {
  final profile = FakeBackend();
  _appTest('profil ve stüdyo sekmeye dönünce yenilenir', profile, (t) async {
    await _openTab(t, 4);
    expect(find.text('11 parça'), findsOneWidget);

    await _openTab(t, 0);
    profile.wardrobe = [item('Dress', 'Green')];
    await _openTab(t, 4);
    expect(find.text('1 parça'), findsOneWidget);

    await _openTab(t, 3);
    expect(find.bySemanticsLabel('Yeşil elbise'), findsOneWidget);
  });

  final editor = FakeBackend();
  _appTest('çanta düzenlenip kaydedilebilir', editor, (t) async {
    await _openTab(t, 1);
    await t.tap(find.text('Bordo çanta'));
    await _settle(t);
    expect(find.text('Çanta'), findsOneWidget);

    await t.tap(find.bySemanticsLabel('Siyah'));
    await t.pump();
    await t.tap(find.text('Kaydet'));
    await _settle(t);

    final patch = editor.requests.singleWhere((r) => r.method == 'PATCH');
    expect(patch.url.path, '/wardrobe/items/Bag-Burgundy/correct');
    expect(jsonDecode(patch.body), {
      'category': 'Bag',
      'color': 'Black',
      'season': 'MidSeason',
    });
  });

  final availability = FakeBackend();
  _appTest('müsaitlik düzenleme ekranından değişir', availability, (t) async {
    await _openTab(t, 1);
    await t.tap(find.text('Lacivert kazak'));
    await _settle(t);
    await t.tap(find.text('Kombinlerde kullan'));
    await t.pump();
    await t.tap(find.text('Kaydet'));
    await _settle(t);

    final patch = availability.requests.singleWhere((r) => r.method == 'PATCH');
    expect(patch.url.path, '/wardrobe/items/Sweater-Navy/availability');
    expect(jsonDecode(patch.body), {'isAvailable': false});
  });

  final deletion = FakeBackend();
  _appTest('silme onay ister', deletion, (t) async {
    bool deleted() => deletion.requests.any((r) => r.method == 'DELETE');

    await _openTab(t, 1);
    await t.longPress(find.text('Lacivert kazak'));
    await _settle(t);
    await t.tap(find.text('Vazgeç'));
    await _settle(t);
    expect(deleted(), isFalse);

    await t.longPress(find.text('Lacivert kazak'));
    await _settle(t);
    await t.tap(find.text('Sil'));
    await _settle(t);
    expect(deleted(), isTrue);
  });

  final studio = FakeBackend();
  _appTest('stüdyoda elbise değerlendirilebilir', studio, (t) async {
    await _openTab(t, 3);
    await t.tap(find.text('Elbise'));
    await _settle(t);
    await t.tap(find.text('Değerlendir'));
    await _settle(t);

    final request = studio.requests.singleWhere(
      (r) => r.url.path == '/outfits/evaluate',
    );
    expect(jsonDecode(request.body)['itemIds'], ['Dress-Green', 'Boots-Brown']);
    // Yorumlardaki İngilizce renk adları çevrilir
    expect(find.textContaining('Lacivert ve Bej'), findsOneWidget);
  });

  final outfits = FakeBackend();
  _appTest('hatadan sonra tekrar dene aynı önerileri ister', outfits, (
    t,
  ) async {
    Iterable<String?> offsets() => outfits.requests
        .where((r) => r.url.path == '/outfits/user')
        .map((r) => r.url.queryParameters['offset']);

    await _openTab(t, 2);
    outfits.offline = true;
    await t.tap(find.text('Kombin oluştur'));
    await _settle(t);
    expect(find.textContaining('Exception'), findsNothing);

    outfits.offline = false;
    await t.tap(find.text('Tekrar dene'));
    await _settle(t);
    expect(offsets(), ['0', '0']);
    expect(find.text('%87 uyum'), findsWidgets);

    await t.ensureVisible(find.text('Başka öner'));
    await t.tap(find.text('Başka öner'));
    await _settle(t);
    expect(offsets().last, '5');
  });

  _appTest('misafire çıkış yerine kayıt önerilir', FakeBackend([]), (t) async {
    await _openTab(t, 4);
    expect(find.text('Çıkış yap'), findsNothing);
    await t.tap(find.text('Kaydol veya giriş yap'));
    await _settle(t);
    expect(find.text('Hesap oluştur'), findsOneWidget);
  }, guest: true);

  _appTest('giriş hatası seçili dilde gösterilir', FakeBackend([]), (t) async {
    await _openTab(t, 4);
    await t.tap(find.text('English'));
    await _settle(t);
    await t.tap(find.text('Sign up or log in'));
    await _settle(t);
    await t.tap(find.text('Already have an account? Log in'));
    await t.pump();
    await t.enterText(find.byType(TextField).first, 'a@example.com');
    await t.enterText(find.byType(TextField).last, 'yanlis');
    await t.tap(find.text('Log in'));
    await _settle(t);
    expect(find.text('Wrong email or password.'), findsOneWidget);
  }, guest: true);

  _appTest('boş gardıropta tek ekleme butonu var', FakeBackend([]), (t) async {
    await _openTab(t, 1);
    await _settle(t);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.textContaining('Kıyafetlerini buradan ekle'), findsOneWidget);

    await t.tap(find.text('Fotoğraf ekle'), warnIfMissed: false);
    await _settle(t);
    expect(find.text('Galeri'), findsNWidgets(2));
  });

  _appTest('koyu tema seçilir ve hatırlanır', FakeBackend(), (t) async {
    Brightness theme() =>
        Theme.of(t.element(find.byType(NavigationBar))).brightness;

    await _openTab(t, 4);
    expect(theme(), Brightness.light);
    t.view.physicalSize = const Size(320, 844);
    await _settle(t);
    await t.ensureVisible(find.byTooltip('Koyu'));
    await t.tap(find.byTooltip('Koyu'));
    await _settle(t);
    expect(theme(), Brightness.dark);

    // Uygulama kapanıp yeniden açılır
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(const LuviaApp());
    await _settle(t);
    expect(theme(), Brightness.dark);
  });
}
