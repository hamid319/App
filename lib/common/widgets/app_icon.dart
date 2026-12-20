import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

import '../../core/constants/sizes.dart';

/// An icon of the app's one icon set (Hugeicons, stroke rounded). A few
/// filled states (the red heart of a favourite, filled rating stars) and
/// brand logos use Material, because the free Hugeicons set has no filled
/// style. Screens never use `Icons.*` or `HugeIcons.*` directly: they pick a
/// name from [AppIcons], so the set can be changed in this one file.
@immutable
class AppIconData {
  const AppIconData.huge(List<List<dynamic>> this.huge) : material = null;
  const AppIconData.material(IconData this.material) : huge = null;

  final List<List<dynamic>>? huge;
  final IconData? material;
}

/// Draws an [AppIconData]. Like [Icon], it takes its size and colour from
/// the surrounding [IconTheme] unless they are given.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  final AppIconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final material = icon.material;
    if (material != null) {
      return Icon(material,
          size: size, color: color, semanticLabel: semanticLabel);
    }
    // Like Icon: a box of the icon's size with the drawing centred in it, so
    // a parent with tight constraints (IconButton, a fixed tile) cannot
    // stretch the drawing; Icon gets this for free from its glyph.
    final s = size ?? IconTheme.of(context).size ?? 24;
    final drawn = SizedBox.square(
      dimension: s,
      child: Center(
        child: HugeIcon(
          icon: icon.huge!,
          size: s,
          color: color,
          strokeWidth: AppSizes.iconStroke,
        ),
      ),
    );
    // The drawing itself carries no meaning; only the label is read out.
    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: drawn,
    );
  }
}

