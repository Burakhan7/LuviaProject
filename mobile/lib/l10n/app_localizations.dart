import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingDay.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingDay;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @guestMode.
  ///
  /// In en, this message translates to:
  /// **'You are browsing as a guest. Create an account to keep your clothes.'**
  String get guestMode;

  /// No description provided for @guestItemsWarn.
  ///
  /// In en, this message translates to:
  /// **'You have {count} items. Create an account so you don\'t lose them.'**
  String guestItemsWarn(int count);

  /// No description provided for @guestItemsCollected.
  ///
  /// In en, this message translates to:
  /// **'You have {count} items. Create an account so you don\'t lose them.'**
  String guestItemsCollected(int count);

  /// No description provided for @signUpOrLogin.
  ///
  /// In en, this message translates to:
  /// **'Sign Up or Log In'**
  String get signUpOrLogin;

  /// No description provided for @whatToWear.
  ///
  /// In en, this message translates to:
  /// **'What should we wear today?'**
  String get whatToWear;

  /// No description provided for @recentlyAdded.
  ///
  /// In en, this message translates to:
  /// **'Recently Added'**
  String get recentlyAdded;

  /// No description provided for @todayWithCity.
  ///
  /// In en, this message translates to:
  /// **'Today · {city}'**
  String todayWithCity(String city);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @weatherBasedSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Weather-based suggestion'**
  String get weatherBasedSuggestion;

  /// No description provided for @grantPermission.
  ///
  /// In en, this message translates to:
  /// **'Grant Permission'**
  String get grantPermission;

  /// No description provided for @locationServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Your location service is off. Turn it on for weather-based outfit suggestions.'**
  String get locationServiceOff;

  /// No description provided for @locationPermissionAsk.
  ///
  /// In en, this message translates to:
  /// **'Grant location permission for outfit suggestions based on your day.'**
  String get locationPermissionAsk;

  /// No description provided for @todayOutfit.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Outfit'**
  String get todayOutfit;

  /// No description provided for @todayOutfitDesc.
  ///
  /// In en, this message translates to:
  /// **'We\'ve prepared a special outfit from your wardrobe for today'**
  String get todayOutfitDesc;

  /// No description provided for @seeTodayOutfit.
  ///
  /// In en, this message translates to:
  /// **'See Today\'s Outfit'**
  String get seeTodayOutfit;

  /// No description provided for @addMoreClothes.
  ///
  /// In en, this message translates to:
  /// **'Add more clothes to create an outfit'**
  String get addMoreClothes;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @todayOutfitReady.
  ///
  /// In en, this message translates to:
  /// **'Today\'s outfit is ready'**
  String get todayOutfitReady;

  /// No description provided for @boughtSomethingNew.
  ///
  /// In en, this message translates to:
  /// **'Bought something new?'**
  String get boughtSomethingNew;

  /// No description provided for @addToWardrobe.
  ///
  /// In en, this message translates to:
  /// **'Add it to your wardrobe, see it in outfits'**
  String get addToWardrobe;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @upper.
  ///
  /// In en, this message translates to:
  /// **'Tops'**
  String get upper;

  /// No description provided for @lower.
  ///
  /// In en, this message translates to:
  /// **'Bottoms'**
  String get lower;

  /// No description provided for @shoes.
  ///
  /// In en, this message translates to:
  /// **'Shoes'**
  String get shoes;

  /// No description provided for @noClothesYet.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added any clothes yet'**
  String get noClothesYet;

  /// No description provided for @kaydolVeyaGiris.
  ///
  /// In en, this message translates to:
  /// **'Sign up or log in'**
  String get kaydolVeyaGiris;

  /// No description provided for @bugunNeGiysek.
  ///
  /// In en, this message translates to:
  /// **'What should we wear today?'**
  String get bugunNeGiysek;

  /// No description provided for @sonEklenenler.
  ///
  /// In en, this message translates to:
  /// **'Recently added'**
  String get sonEklenenler;

  /// No description provided for @havaDurumunaGore.
  ///
  /// In en, this message translates to:
  /// **'Weather-based outfits'**
  String get havaDurumunaGore;

  /// No description provided for @izinVer.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get izinVer;

  /// No description provided for @bugununKombini.
  ///
  /// In en, this message translates to:
  /// **'Today\'s outfit'**
  String get bugununKombini;

  /// No description provided for @bugunIcinGardirobuna.
  ///
  /// In en, this message translates to:
  /// **'We\'ve prepared a special outfit from your wardrobe for today'**
  String get bugunIcinGardirobuna;

  /// No description provided for @bugununKombininiGor.
  ///
  /// In en, this message translates to:
  /// **'Show the outfit'**
  String get bugununKombininiGor;

  /// No description provided for @kombinOlusturmakIcin.
  ///
  /// In en, this message translates to:
  /// **'Add more clothes to create an outfit'**
  String get kombinOlusturmakIcin;

  /// No description provided for @bugununKombiniHazir.
  ///
  /// In en, this message translates to:
  /// **'Today\'s outfit is ready'**
  String get bugununKombiniHazir;

  /// No description provided for @yeniBirSey.
  ///
  /// In en, this message translates to:
  /// **'Bought something new?'**
  String get yeniBirSey;

  /// No description provided for @dolabinaEkleKombinlerde.
  ///
  /// In en, this message translates to:
  /// **'Add it to your wardrobe, see it in outfits'**
  String get dolabinaEkleKombinlerde;

  /// No description provided for @henuzKiyafetEklemedin.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t added any clothes yet'**
  String get henuzKiyafetEklemedin;

  /// No description provided for @birKiyafeteCift.
  ///
  /// In en, this message translates to:
  /// **'Double-tap an item to include/exclude it from outfit suggestions ✨'**
  String get birKiyafeteCift;

  /// No description provided for @silmekIcinKiyafete.
  ///
  /// In en, this message translates to:
  /// **'Long-press an item to delete it 🗑️'**
  String get silmekIcinKiyafete;

  /// No description provided for @cokFazlaFotograf.
  ///
  /// In en, this message translates to:
  /// **'Too many photos'**
  String get cokFazlaFotograf;

  /// No description provided for @duzenle.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get duzenle;

  /// No description provided for @stilKumasKalip.
  ///
  /// In en, this message translates to:
  /// **'Style, fabric, fit, pattern... set for you.'**
  String get stilKumasKalip;

  /// No description provided for @guncellendi.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get guncellendi;

  /// No description provided for @gardirobum.
  ///
  /// In en, this message translates to:
  /// **'My wardrobe'**
  String get gardirobum;

  /// No description provided for @gardirobunBos.
  ///
  /// In en, this message translates to:
  /// **'Your wardrobe is empty'**
  String get gardirobunBos;

  /// No description provided for @ilkKiyafetiniEkle.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of one item or your whole outfit. We clean up the background.'**
  String get ilkKiyafetiniEkle;

  /// No description provided for @fotografEkle.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get fotografEkle;

  /// No description provided for @musaitDegil.
  ///
  /// In en, this message translates to:
  /// **'Not in outfits'**
  String get musaitDegil;

  /// No description provided for @buBaglamIcin.
  ///
  /// In en, this message translates to:
  /// **'That is all we have for these choices. Try another occasion or season.'**
  String get buBaglamIcin;

  /// No description provided for @konumIzni.
  ///
  /// In en, this message translates to:
  /// **'Location permission'**
  String get konumIzni;

  /// No description provided for @ayarlariAc.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get ayarlariAc;

  /// No description provided for @kombinOner.
  ///
  /// In en, this message translates to:
  /// **'Suggest an outfit'**
  String get kombinOner;

  /// No description provided for @kombininHazirOlsun.
  ///
  /// In en, this message translates to:
  /// **'Get your outfit ready'**
  String get kombininHazirOlsun;

  /// No description provided for @buBaglamaUygun.
  ///
  /// In en, this message translates to:
  /// **'No outfit fits these choices.'**
  String get buBaglamaUygun;

  /// No description provided for @degerlendirmeIcinEn.
  ///
  /// In en, this message translates to:
  /// **'At least 2 items must be selected for evaluation.'**
  String get degerlendirmeIcinEn;

  /// No description provided for @kombinStudyosu.
  ///
  /// In en, this message translates to:
  /// **'Outfit studio'**
  String get kombinStudyosu;

  /// No description provided for @degerlendir.
  ///
  /// In en, this message translates to:
  /// **'Evaluate'**
  String get degerlendir;

  /// No description provided for @buKategorideParca.
  ///
  /// In en, this message translates to:
  /// **'No items in this category'**
  String get buKategorideParca;

  /// No description provided for @cikisYap.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get cikisYap;

  /// No description provided for @hesabindanCikmakIstedigine.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to log out?'**
  String get hesabindanCikmakIstedigine;

  /// No description provided for @vazgec.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get vazgec;

  /// No description provided for @hesabimiSil.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get hesabimiSil;

  /// No description provided for @hesabinVeTum.
  ///
  /// In en, this message translates to:
  /// **'Your account and all your clothes will be permanently deleted.'**
  String get hesabinVeTum;

  /// No description provided for @guvenlikIcinCikis.
  ///
  /// In en, this message translates to:
  /// **'For security reasons, you can delete your account after logging out and logging in again.'**
  String get guvenlikIcinCikis;

  /// No description provided for @gardirobun.
  ///
  /// In en, this message translates to:
  /// **'Your wardrobe'**
  String get gardirobun;

  /// No description provided for @renkPaletin.
  ///
  /// In en, this message translates to:
  /// **'Your colors'**
  String get renkPaletin;

  /// No description provided for @dilLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get dilLanguage;

  /// No description provided for @turkce.
  ///
  /// In en, this message translates to:
  /// **'Turkish'**
  String get turkce;

  /// No description provided for @cikisYap2.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get cikisYap2;

  /// No description provided for @luviaV.
  ///
  /// In en, this message translates to:
  /// **'Luvia v1.0'**
  String get luviaV;

  /// No description provided for @todayShort.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayShort;

  /// No description provided for @addSingleTitle.
  ///
  /// In en, this message translates to:
  /// **'Single item'**
  String get addSingleTitle;

  /// No description provided for @addSingleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A photo of one item'**
  String get addSingleSubtitle;

  /// No description provided for @captureOutfitTitle.
  ///
  /// In en, this message translates to:
  /// **'Full body'**
  String get captureOutfitTitle;

  /// No description provided for @captureOutfitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adds each piece you are wearing'**
  String get captureOutfitSubtitle;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @cameraTutorial.
  ///
  /// In en, this message translates to:
  /// **'Add your clothes here.\nPick up to 3 full-body or 5 single-item photos at once.'**
  String get cameraTutorial;

  /// No description provided for @capture.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get capture;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @tooManyPhotosContent.
  ///
  /// In en, this message translates to:
  /// **'You can select up to {count} photos. Please select again.'**
  String tooManyPhotosContent(int count);

  /// No description provided for @useWeather.
  ///
  /// In en, this message translates to:
  /// **'Use weather'**
  String get useWeather;

  /// No description provided for @season.
  ///
  /// In en, this message translates to:
  /// **'Season'**
  String get season;

  /// No description provided for @environment.
  ///
  /// In en, this message translates to:
  /// **'Occasion'**
  String get environment;

  /// No description provided for @colorPreference.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get colorPreference;

  /// No description provided for @stylePreference.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get stylePreference;

  /// No description provided for @selectSeasonEnv.
  ///
  /// In en, this message translates to:
  /// **'Select season and environment,\nwe\'ll create a custom outfit from your wardrobe.'**
  String get selectSeasonEnv;

  /// No description provided for @hintColorHarmony.
  ///
  /// In en, this message translates to:
  /// **'Color harmony'**
  String get hintColorHarmony;

  /// No description provided for @hintSeasonAppropriate.
  ///
  /// In en, this message translates to:
  /// **'Season-appropriate'**
  String get hintSeasonAppropriate;

  /// No description provided for @hintPersonalized.
  ///
  /// In en, this message translates to:
  /// **'Personalized'**
  String get hintPersonalized;

  /// No description provided for @seasonSummer.
  ///
  /// In en, this message translates to:
  /// **'Summer'**
  String get seasonSummer;

  /// No description provided for @seasonWinter.
  ///
  /// In en, this message translates to:
  /// **'Winter'**
  String get seasonWinter;

  /// No description provided for @seasonMid.
  ///
  /// In en, this message translates to:
  /// **'Mid-season'**
  String get seasonMid;

  /// No description provided for @seasonAll.
  ///
  /// In en, this message translates to:
  /// **'All seasons'**
  String get seasonAll;

  /// No description provided for @formalityHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get formalityHome;

  /// No description provided for @formalityCasual.
  ///
  /// In en, this message translates to:
  /// **'Casual'**
  String get formalityCasual;

  /// No description provided for @formalitySmart.
  ///
  /// In en, this message translates to:
  /// **'Smart casual'**
  String get formalitySmart;

  /// No description provided for @formalityBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get formalityBusiness;

  /// No description provided for @formalityFormal.
  ///
  /// In en, this message translates to:
  /// **'Formal'**
  String get formalityFormal;

  /// No description provided for @styleSporty.
  ///
  /// In en, this message translates to:
  /// **'Sporty'**
  String get styleSporty;

  /// No description provided for @styleStreet.
  ///
  /// In en, this message translates to:
  /// **'Streetwear'**
  String get styleStreet;

  /// No description provided for @styleClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get styleClassic;

  /// No description provided for @styleMinimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get styleMinimal;

  /// No description provided for @styleBohemian.
  ///
  /// In en, this message translates to:
  /// **'Bohemian'**
  String get styleBohemian;

  /// No description provided for @styleSurprise.
  ///
  /// In en, this message translates to:
  /// **'Surprise'**
  String get styleSurprise;

  /// No description provided for @colorBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get colorBlack;

  /// No description provided for @colorWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get colorWhite;

  /// No description provided for @colorGray.
  ///
  /// In en, this message translates to:
  /// **'Gray'**
  String get colorGray;

  /// No description provided for @colorRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get colorRed;

  /// No description provided for @colorBurgundy.
  ///
  /// In en, this message translates to:
  /// **'Burgundy'**
  String get colorBurgundy;

  /// No description provided for @colorOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get colorOrange;

  /// No description provided for @colorYellow.
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get colorYellow;

  /// No description provided for @colorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colorGreen;

  /// No description provided for @colorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colorBlue;

  /// No description provided for @colorNavy.
  ///
  /// In en, this message translates to:
  /// **'Navy'**
  String get colorNavy;

  /// No description provided for @colorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get colorPurple;

  /// No description provided for @colorPink.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get colorPink;

  /// No description provided for @colorBrown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get colorBrown;

  /// No description provided for @colorBeige.
  ///
  /// In en, this message translates to:
  /// **'Beige'**
  String get colorBeige;

  /// No description provided for @colorCream.
  ///
  /// In en, this message translates to:
  /// **'Cream'**
  String get colorCream;

  /// No description provided for @colorKhaki.
  ///
  /// In en, this message translates to:
  /// **'Khaki'**
  String get colorKhaki;

  /// No description provided for @colorTurquoise.
  ///
  /// In en, this message translates to:
  /// **'Turquoise'**
  String get colorTurquoise;

  /// No description provided for @createOutfit.
  ///
  /// In en, this message translates to:
  /// **'Create outfit'**
  String get createOutfit;

  /// No description provided for @suggestAnother.
  ///
  /// In en, this message translates to:
  /// **'Suggest another'**
  String get suggestAnother;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @noItemInCategory.
  ///
  /// In en, this message translates to:
  /// **'No items in {slot} yet'**
  String noItemInCategory(String slot);

  /// No description provided for @filterAccessory.
  ///
  /// In en, this message translates to:
  /// **'Accessory'**
  String get filterAccessory;

  /// No description provided for @filterJewelry.
  ///
  /// In en, this message translates to:
  /// **'Jewelry'**
  String get filterJewelry;

  /// No description provided for @adviceNoLower.
  ///
  /// In en, this message translates to:
  /// **'You have no bottoms. Adding pants or a skirt will increase your outfit variety.'**
  String get adviceNoLower;

  /// No description provided for @adviceMoreUpper.
  ///
  /// In en, this message translates to:
  /// **'Adding more tops will multiply your outfit options.'**
  String get adviceMoreUpper;

  /// No description provided for @filterDress.
  ///
  /// In en, this message translates to:
  /// **'Dress'**
  String get filterDress;

  /// No description provided for @adviceNoShoes.
  ///
  /// In en, this message translates to:
  /// **'You have no shoes. Add a pair to complete your outfits.'**
  String get adviceNoShoes;

  /// No description provided for @adviceNoUpper.
  ///
  /// In en, this message translates to:
  /// **'You have no tops. Add a few t-shirts or shirts to create outfits.'**
  String get adviceNoUpper;

  /// No description provided for @adviceBalanced.
  ///
  /// In en, this message translates to:
  /// **'Your wardrobe is balanced. New colors would add more options.'**
  String get adviceBalanced;

  /// No description provided for @adviceEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your wardrobe is empty. Add a few items to get outfit suggestions.'**
  String get adviceEmpty;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navWardrobe.
  ///
  /// In en, this message translates to:
  /// **'Wardrobe'**
  String get navWardrobe;

  /// No description provided for @navOutfits.
  ///
  /// In en, this message translates to:
  /// **'Outfits'**
  String get navOutfits;

  /// No description provided for @navStudio.
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get navStudio;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get welcomeBack;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password'**
  String get forgotPassword;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get register;

  /// No description provided for @noAccountRegister.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign up'**
  String get noAccountRegister;

  /// No description provided for @haveAccountLogin.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Log in'**
  String get haveAccountLogin;

  /// No description provided for @secureAccountDesc.
  ///
  /// In en, this message translates to:
  /// **'Secure your account so you don\'t lose your clothes'**
  String get secureAccountDesc;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @enterEmailFirst.
  ///
  /// In en, this message translates to:
  /// **'Enter your email first, then tap \"Forgot password\".'**
  String get enterEmailFirst;

  /// No description provided for @emailPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Email and password are required'**
  String get emailPasswordRequired;

  /// No description provided for @addClothesFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a few clothes to your wardrobe first.'**
  String get addClothesFirst;

  /// No description provided for @memberItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items · Luvia member'**
  String memberItemCount(int count);

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @noItemInFilter.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet: {filter}'**
  String noItemInFilter(String filter);

  /// No description provided for @slotMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get slotMorning;

  /// No description provided for @slotAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get slotAfternoon;

  /// No description provided for @slotEvening.
  ///
  /// In en, this message translates to:
  /// **'Late afternoon'**
  String get slotEvening;

  /// No description provided for @slotNight.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get slotNight;

  /// No description provided for @weatherClear.
  ///
  /// In en, this message translates to:
  /// **'clear'**
  String get weatherClear;

  /// No description provided for @weatherCloudy.
  ///
  /// In en, this message translates to:
  /// **'cloudy'**
  String get weatherCloudy;

  /// No description provided for @weatherRainy.
  ///
  /// In en, this message translates to:
  /// **'rainy'**
  String get weatherRainy;

  /// No description provided for @weatherSnowy.
  ///
  /// In en, this message translates to:
  /// **'snowy'**
  String get weatherSnowy;

  /// No description provided for @weatherStorm.
  ///
  /// In en, this message translates to:
  /// **'stormy'**
  String get weatherStorm;

  /// No description provided for @tipUmbrellaJacket.
  ///
  /// In en, this message translates to:
  /// **'You may want an umbrella and a jacket.'**
  String get tipUmbrellaJacket;

  /// No description provided for @tipUmbrella.
  ///
  /// In en, this message translates to:
  /// **'You may want an umbrella.'**
  String get tipUmbrella;

  /// No description provided for @tipHeavy.
  ///
  /// In en, this message translates to:
  /// **'Dress warmly.'**
  String get tipHeavy;

  /// No description provided for @tipLightJacket.
  ///
  /// In en, this message translates to:
  /// **'A light jacket would be good.'**
  String get tipLightJacket;

  /// No description provided for @tipLight.
  ///
  /// In en, this message translates to:
  /// **'Dress light.'**
  String get tipLight;

  /// No description provided for @tipNice.
  ///
  /// In en, this message translates to:
  /// **'Nice weather.'**
  String get tipNice;

  /// No description provided for @catTShirt.
  ///
  /// In en, this message translates to:
  /// **'T-shirt'**
  String get catTShirt;

  /// No description provided for @catShirt.
  ///
  /// In en, this message translates to:
  /// **'Shirt'**
  String get catShirt;

  /// No description provided for @catSweater.
  ///
  /// In en, this message translates to:
  /// **'Sweater'**
  String get catSweater;

  /// No description provided for @catHoodie.
  ///
  /// In en, this message translates to:
  /// **'Hoodie'**
  String get catHoodie;

  /// No description provided for @catCardigan.
  ///
  /// In en, this message translates to:
  /// **'Cardigan'**
  String get catCardigan;

  /// No description provided for @catJacket.
  ///
  /// In en, this message translates to:
  /// **'Jacket'**
  String get catJacket;

  /// No description provided for @catCoat.
  ///
  /// In en, this message translates to:
  /// **'Coat'**
  String get catCoat;

  /// No description provided for @catBlazer.
  ///
  /// In en, this message translates to:
  /// **'Blazer'**
  String get catBlazer;

  /// No description provided for @catJeans.
  ///
  /// In en, this message translates to:
  /// **'Jeans'**
  String get catJeans;

  /// No description provided for @catPants.
  ///
  /// In en, this message translates to:
  /// **'Pants'**
  String get catPants;

  /// No description provided for @catShorts.
  ///
  /// In en, this message translates to:
  /// **'Shorts'**
  String get catShorts;

  /// No description provided for @catSkirt.
  ///
  /// In en, this message translates to:
  /// **'Skirt'**
  String get catSkirt;

  /// No description provided for @catDress.
  ///
  /// In en, this message translates to:
  /// **'Dress'**
  String get catDress;

  /// No description provided for @catSweatpants.
  ///
  /// In en, this message translates to:
  /// **'Sweatpants'**
  String get catSweatpants;

  /// No description provided for @catSneakers.
  ///
  /// In en, this message translates to:
  /// **'Sneakers'**
  String get catSneakers;

  /// No description provided for @catBoots.
  ///
  /// In en, this message translates to:
  /// **'Boots'**
  String get catBoots;

  /// No description provided for @catHeels.
  ///
  /// In en, this message translates to:
  /// **'Heels'**
  String get catHeels;

  /// No description provided for @catSandals.
  ///
  /// In en, this message translates to:
  /// **'Sandals'**
  String get catSandals;

  /// No description provided for @catHat.
  ///
  /// In en, this message translates to:
  /// **'Hat'**
  String get catHat;

  /// No description provided for @catBag.
  ///
  /// In en, this message translates to:
  /// **'Bag'**
  String get catBag;

  /// No description provided for @catNecklace.
  ///
  /// In en, this message translates to:
  /// **'Necklace'**
  String get catNecklace;

  /// No description provided for @catEarrings.
  ///
  /// In en, this message translates to:
  /// **'Earrings'**
  String get catEarrings;

  /// No description provided for @catRing.
  ///
  /// In en, this message translates to:
  /// **'Ring'**
  String get catRing;

  /// No description provided for @catBracelet.
  ///
  /// In en, this message translates to:
  /// **'Bracelet'**
  String get catBracelet;

  /// No description provided for @catWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get catWatch;

  /// No description provided for @catBrooch.
  ///
  /// In en, this message translates to:
  /// **'Brooch'**
  String get catBrooch;

  /// No description provided for @errGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Check your connection and try again.'**
  String get errGeneric;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @anyOption.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get anyOption;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addItem;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @itemAdded.
  ///
  /// In en, this message translates to:
  /// **'Added to your wardrobe'**
  String get itemAdded;

  /// No description provided for @itemDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get itemDeleted;

  /// No description provided for @deleteItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this item?'**
  String get deleteItemTitle;

  /// No description provided for @deleteItemBody.
  ///
  /// In en, this message translates to:
  /// **'{item} will be permanently removed from your wardrobe.'**
  String deleteItemBody(String item);

  /// No description provided for @bulkProgress.
  ///
  /// In en, this message translates to:
  /// **'Adding clothes: {current}/{total}'**
  String bulkProgress(int current, int total);

  /// No description provided for @bulkDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo added} other{{count} photos added}}'**
  String bulkDone(int count);

  /// No description provided for @bulkPartial.
  ///
  /// In en, this message translates to:
  /// **'{count} added, {failed} failed'**
  String bulkPartial(int count, int failed);

  /// No description provided for @uploadingItem.
  ///
  /// In en, this message translates to:
  /// **'Processing photo'**
  String get uploadingItem;

  /// No description provided for @useInOutfits.
  ///
  /// In en, this message translates to:
  /// **'Use in outfits'**
  String get useInOutfits;

  /// No description provided for @useInOutfitsHint.
  ///
  /// In en, this message translates to:
  /// **'Turn off if it is in the laundry or lent out.'**
  String get useInOutfitsHint;

  /// No description provided for @layeredNote.
  ///
  /// In en, this message translates to:
  /// **'Detected as a layered item'**
  String get layeredNote;

  /// No description provided for @cardTip.
  ///
  /// In en, this message translates to:
  /// **'Tap an item to edit it, leave it out of outfits or delete it.'**
  String get cardTip;

  /// No description provided for @dailyError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load today\'s outfit.'**
  String get dailyError;

  /// No description provided for @dailyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Let\'s pick an outfit for today from your wardrobe and the weather.'**
  String get dailyPrompt;

  /// No description provided for @matchPercent.
  ///
  /// In en, this message translates to:
  /// **'{score}% match'**
  String matchPercent(int score);

  /// No description provided for @weatherOn.
  ///
  /// In en, this message translates to:
  /// **'{temp}°, {season}'**
  String weatherOn(int temp, String season);

  /// No description provided for @weatherHint.
  ///
  /// In en, this message translates to:
  /// **'Sets the season for you'**
  String get weatherHint;

  /// No description provided for @locErrServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Location is turned off. Turn it on and try again.'**
  String get locErrServiceOff;

  /// No description provided for @locErrForever.
  ///
  /// In en, this message translates to:
  /// **'Location permission is off. You can allow it in settings.'**
  String get locErrForever;

  /// No description provided for @locErrDenied.
  ///
  /// In en, this message translates to:
  /// **'Weather-based suggestions need location permission.'**
  String get locErrDenied;

  /// No description provided for @locErrUnknown.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get your location. Try again in a moment.'**
  String get locErrUnknown;

  /// No description provided for @pickSlot.
  ///
  /// In en, this message translates to:
  /// **'Choose {slot}'**
  String pickSlot(String slot);

  /// No description provided for @studioSeparates.
  ///
  /// In en, this message translates to:
  /// **'Top and bottom'**
  String get studioSeparates;

  /// No description provided for @scoreGreat.
  ///
  /// In en, this message translates to:
  /// **'A great outfit'**
  String get scoreGreat;

  /// No description provided for @scoreOk.
  ///
  /// In en, this message translates to:
  /// **'Not bad'**
  String get scoreOk;

  /// No description provided for @scoreLow.
  ///
  /// In en, this message translates to:
  /// **'Needs some work'**
  String get scoreLow;

  /// No description provided for @studioEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add a few items to your wardrobe to build outfits here.'**
  String get studioEmpty;

  /// No description provided for @goToWardrobe.
  ///
  /// In en, this message translates to:
  /// **'Go to wardrobe'**
  String get goToWardrobe;

  /// No description provided for @removeItem.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeItem;

  /// No description provided for @guestName.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get guestName;

  /// No description provided for @pieceCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String pieceCount(int count);

  /// No description provided for @resetSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a password reset link to your email.'**
  String get resetSent;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete your account. Try again later.'**
  String get deleteAccountFailed;

  /// No description provided for @rainChance.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String rainChance(int percent);

  /// No description provided for @authWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'That password is too weak. Use at least 6 characters.'**
  String get authWeakPassword;

  /// No description provided for @authEmailInUse.
  ///
  /// In en, this message translates to:
  /// **'This email is already in use. Try logging in.'**
  String get authEmailInUse;

  /// No description provided for @authInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'That email address is not valid.'**
  String get authInvalidEmail;

  /// No description provided for @authUserNotFound.
  ///
  /// In en, this message translates to:
  /// **'There is no account with this email.'**
  String get authUserNotFound;

  /// No description provided for @authWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get authWrongPassword;

  /// No description provided for @authTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in a few minutes.'**
  String get authTooManyRequests;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Match device'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
