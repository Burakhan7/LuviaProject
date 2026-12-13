import 'dart:convert';
import 'package:firebase_auth_platform_interface/firebase_auth_platform_interface.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Uygulamayı ağ ve Firebase olmadan çalıştırmak için sahte sunucu.
class FakeBackend {
  List<Map<String, Object?>> wardrobe;
  bool offline = false;
  final requests = <http.Request>[];

  FakeBackend([List<Map<String, Object?>>? items])
    : wardrobe = items ?? sampleWardrobe();

  http.Client client() => MockClient((request) async {
    requests.add(request);
    if (offline) throw http.ClientException('offline');

    final path = request.url.path;
    Object? body = {};
    if (path.startsWith('/data/2.5/weather')) {
      body = {
        'main': {'temp': 14.2},
        'name': 'İstanbul',
      };
    } else if (path.startsWith('/data/2.5/forecast')) {
      body = _forecast();
    } else if (path == '/outfits/evaluate') {
      body = {
        'score': 84,
        'comments': [
          'Navy ve Beige — analog renkler, yumuşak ve uyumlu',
          'Tüm parçalar düz — temiz ve güvenli',
        ],
      };
    } else if (path.endsWith('/daily')) {
      body = {'outfit': _outfit()};
    } else if (path.startsWith('/outfits/')) {
      body = {
        'outfits': [_outfit(), _outfit()],
        'missingMessage': null,
      };
    } else if (request.method == 'GET' && path.startsWith('/wardrobe/items/')) {
      body = wardrobe;
    }
    return http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });

  Map<String, Object?> _outfit() => {
    'score': 0.87,
    'items': wardrobe
        .where(
          (i) => {
            'Sweater',
            'Jeans',
            'Coat',
            'Boots',
            'Bag',
          }.contains(i['category']),
        )
        .toList(),
    'reasons': [
      'Nötr zemin üzerine tek aksan renk — dengeli ve modern',
      'Navy ön planda, dengeli',
    ],
  };

  Map<String, Object?> _forecast() {
    final now = DateTime.now();
    final noon = DateTime(now.year, now.month, now.day, 9);
    const temps = [9, 13, 15, 12, 10];
    return {
      'city': {'name': 'İstanbul'},
      'list': [
        for (var i = 0; i < temps.length; i++)
          {
            'dt':
                noon.add(Duration(hours: 3 * i)).millisecondsSinceEpoch ~/ 1000,
            'main': {'temp': temps[i]},
            'weather': [
              {'main': i == 2 ? 'Rain' : 'Clouds'},
            ],
            'pop': i == 2 ? 0.6 : 0.1,
          },
      ],
    };
  }
}

Map<String, Object?> item(
  String category,
  String color, {
  String kind = 'Clothing',
  bool available = true,
}) => {
  'id': '$category-$color',
  'category': category,
  'color': color,
  'kind': kind,
  'season': 'MidSeason',
  'isAvailable': available,
  'processedImageUrl': 'https://example.test/$category-$color.png',
};

List<Map<String, Object?>> sampleWardrobe() => [
  item('Sweater', 'Navy'),
  item('Jeans', 'Blue'),
  item('Coat', 'Beige'),
  item('Boots', 'Brown', kind: 'Shoes'),
  item('TShirt', 'White'),
  item('Bag', 'Burgundy', kind: 'Accessory'),
  item('Dress', 'Green'),
  item('Shirt', 'Pink', available: false),
  item('Pants', 'Black'),
  item('Sneakers', 'White', kind: 'Shoes'),
  item('Necklace', 'Yellow', kind: 'Jewelry'),
];

/// Her testten önce çağrılır.
Future<void> setUpFakes({bool guest = false}) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({'gallery_tutorial_done': true});

  const geolocator = MethodChannel('flutter.baseflow.com/geolocator');
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(geolocator, (call) async {
        return switch (call.method) {
          'isLocationServiceEnabled' => true,
          'checkPermission' => 2, // uygulama kullanılırken
          'getLastKnownPosition' => {
            'latitude': 41.0,
            'longitude': 29.0,
            'timestamp': 0,
          },
          _ => null,
        };
      });

  setupFirebaseCoreMocks();
  if (Firebase.apps.isEmpty) await Firebase.initializeApp();
  final auth = _auth ??= _FakeAuth();
  FirebaseAuthPlatform.instance = auth;
  auth.user = _FakeUser(auth, guest: guest);
}

// FirebaseAuth.instance ilk platformu önbelleğe alır, aynı nesne kullanılmalı
_FakeAuth? _auth;

class _FakeAuth extends FirebaseAuthPlatform {
  UserPlatform? user;

  @override
  FirebaseAuthPlatform delegateFor({required FirebaseApp app}) => this;

  @override
  FirebaseAuthPlatform setInitialValues({
    InternalUserDetails? currentUser,
    String? languageCode,
  }) => this;

  @override
  UserPlatform? get currentUser => user;

  @override
  Stream<UserPlatform?> authStateChanges() => Stream.value(user);

  @override
  Future<UserCredentialPlatform> signInWithEmailAndPassword(
    String email,
    String password,
  ) async => throw FirebaseAuthException(code: 'invalid-credential');
}

class _FakeMultiFactor extends MultiFactorPlatform {
  _FakeMultiFactor(super.auth);
}

class _FakeUser extends UserPlatform {
  _FakeUser(FirebaseAuthPlatform auth, {required bool guest})
    : super(
        auth,
        _FakeMultiFactor(auth),
        InternalUserDetails(
          userInfo: InternalUserInfo(
            uid: guest ? 'guest' : 'user',
            email: guest ? null : 'deneme@example.com',
            isAnonymous: guest,
            isEmailVerified: !guest,
          ),
          providerData: const [],
        ),
      );
}
