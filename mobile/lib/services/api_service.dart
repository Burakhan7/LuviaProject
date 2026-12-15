import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import '../models/wardrobe_item.dart';
import '../models/outfit.dart';

class ApiService {
  static const String baseUrl =
      'https://api.luviaapp.uk'; // kendi ayarın (emülatör/cihaz) https://api.luviaapp.uk http://192.168.1.37:5058

  // Giriş yapmış kullanıcının UID'si (sabit 'burak' yerine)
  String get _userId => FirebaseAuth.instance.currentUser?.uid ?? '';

  // Her istekte Firebase ID token gönderilir; backend kimliği buradan doğrular.
  // getIdToken süresi dolmuşsa kendisi yeniler.
  Future<Map<String, String>> _headers({bool json = false}) async {
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    return {
      if (token != null) 'Authorization': 'Bearer $token',
      if (json) 'Content-Type': 'application/json',
    };
  }

  Future<List<WardrobeItem>> getWardrobe() async {
    final response = await http.get(
      Uri.parse('$baseUrl/wardrobe/items/$_userId'),
      headers: await _headers(),
    );
    if (response.statusCode != 200) {
      throw Exception('Gardırop yüklenemedi: ${response.statusCode}');
    }
    final List<dynamic> data = jsonDecode(response.body);
    return data.map((json) => WardrobeItem.fromJson(json)).toList();
  }

  Future<void> addItem(String imageUrl) async {
    final response = await http.post(
      Uri.parse('$baseUrl/wardrobe/items'),
      headers: await _headers(json: true),
      body: jsonEncode({'userId': _userId, 'originalImageUrl': imageUrl}),
    );
    if (response.statusCode != 200) {
      throw Exception(
        'Parça eklenemedi: ${response.statusCode} ${response.body}',
      );
    }
  }

  Future<void> addFullbody(String imageUrl) async {
    final response = await http.post(
      Uri.parse('$baseUrl/wardrobe/items/fullbody'),
      headers: await _headers(json: true),
      body: jsonEncode({'userId': _userId, 'originalImageUrl': imageUrl}),
    );
    if (response.statusCode != 200) {
      throw Exception(
        'Kombin eklenemedi: ${response.statusCode} ${response.body}',
      );
    }
  }

  Future<OutfitResult> getOutfits(
    String season,
    String formality, {
    String? preferredColor, // isteğe bağlı
    String? preferredStyle, // isteğe bağlı
    int offset = 0, // sonraki 5 için
    double? minTemp, // çıkış-sonrası en düşük sıcaklık
    double? maxTemp, // çıkış-sonrası en yüksek sıcaklık
    String? condition,
  }) async {
    // Query parametrelerini oluştur
    final params = <String, String>{
      'season': season,
      'formality': formality,
      'offset': offset.toString(),
    };
    if (preferredColor != null) params['preferredColor'] = preferredColor;
    if (preferredStyle != null) params['preferredStyle'] = preferredStyle;
    if (minTemp != null) params['minTemp'] = minTemp.toStringAsFixed(1);
    if (maxTemp != null) params['maxTemp'] = maxTemp.toStringAsFixed(1);
    if (condition != null) params['condition'] = condition;

    final uri = Uri.parse(
      '$baseUrl/outfits/$_userId',
    ).replace(queryParameters: params);
    final response = await http.get(uri, headers: await _headers());

    if (response.statusCode != 200) {
      throw Exception('Kombin önerisi alınamadı: ${response.statusCode}');
    }

    final Map<String, dynamic> data = jsonDecode(response.body);

    // Eksik mesajı varsa
    final missingMessage = data['missingMessage'] as String?;

    // Kombinleri parse et
    final List<dynamic> outfitsJson = data['outfits'] ?? [];
    final outfits = outfitsJson.map((json) => Outfit.fromJson(json)).toList();

    return OutfitResult(outfits: outfits, missingMessage: missingMessage);
  }

  Future<void> deleteItem(String id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/wardrobe/items/$id'),
      headers: await _headers(),
    );
    if (response.statusCode != 200) {
      throw Exception('Silinemedi: ${response.statusCode}');
    }
  }

  Future<void> setAvailability(String id, bool isAvailable) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/wardrobe/items/$id/availability'),
      headers: await _headers(json: true),
      body: jsonEncode({'isAvailable': isAvailable}),
    );
    if (response.statusCode != 200) {
      throw Exception('Güncellenemedi: ${response.statusCode}');
    }
  }

  Future<void> correctItem(
    String id,
    String category,
    String color,
    String season,
  ) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/wardrobe/items/$id/correct'),
      headers: await _headers(json: true),
      body: jsonEncode({
        'category': category,
        'color': color,
        'season': season,
      }),
    );
    if (response.statusCode != 200)
      throw Exception('Düzeltilemedi: ${response.statusCode}');
  }

  // Günün kombini — tek öneri, determinist
  Future<Outfit?> getDailyOutfit(
    String season,
    String formality, {
    double? minTemp,
    double? maxTemp,
    String? condition, // ← YENİ
  }) async {
    final params = <String, String>{'season': season, 'formality': formality};
    if (minTemp != null) params['minTemp'] = minTemp.toStringAsFixed(1);
    if (maxTemp != null) params['maxTemp'] = maxTemp.toStringAsFixed(1);
    if (condition != null) params['condition'] = condition; // ← YENİ

    final uri = Uri.parse(
      '$baseUrl/outfits/$_userId/daily',
    ).replace(queryParameters: params);
    final response = await http.get(uri, headers: await _headers());

    if (response.statusCode != 200) {
      throw Exception('Günün kombini alınamadı: ${response.statusCode}');
    }

    final Map<String, dynamic> data = jsonDecode(response.body);
    final outfitJson = data['outfit'];
    if (outfitJson == null) return null;

    return Outfit.fromJson(outfitJson);
  }

  // Hesap verilerini sil (kullanıcının tüm kıyafetleri)
  Future<void> deleteAccountData() async {
    final response = await http.delete(
      Uri.parse('$baseUrl/users/$_userId'),
      headers: await _headers(),
    );
    if (response.statusCode != 200) {
      throw Exception('Hesap verileri silinemedi: ${response.statusCode}');
    }
  }

  // Manuel kombin değerlendirme — seçilen parçaları backend'e gönderir, skor + yorum alır
  Future<({int score, List<String> comments})> evaluateOutfit(
    List<String> itemIds,
    String season,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/outfits/evaluate'),
      headers: await _headers(json: true),
      body: jsonEncode({
        'userId': _userId,
        'itemIds': itemIds,
        'season': season,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Değerlendirme yapılamadı: ${response.statusCode} ${response.body}',
      );
    }

    final Map<String, dynamic> data = jsonDecode(response.body);
    final score = data['score'] as int;
    final comments = (data['comments'] as List<dynamic>)
        .map((c) => c.toString())
        .toList();

    return (score: score, comments: comments);
  }
}