/// Every icon the app uses, by meaning.
abstract final class AppIcons {
  static const add = AppIconData.huge(HugeIcons.strokeRoundedAdd01);
  static const addCircle = AppIconData.huge(HugeIcons.strokeRoundedAddCircle);
  static const addPhoto = AppIconData.huge(HugeIcons.strokeRoundedImageAdd01);
  static const addPlace =
      AppIconData.huge(HugeIcons.strokeRoundedLocationAdd01);
  static const album = AppIconData.huge(HugeIcons.strokeRoundedAlbum02);
  static const apple = AppIconData.material(Icons.apple);
  static const arrowForward =
      AppIconData.huge(HugeIcons.strokeRoundedArrowRight02);
  static const arrowUpRight =
      AppIconData.huge(HugeIcons.strokeRoundedArrowUpRight01);
  static const article = AppIconData.huge(HugeIcons.strokeRoundedFile01);
  static const back = AppIconData.huge(HugeIcons.strokeRoundedArrowLeft02);
  static const backIos = AppIconData.huge(HugeIcons.strokeRoundedArrowLeft01);
  static const bank = AppIconData.huge(HugeIcons.strokeRoundedBank);
  static const bar = AppIconData.huge(HugeIcons.strokeRoundedDrink);
  static const beach = AppIconData.huge(HugeIcons.strokeRoundedBeach);
  static const beer = AppIconData.huge(HugeIcons.strokeRoundedBeer);
  static const block = AppIconData.huge(HugeIcons.strokeRoundedBlocked);
  static const boat = AppIconData.huge(HugeIcons.strokeRoundedBoat);
  static const brokenImage =
      AppIconData.huge(HugeIcons.strokeRoundedImageNotFound01);
  static const cafe = AppIconData.huge(HugeIcons.strokeRoundedCoffee02);
  static const calendar = AppIconData.huge(HugeIcons.strokeRoundedCalendar01);
  static const camera = AppIconData.huge(HugeIcons.strokeRoundedCamera01);
  static const cards = AppIconData.huge(HugeIcons.strokeRoundedLayersLogo);
  static const castle = AppIconData.huge(HugeIcons.strokeRoundedCastle);
  static const celebrate = AppIconData.huge(HugeIcons.strokeRoundedPartyPopper);
  static const chat = AppIconData.huge(HugeIcons.strokeRoundedComment01);
  static const check = AppIconData.huge(HugeIcons.strokeRoundedTick02);
  static const checklist = AppIconData.huge(HugeIcons.strokeRoundedCheckList);
  static const chevronRight =
      AppIconData.huge(HugeIcons.strokeRoundedArrowRight01);
  static const circle = AppIconData.huge(HugeIcons.strokeRoundedCircle);
  static const city = AppIconData.huge(HugeIcons.strokeRoundedCity01);
  static const close = AppIconData.huge(HugeIcons.strokeRoundedCancel01);
  static const copyright = AppIconData.huge(HugeIcons.strokeRoundedCopyright);
  static const darkMode = AppIconData.huge(HugeIcons.strokeRoundedMoon02);
  static const date = AppIconData.huge(HugeIcons.strokeRoundedCalendar03);
  static const dateBusy =
      AppIconData.huge(HugeIcons.strokeRoundedCalendarRemove01);
  static const dateRange =
      AppIconData.huge(HugeIcons.strokeRoundedCalendarRange);
  static const dateRepeat =
      AppIconData.huge(HugeIcons.strokeRoundedCalendarSync);
  static const delete = AppIconData.huge(HugeIcons.strokeRoundedDelete02);
  static const deleteForever =
      AppIconData.huge(HugeIcons.strokeRoundedDelete04);
  static const directions = AppIconData.huge(HugeIcons.strokeRoundedRoute01);
  static const discover =
      AppIconData.huge(HugeIcons.strokeRoundedDiscoverCircle);
  static const done =
      AppIconData.huge(HugeIcons.strokeRoundedCheckmarkCircle02);
  static const drag = AppIconData.huge(HugeIcons.strokeRoundedDragDropVertical);
  static const edit = AppIconData.huge(HugeIcons.strokeRoundedPencilEdit02);
  static const editNote = AppIconData.huge(HugeIcons.strokeRoundedNoteEdit);
  static const error = AppIconData.huge(HugeIcons.strokeRoundedAlertCircle);
  static const expand = AppIconData.huge(HugeIcons.strokeRoundedArrowDown01);
  static const family = AppIconData.huge(HugeIcons.strokeRoundedUserMultiple);
  static const filters =
      AppIconData.huge(HugeIcons.strokeRoundedFilterHorizontal);
  static const filtersOff =
      AppIconData.huge(HugeIcons.strokeRoundedFilterRemove);
  static const flight = AppIconData.huge(HugeIcons.strokeRoundedAirplane01);
  static const food = AppIconData.huge(HugeIcons.strokeRoundedRestaurant01);
  static const groupAdd = AppIconData.huge(HugeIcons.strokeRoundedUserGroup);
  static const heart = AppIconData.huge(HugeIcons.strokeRoundedFavourite);
  static const heartFilled = AppIconData.material(Icons.favorite_rounded);
  static const help = AppIconData.huge(HugeIcons.strokeRoundedHelpCircle);
  static const home = AppIconData.huge(HugeIcons.strokeRoundedHome01);
  static const info =
      AppIconData.huge(HugeIcons.strokeRoundedInformationCircle);
  static const invite = AppIconData.huge(HugeIcons.strokeRoundedUserAdd01);
  static const language = AppIconData.huge(HugeIcons.strokeRoundedGlobe02);
  static const lightMode = AppIconData.huge(HugeIcons.strokeRoundedSun03);
  static const link = AppIconData.huge(HugeIcons.strokeRoundedLink01);
  static const locationOff =
      AppIconData.huge(HugeIcons.strokeRoundedLocationOffline01);
  static const showPassword = AppIconData.huge(HugeIcons.strokeRoundedView);
  static const hidePassword = AppIconData.huge(HugeIcons.strokeRoundedViewOff);
  static const lock = AppIconData.huge(HugeIcons.strokeRoundedSquareLock02);
  static const login = AppIconData.huge(HugeIcons.strokeRoundedLogin03);
  static const logout = AppIconData.huge(HugeIcons.strokeRoundedLogout03);
  static const mail = AppIconData.huge(HugeIcons.strokeRoundedMail01);
  static const mailSent = AppIconData.huge(HugeIcons.strokeRoundedMailOpen01);
  static const map = AppIconData.huge(HugeIcons.strokeRoundedMaps);
  static const members = AppIconData.huge(HugeIcons.strokeRoundedUserGroup);
  static const more = AppIconData.huge(HugeIcons.strokeRoundedMoreHorizontal);
  static const moreVertical =
      AppIconData.huge(HugeIcons.strokeRoundedMoreVertical);
  static const museum = AppIconData.huge(HugeIcons.strokeRoundedLandmark);
  static const myLocation = AppIconData.huge(HugeIcons.strokeRoundedGps01);
  static const nature = AppIconData.huge(HugeIcons.strokeRoundedMountain);
  static const nearMe = AppIconData.huge(HugeIcons.strokeRoundedNavigation03);
  static const nightlife = AppIconData.huge(HugeIcons.strokeRoundedMoonStar);
  static const noodles = AppIconData.huge(HugeIcons.strokeRoundedNoodles);
  static const notifications =
      AppIconData.huge(HugeIcons.strokeRoundedNotification01);
  static const offline = AppIconData.huge(HugeIcons.strokeRoundedCloudOff);
  static const openExternal =
      AppIconData.huge(HugeIcons.strokeRoundedLinkSquare02);
  static const outdoor = AppIconData.huge(HugeIcons.strokeRoundedTent);
  static const park = AppIconData.huge(HugeIcons.strokeRoundedTree06);
  static const passwordReset =
      AppIconData.huge(HugeIcons.strokeRoundedResetPassword);
  static const payments = AppIconData.huge(HugeIcons.strokeRoundedMoney03);
  static const personOff = AppIconData.huge(HugeIcons.strokeRoundedUserBlock01);
  static const phrasebook = AppIconData.huge(HugeIcons.strokeRoundedBookOpen01);
  static const place = AppIconData.huge(HugeIcons.strokeRoundedLocation01);
  static const placeChecked =
      AppIconData.huge(HugeIcons.strokeRoundedLocationCheck01);
  static const placeOff =
      AppIconData.huge(HugeIcons.strokeRoundedLocationOffline01);
  static const play = AppIconData.huge(HugeIcons.strokeRoundedPlayCircle);
  static const privacy = AppIconData.huge(HugeIcons.strokeRoundedShield02);
  static const profile = AppIconData.huge(HugeIcons.strokeRoundedUser);
  static const receipt = AppIconData.huge(HugeIcons.strokeRoundedInvoice01);
  static const refresh = AppIconData.huge(HugeIcons.strokeRoundedRefresh);
  static const removeCircle =
      AppIconData.huge(HugeIcons.strokeRoundedMinusSignCircle);
  static const reorder = AppIconData.huge(HugeIcons.strokeRoundedArrowUpDown);
  static const restart = AppIconData.huge(HugeIcons.strokeRoundedRotateLeft01);
  static const review = AppIconData.huge(HugeIcons.strokeRoundedStarSquare);
  static const scan =
      AppIconData.huge(HugeIcons.strokeRoundedDocumentValidation);
  static const school = AppIconData.huge(HugeIcons.strokeRoundedMortarboard01);
  static const search = AppIconData.huge(HugeIcons.strokeRoundedSearch01);
  static const searchOff =
      AppIconData.huge(HugeIcons.strokeRoundedSearchRemove);
  static const security = AppIconData.huge(HugeIcons.strokeRoundedShield01);
  static const settings = AppIconData.huge(HugeIcons.strokeRoundedSettings01);
  static const share = AppIconData.huge(HugeIcons.strokeRoundedShare08);
  static const shopping =
      AppIconData.huge(HugeIcons.strokeRoundedShoppingBag01);
  static const sparkle = AppIconData.huge(HugeIcons.strokeRoundedSparkles);
  static const speak = AppIconData.huge(HugeIcons.strokeRoundedVolumeHigh);
  static const stamp = AppIconData.huge(HugeIcons.strokeRoundedStamp);
  static const star = AppIconData.huge(HugeIcons.strokeRoundedStar);
  static const starFilled = AppIconData.material(Icons.star_rounded);
  static const store = AppIconData.huge(HugeIcons.strokeRoundedStore01);
  static const stories = AppIconData.huge(HugeIcons.strokeRoundedBook02);
  static const swipe = AppIconData.huge(HugeIcons.strokeRoundedSwipeRight01);
  static const syncing = AppIconData.huge(HugeIcons.strokeRoundedCloudUpload);
  static const systemMode = AppIconData.huge(HugeIcons.strokeRoundedSun02);
  static const terms = AppIconData.huge(HugeIcons.strokeRoundedJusticeScale01);
  static const time = AppIconData.huge(HugeIcons.strokeRoundedClock01);
  static const tip = AppIconData.huge(HugeIcons.strokeRoundedIdea01);
  static const train = AppIconData.huge(HugeIcons.strokeRoundedTrain01);
  static const translate = AppIconData.huge(HugeIcons.strokeRoundedTranslate);
  static const travelExplore =
      AppIconData.huge(HugeIcons.strokeRoundedGlobalSearch);
  static const trips = AppIconData.huge(HugeIcons.strokeRoundedLuggage02);
  static const undo = AppIconData.huge(HugeIcons.strokeRoundedUndo02);
  static const verified =
      AppIconData.huge(HugeIcons.strokeRoundedCheckmarkBadge01);
  static const vote = AppIconData.huge(HugeIcons.strokeRoundedCheckList);
  static const walk = AppIconData.huge(HugeIcons.strokeRoundedWalking);
  static const wallet = AppIconData.huge(HugeIcons.strokeRoundedWallet01);
  static const world = AppIconData.huge(HugeIcons.strokeRoundedGlobe02);
}
