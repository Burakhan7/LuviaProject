import 'package:flutter/widgets.dart';

/// Uygulamadaki ikonlar: Phosphor (phosphoricons.com, MIT lisansı).
/// Yeni ikon eklemek için sitedeki unicode değerini kullan.
abstract final class LuviaIcons {
  static const _regular = 'Phosphor';
  static const _fill = 'PhosphorFill';

  static const home = IconData(0xe2c6, fontFamily: _regular);
  static const hanger = IconData(0xe7fe, fontFamily: _regular);
  static const shirt = IconData(0xe670, fontFamily: _regular);
  static const studio = IconData(0xe5b8, fontFamily: _regular);
  static const user = IconData(0xe4c2, fontFamily: _regular);
  static const pants = IconData(0xec88, fontFamily: _regular);
  static const dress = IconData(0xea7e, fontFamily: _regular);
  static const sneaker = IconData(0xe80c, fontFamily: _regular);
  static const bag = IconData(0xe29c, fontFamily: _regular);
  static const gem = IconData(0xe42c, fontFamily: _regular);
  static const plus = IconData(0xe3d4, fontFamily: _regular);
  static const close = IconData(0xe4f6, fontFamily: _regular);
  static const cameraPlus = IconData(0xec58, fontFamily: _regular);
  static const camera = IconData(0xe10e, fontFamily: _regular);
  static const images = IconData(0xe836, fontFamily: _regular);
  static const trash = IconData(0xe4a6, fontFamily: _regular);
  static const signOut = IconData(0xe42a, fontFamily: _regular);
  static const eye = IconData(0xe220, fontFamily: _regular);
  static const eyeOff = IconData(0xe224, fontFamily: _regular);
  static const caretDown = IconData(0xe136, fontFamily: _regular);
  static const sun = IconData(0xe472, fontFamily: _regular);
  static const leaf = IconData(0xe2da, fontFamily: _regular);
  static const snowflake = IconData(0xe5aa, fontFamily: _regular);
  static const calendar = IconData(0xe10a, fontFamily: _regular);
  static const moon = IconData(0xe330, fontFamily: _regular);
  static const device = IconData(0xe1e0, fontFamily: _regular);
  static const palette = IconData(0xe6c8, fontFamily: _regular);
  static const globe = IconData(0xe288, fontFamily: _regular);
  static const person = IconData(0xe3a8, fontFamily: _regular);
  static const cloudSun = IconData(0xe540, fontFamily: _regular);

  // Dolu olanlar: seçili sekme ve hava durumu
  static const homeFill = IconData(0xe2c6, fontFamily: _fill);
  static const hangerFill = IconData(0xe7fe, fontFamily: _fill);
  static const shirtFill = IconData(0xe670, fontFamily: _fill);
  static const studioFill = IconData(0xe5b8, fontFamily: _fill);
  static const userFill = IconData(0xe4c2, fontFamily: _fill);
  static const sunFill = IconData(0xe472, fontFamily: _fill);
  static const moonFill = IconData(0xe330, fontFamily: _fill);
  static const cloudFill = IconData(0xe1aa, fontFamily: _fill);
  static const rainFill = IconData(0xe1b4, fontFamily: _fill);
  static const snowFill = IconData(0xe1b8, fontFamily: _fill);
  static const stormFill = IconData(0xe1b2, fontFamily: _fill);
}
