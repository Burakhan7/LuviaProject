// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingDay => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String get guestMode =>
      'You are browsing as a guest. Create an account to keep your clothes.';

  @override
  String guestItemsWarn(int count) {
    return 'You have $count items. Create an account so you don\'t lose them.';
  }

  @override
  String guestItemsCollected(int count) {
    return 'You have $count items. Create an account so you don\'t lose them.';
  }

  @override
  String get signUpOrLogin => 'Sign Up or Log In';

  @override
  String get whatToWear => 'What should we wear today?';

  @override
  String get recentlyAdded => 'Recently Added';

  @override
  String todayWithCity(String city) {
    return 'Today · $city';
  }

  @override
  String get today => 'Today';

  @override
  String get weatherBasedSuggestion => 'Weather-based suggestion';

  @override
  String get grantPermission => 'Grant Permission';

  @override
  String get locationServiceOff =>
      'Your location service is off. Turn it on for weather-based outfit suggestions.';

  @override
  String get locationPermissionAsk =>
      'Grant location permission for outfit suggestions based on your day.';

  @override
  String get todayOutfit => 'Today\'s Outfit';

  @override
  String get todayOutfitDesc =>
      'We\'ve prepared a special outfit from your wardrobe for today';

  @override
  String get seeTodayOutfit => 'See Today\'s Outfit';

  @override
  String get addMoreClothes => 'Add more clothes to create an outfit';

  @override
  String get tryAgain => 'Try again';

  @override
  String get todayOutfitReady => 'Today\'s outfit is ready';

  @override
  String get boughtSomethingNew => 'Bought something new?';

  @override
  String get addToWardrobe => 'Add it to your wardrobe, see it in outfits';

  @override
  String get total => 'Total';

  @override
  String get upper => 'Tops';

  @override
  String get lower => 'Bottoms';

  @override
  String get shoes => 'Shoes';

  @override
  String get noClothesYet => 'You haven\'t added any clothes yet';

  @override
  String get kaydolVeyaGiris => 'Sign up or log in';

  @override
  String get bugunNeGiysek => 'What should we wear today?';

  @override
  String get sonEklenenler => 'Recently added';

  @override
  String get havaDurumunaGore => 'Weather-based outfits';

  @override
  String get izinVer => 'Allow';

  @override
  String get bugununKombini => 'Today\'s outfit';

  @override
  String get bugunIcinGardirobuna =>
      'We\'ve prepared a special outfit from your wardrobe for today';

  @override
  String get bugununKombininiGor => 'Show the outfit';

  @override
  String get kombinOlusturmakIcin => 'Add more clothes to create an outfit';

  @override
  String get bugununKombiniHazir => 'Today\'s outfit is ready';

  @override
  String get yeniBirSey => 'Bought something new?';

  @override
  String get dolabinaEkleKombinlerde =>
      'Add it to your wardrobe, see it in outfits';

  @override
  String get henuzKiyafetEklemedin => 'You haven\'t added any clothes yet';

  @override
  String get birKiyafeteCift =>
      'Double-tap an item to include/exclude it from outfit suggestions ✨';

  @override
  String get silmekIcinKiyafete => 'Long-press an item to delete it 🗑️';

  @override
  String get cokFazlaFotograf => 'Too many photos';

  @override
  String get duzenle => 'Edit';

  @override
  String get stilKumasKalip => 'Style, fabric, fit, pattern... set for you.';

  @override
  String get guncellendi => 'Updated';

  @override
  String get gardirobum => 'My wardrobe';

  @override
  String get gardirobunBos => 'Your wardrobe is empty';

  @override
  String get ilkKiyafetiniEkle =>
      'Take a photo of one item or your whole outfit. We clean up the background.';

  @override
  String get fotografEkle => 'Add photo';

  @override
  String get musaitDegil => 'Not in outfits';

  @override
  String get buBaglamIcin =>
      'That is all we have for these choices. Try another occasion or season.';

  @override
  String get konumIzni => 'Location permission';

  @override
  String get ayarlariAc => 'Open settings';

  @override
  String get kombinOner => 'Suggest an outfit';

  @override
  String get kombininHazirOlsun => 'Get your outfit ready';

  @override
  String get buBaglamaUygun => 'No outfit fits these choices.';

  @override
  String get degerlendirmeIcinEn =>
      'At least 2 items must be selected for evaluation.';

  @override
  String get kombinStudyosu => 'Outfit studio';

  @override
  String get degerlendir => 'Evaluate';

  @override
  String get buKategorideParca => 'No items in this category';

  @override
  String get cikisYap => 'Log out';

  @override
  String get hesabindanCikmakIstedigine => 'Are you sure you want to log out?';

  @override
  String get vazgec => 'Cancel';

  @override
  String get hesabimiSil => 'Delete my account';

  @override
  String get hesabinVeTum =>
      'Your account and all your clothes will be permanently deleted.';

  @override
  String get guvenlikIcinCikis =>
      'For security reasons, you can delete your account after logging out and logging in again.';

  @override
  String get gardirobun => 'Your wardrobe';

  @override
  String get renkPaletin => 'Your colors';

  @override
  String get dilLanguage => 'Language';

  @override
  String get turkce => 'Turkish';

  @override
  String get cikisYap2 => 'Log out';

  @override
  String get luviaV => 'Luvia v1.0';

  @override
  String get todayShort => 'Today';

  @override
  String get addSingleTitle => 'Single item';

  @override
  String get addSingleSubtitle => 'A photo of one item';

  @override
  String get captureOutfitTitle => 'Full body';

  @override
  String get captureOutfitSubtitle => 'Adds each piece you are wearing';

  @override
  String get gallery => 'Gallery';

  @override
  String get cameraTutorial =>
      'Add your clothes here.\nPick up to 3 full-body or 5 single-item photos at once.';

  @override
  String get capture => 'Capture';

  @override
  String get delete => 'Delete';

  @override
  String tooManyPhotosContent(int count) {
    return 'You can select up to $count photos. Please select again.';
  }

  @override
  String get useWeather => 'Use weather';

  @override
  String get season => 'Season';

  @override
  String get environment => 'Occasion';

  @override
  String get colorPreference => 'Color';

  @override
  String get stylePreference => 'Style';

  @override
  String get selectSeasonEnv =>
      'Select season and environment,\nwe\'ll create a custom outfit from your wardrobe.';

  @override
  String get hintColorHarmony => 'Color harmony';

  @override
  String get hintSeasonAppropriate => 'Season-appropriate';

  @override
  String get hintPersonalized => 'Personalized';

  @override
  String get seasonSummer => 'Summer';

  @override
  String get seasonWinter => 'Winter';

  @override
  String get seasonMid => 'Mid-season';

  @override
  String get seasonAll => 'All seasons';

  @override
  String get formalityHome => 'Home';

  @override
  String get formalityCasual => 'Casual';

  @override
  String get formalitySmart => 'Smart casual';

  @override
  String get formalityBusiness => 'Business';

  @override
  String get formalityFormal => 'Formal';

  @override
  String get styleSporty => 'Sporty';

  @override
  String get styleStreet => 'Streetwear';

  @override
  String get styleClassic => 'Classic';

  @override
  String get styleMinimal => 'Minimal';

  @override
  String get styleBohemian => 'Bohemian';

  @override
  String get styleSurprise => 'Surprise';

  @override
  String get colorBlack => 'Black';

  @override
  String get colorWhite => 'White';

  @override
  String get colorGray => 'Gray';

  @override
  String get colorRed => 'Red';

  @override
  String get colorBurgundy => 'Burgundy';

  @override
  String get colorOrange => 'Orange';

  @override
  String get colorYellow => 'Yellow';

  @override
  String get colorGreen => 'Green';

  @override
  String get colorBlue => 'Blue';

  @override
  String get colorNavy => 'Navy';

  @override
  String get colorPurple => 'Purple';

  @override
  String get colorPink => 'Pink';

  @override
  String get colorBrown => 'Brown';

  @override
  String get colorBeige => 'Beige';

  @override
  String get colorCream => 'Cream';

  @override
  String get colorKhaki => 'Khaki';

  @override
  String get colorTurquoise => 'Turquoise';

  @override
  String get createOutfit => 'Create outfit';

  @override
  String get suggestAnother => 'Suggest another';

  @override
  String get ok => 'OK';

  @override
  String noItemInCategory(String slot) {
    return 'No items in $slot yet';
  }

  @override
  String get filterAccessory => 'Accessory';

  @override
  String get filterJewelry => 'Jewelry';

  @override
  String get adviceNoLower =>
      'You have no bottoms. Adding pants or a skirt will increase your outfit variety.';

  @override
  String get adviceMoreUpper =>
      'Adding more tops will multiply your outfit options.';

  @override
  String get filterDress => 'Dress';

  @override
  String get adviceNoShoes =>
      'You have no shoes. Add a pair to complete your outfits.';

  @override
  String get adviceNoUpper =>
      'You have no tops. Add a few t-shirts or shirts to create outfits.';

  @override
  String get adviceBalanced =>
      'Your wardrobe is balanced. New colors would add more options.';

  @override
  String get adviceEmpty =>
      'Your wardrobe is empty. Add a few items to get outfit suggestions.';

  @override
  String get navHome => 'Home';

  @override
  String get navWardrobe => 'Wardrobe';

  @override
  String get navOutfits => 'Outfits';

  @override
  String get navStudio => 'Studio';

  @override
  String get navProfile => 'Profile';

  @override
  String get welcomeBack => 'Welcome back';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot password';

  @override
  String get login => 'Log in';

  @override
  String get register => 'Sign up';

  @override
  String get noAccountRegister => 'Don\'t have an account? Sign up';

  @override
  String get haveAccountLogin => 'Already have an account? Log in';

  @override
  String get secureAccountDesc =>
      'Secure your account so you don\'t lose your clothes';

  @override
  String get createAccount => 'Create account';

  @override
  String get enterEmailFirst =>
      'Enter your email first, then tap \"Forgot password\".';

  @override
  String get emailPasswordRequired => 'Email and password are required';

  @override
  String get addClothesFirst => 'Add a few clothes to your wardrobe first.';

  @override
  String memberItemCount(int count) {
    return '$count items · Luvia member';
  }

  @override
  String get filterAll => 'All';

  @override
  String noItemInFilter(String filter) {
    return 'Nothing here yet: $filter';
  }

  @override
  String get slotMorning => 'Morning';

  @override
  String get slotAfternoon => 'Afternoon';

  @override
  String get slotEvening => 'Late afternoon';

  @override
  String get slotNight => 'Evening';

  @override
  String get weatherClear => 'clear';

  @override
  String get weatherCloudy => 'cloudy';

  @override
  String get weatherRainy => 'rainy';

  @override
  String get weatherSnowy => 'snowy';

  @override
  String get weatherStorm => 'stormy';

  @override
  String get tipUmbrellaJacket => 'You may want an umbrella and a jacket.';

  @override
  String get tipUmbrella => 'You may want an umbrella.';

  @override
  String get tipHeavy => 'Dress warmly.';

  @override
  String get tipLightJacket => 'A light jacket would be good.';

  @override
  String get tipLight => 'Dress light.';

  @override
  String get tipNice => 'Nice weather.';

  @override
  String get catTShirt => 'T-shirt';

  @override
  String get catShirt => 'Shirt';

  @override
  String get catSweater => 'Sweater';

  @override
  String get catHoodie => 'Hoodie';

  @override
  String get catCardigan => 'Cardigan';

  @override
  String get catJacket => 'Jacket';

  @override
  String get catCoat => 'Coat';

  @override
  String get catBlazer => 'Blazer';

  @override
  String get catJeans => 'Jeans';

  @override
  String get catPants => 'Pants';

  @override
  String get catShorts => 'Shorts';

  @override
  String get catSkirt => 'Skirt';

  @override
  String get catDress => 'Dress';

  @override
  String get catSweatpants => 'Sweatpants';

  @override
  String get catSneakers => 'Sneakers';

  @override
  String get catBoots => 'Boots';

  @override
  String get catHeels => 'Heels';

  @override
  String get catSandals => 'Sandals';

  @override
  String get catHat => 'Hat';

  @override
  String get catBag => 'Bag';

  @override
  String get catNecklace => 'Necklace';

  @override
  String get catEarrings => 'Earrings';

  @override
  String get catRing => 'Ring';

  @override
  String get catBracelet => 'Bracelet';

  @override
  String get catWatch => 'Watch';

  @override
  String get catBrooch => 'Brooch';

  @override
  String get errGeneric =>
      'Something went wrong. Check your connection and try again.';

  @override
  String get save => 'Save';

  @override
  String get category => 'Category';

  @override
  String get color => 'Color';

  @override
  String get anyOption => 'Any';

  @override
  String get skip => 'Skip';

  @override
  String get seeAll => 'See all';

  @override
  String get addItem => 'Add';

  @override
  String get close => 'Close';

  @override
  String get refresh => 'Refresh';

  @override
  String get itemAdded => 'Added to your wardrobe';

  @override
  String get itemDeleted => 'Deleted';

  @override
  String get deleteItemTitle => 'Delete this item?';

  @override
  String deleteItemBody(String item) {
    return '$item will be permanently removed from your wardrobe.';
  }

  @override
  String bulkProgress(int current, int total) {
    return 'Adding clothes: $current/$total';
  }

  @override
  String bulkDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos added',
      one: '1 photo added',
    );
    return '$_temp0';
  }

  @override
  String bulkPartial(int count, int failed) {
    return '$count added, $failed failed';
  }

  @override
  String get uploadingItem => 'Processing photo';

  @override
  String get useInOutfits => 'Use in outfits';

  @override
  String get useInOutfitsHint =>
      'Turn off if it is in the laundry or lent out.';

  @override
  String get layeredNote => 'Detected as a layered item';

  @override
  String get cardTip =>
      'Tap an item to edit it, leave it out of outfits or delete it.';

  @override
  String get dailyError => 'Couldn\'t load today\'s outfit.';

  @override
  String get dailyPrompt =>
      'Let\'s pick an outfit for today from your wardrobe and the weather.';

  @override
  String matchPercent(int score) {
    return '$score% match';
  }

  @override
  String weatherOn(int temp, String season) {
    return '$temp°, $season';
  }

  @override
  String get weatherHint => 'Sets the season for you';

  @override
  String get locErrServiceOff =>
      'Location is turned off. Turn it on and try again.';

  @override
  String get locErrForever =>
      'Location permission is off. You can allow it in settings.';

  @override
  String get locErrDenied =>
      'Weather-based suggestions need location permission.';

  @override
  String get locErrUnknown =>
      'Couldn\'t get your location. Try again in a moment.';

  @override
  String pickSlot(String slot) {
    return 'Choose $slot';
  }

  @override
  String get studioSeparates => 'Top and bottom';

  @override
  String get scoreGreat => 'A great outfit';

  @override
  String get scoreOk => 'Not bad';

  @override
  String get scoreLow => 'Needs some work';

  @override
  String get studioEmpty =>
      'Add a few items to your wardrobe to build outfits here.';

  @override
  String get goToWardrobe => 'Go to wardrobe';

  @override
  String get removeItem => 'Remove';

  @override
  String get guestName => 'Guest';

  @override
  String pieceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get resetSent => 'We sent a password reset link to your email.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get deleteAccountFailed =>
      'Couldn\'t delete your account. Try again later.';

  @override
  String rainChance(int percent) {
    return '$percent%';
  }

  @override
  String get authWeakPassword =>
      'That password is too weak. Use at least 6 characters.';

  @override
  String get authEmailInUse => 'This email is already in use. Try logging in.';

  @override
  String get authInvalidEmail => 'That email address is not valid.';

  @override
  String get authUserNotFound => 'There is no account with this email.';

  @override
  String get authWrongPassword => 'Wrong email or password.';

  @override
  String get authTooManyRequests =>
      'Too many attempts. Try again in a few minutes.';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'Match device';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';
}
