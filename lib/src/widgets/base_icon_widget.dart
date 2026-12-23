import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../generated/assets.gen.dart';
import '../theme/exports.dart';

@immutable
sealed class BaseIconData {
  const BaseIconData(this.path, {this.directional = false});
  final String path;
  final bool directional;
  static const alert = BasePublicIconData(Assets.publicIconsAlert);
  static const arrowDown = BasePublicIconData(Assets.publicIconsArrowDown);
  static const arrowLeft = BasePublicIconData(Assets.publicIconsArrowLeft);
  static const arrowRight = BasePublicIconData(Assets.publicIconsArrowRight);
  static const arrowUp = BasePublicIconData(Assets.publicIconsArrowUp);
  static const calendar = BasePublicIconData(Assets.publicIconsCalendar);
  static const checkIndeterminate = BasePublicIconData(
    Assets.publicIconsCheckIndeterminate,
  );
  static const check = BasePublicIconData(Assets.publicIconsCheck);
  static const chevronDownSmall = BasePublicIconData(
    Assets.publicIconsChevronDownSmall,
  );
  static const chevronDown = BasePublicIconData(Assets.publicIconsChevronDown);
  static const chevronLeftSmall = BasePublicIconData(
    Assets.publicIconsChevronLeftSmall,
  );
  static const chevronLeft = BasePublicIconData(Assets.publicIconsChevronLeft);
  static const chevronRightSmall = BasePublicIconData(
    Assets.publicIconsChevronRightSmall,
  );
  static const chevronRight = BasePublicIconData(
    Assets.publicIconsChevronRight,
  );
  static const chevronUpSmall = BasePublicIconData(
    Assets.publicIconsChevronUpSmall,
  );
  static const chevronUp = BasePublicIconData(Assets.publicIconsChevronUp);
  static const circleCheckFilled = BasePublicIconData(
    Assets.publicIconsCircleCheckFilled,
  );
  static const circleExclamationPointFilled = BasePublicIconData(
    Assets.publicIconsCircleExclamationPointFilled,
  );
  static const deleteAlt = BasePublicIconData(Assets.publicIconsDeleteAlt);
  static const delete = BasePublicIconData(Assets.publicIconsDelete);
  static const filter = BasePublicIconData(Assets.publicIconsFilter);
  static const grab = BasePublicIconData(Assets.publicIconsGrab);
  static const menu = BasePublicIconData(Assets.publicIconsMenu);
  static const overflow = BasePublicIconData(Assets.publicIconsOverflow);
  static const paperclipFilled = BasePublicIconData(
    Assets.publicIconsPaperclipFilled,
  );
  static const plus = BasePublicIconData(Assets.publicIconsPlus);
  static const search = BasePublicIconData(Assets.publicIconsSearch);
  static const spinner = BasePublicIconData(Assets.publicIconsSpinner);
  static const trashCanFilled = BasePublicIconData(
    Assets.publicIconsTrashCanFilled,
  );
  static const triangleDown = BasePublicIconData(
    Assets.publicIconsTriangleDown,
  );
  static const triangleLeft = BasePublicIconData(
    Assets.publicIconsTriangleLeft,
  );
  static const triangleRight = BasePublicIconData(
    Assets.publicIconsTriangleRight,
  );
  static const triangleUp = BasePublicIconData(Assets.publicIconsTriangleUp);
  static const upload = BasePublicIconData(Assets.publicIconsUpload);
  static const barcode = BaseOriginalIconData(Assets.originalIconsBarcode);
  static const bell = BaseOriginalIconData(Assets.originalIconsBell);
  static const book = BaseOriginalIconData(Assets.originalIconsBook);
  static const bookmark = BaseOriginalIconData(Assets.originalIconsBookmark);
  static const calendarDay = BaseOriginalIconData(
    Assets.originalIconsCalendarDay,
  );
  static const camera = BaseOriginalIconData(Assets.originalIconsCamera);
  static const chart = BaseOriginalIconData(Assets.originalIconsChart);
  static const chat = BaseOriginalIconData(Assets.originalIconsChat);
  static const checklist = BaseOriginalIconData(Assets.originalIconsChecklist);
  static const circle = BaseOriginalIconData(Assets.originalIconsCircle);
  static const clock = BaseOriginalIconData(Assets.originalIconsClock);
  static const edit = BaseOriginalIconData(Assets.originalIconsEdit);
  static const error = BaseOriginalIconData(Assets.originalIconsError);
  static const fitness = BaseOriginalIconData(Assets.originalIconsFitness);
  static const flame = BaseOriginalIconData(Assets.originalIconsFlame);
  static const globe = BaseOriginalIconData(Assets.originalIconsGlobe);
  static const heart = BaseOriginalIconData(Assets.originalIconsHeart);
  static const home = BaseOriginalIconData(Assets.originalIconsHome);
  static const image = BaseOriginalIconData(Assets.originalIconsImage);
  static const info = BaseOriginalIconData(Assets.originalIconsInfo);
  static const link = BaseOriginalIconData(Assets.originalIconsLink);
  static const lock = BaseOriginalIconData(Assets.originalIconsLock);
  static const mail = BaseOriginalIconData(Assets.originalIconsMail);
  static const microphone = BaseOriginalIconData(
    Assets.originalIconsMicrophone,
  );
  static const minus = BaseOriginalIconData(Assets.originalIconsMinus);
  static const moon = BaseOriginalIconData(Assets.originalIconsMoon);
  static const nutrition = BaseOriginalIconData(Assets.originalIconsNutrition);
  static const pause = BaseOriginalIconData(Assets.originalIconsPause);
  static const person = BaseOriginalIconData(Assets.originalIconsPerson);
  static const phone = BaseOriginalIconData(Assets.originalIconsPhone);
  static const play = BaseOriginalIconData(Assets.originalIconsPlay);
  static const refresh = BaseOriginalIconData(Assets.originalIconsRefresh);
  static const removeCircle = BaseOriginalIconData(
    Assets.originalIconsRemoveCircle,
  );
  static const settings = BaseOriginalIconData(Assets.originalIconsSettings);
  static const share = BaseOriginalIconData(Assets.originalIconsShare);
  static const shoppingBag = BaseOriginalIconData(
    Assets.originalIconsShoppingBag,
  );
  static const sort = BaseOriginalIconData(Assets.originalIconsSort);
  static const star = BaseOriginalIconData(Assets.originalIconsStar);
  static const stop = BaseOriginalIconData(Assets.originalIconsStop);
  static const success = BaseOriginalIconData(Assets.originalIconsSuccess);
  static const target = BaseOriginalIconData(Assets.originalIconsTarget);
  static const timer = BaseOriginalIconData(Assets.originalIconsTimer);
  static const visibilityOff = BaseOriginalIconData(
    Assets.originalIconsVisibilityOff,
  );
  static const visibility = BaseOriginalIconData(
    Assets.originalIconsVisibility,
  );
  static const wallet = BaseOriginalIconData(Assets.originalIconsWallet);
  static const warning = BaseOriginalIconData(Assets.originalIconsWarning);
  static const List<BaseIconData> publicValues = [
    alert,
    arrowDown,
    arrowLeft,
    arrowRight,
    arrowUp,
    calendar,
    checkIndeterminate,
    check,
    chevronDownSmall,
    chevronDown,
    chevronLeftSmall,
    chevronLeft,
    chevronRightSmall,
    chevronRight,
    chevronUpSmall,
    chevronUp,
    circleCheckFilled,
    circleExclamationPointFilled,
    deleteAlt,
    delete,
    filter,
    grab,
    menu,
    overflow,
    paperclipFilled,
    plus,
    search,
    spinner,
    trashCanFilled,
    triangleDown,
    triangleLeft,
    triangleRight,
    triangleUp,
    upload,
  ];
  static const List<BaseIconData> originalValues = [
    barcode,
    bell,
    book,
    bookmark,
    calendarDay,
    camera,
    chart,
    chat,
    checklist,
    circle,
    clock,
    edit,
    error,
    fitness,
    flame,
    globe,
    heart,
    home,
    image,
    info,
    link,
    lock,
    mail,
    microphone,
    minus,
    moon,
    nutrition,
    pause,
    person,
    phone,
    play,
    refresh,
    removeCircle,
    settings,
    share,
    shoppingBag,
    sort,
    star,
    stop,
    success,
    target,
    timer,
    visibilityOff,
    visibility,
    wallet,
    warning,
  ];
  static const back = BasePublicIconData(
    Assets.publicIconsArrowLeft,
    directional: true,
  );
  static const next = BasePublicIconData(
    Assets.publicIconsArrowRight,
    directional: true,
  );
  static const previous = BasePublicIconData(
    Assets.publicIconsChevronLeft,
    directional: true,
  );
  static const following = BasePublicIconData(
    Assets.publicIconsChevronRight,
    directional: true,
  );
}

final class BasePublicIconData extends BaseIconData {
  const BasePublicIconData(super.path, {super.directional});
}

final class BaseOriginalIconData extends BaseIconData {
  const BaseOriginalIconData(super.path, {super.directional});
}

final class BaseIconWidget extends StatelessWidget {
  const BaseIconWidget(
    this.icon, {
    super.key,
    this.size = 24,
    this.color,
    this.semanticLabel,
  });
  final BaseIconData icon;
  final double size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final foreground =
        color ?? BaseThemeWidget.of(context).colors.contentPrimary;
    return SvgPicture.asset(
      icon.path,
      package: 'base_design_system',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(foreground, BlendMode.srcIn),
      matchTextDirection: icon.directional,
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
  }
}
