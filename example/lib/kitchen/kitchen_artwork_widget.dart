import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

sealed class KitchenArtwork {
  const KitchenArtwork(this.vector);
  final String vector;
}

final class RecipeArtwork extends KitchenArtwork {
  const RecipeArtwork._(super.vector);
  static const favorite = RecipeArtwork._(
    '<path fill="#DD5040" d="M24 42L8 27C-7 12 13 -4 24 10C35 -4 55 12 40 27Z"/>',
  );
  static const close = RecipeArtwork._(
    '<path d="M12 12L36 36M36 12L12 36" stroke-width="4" stroke-linecap="round" stroke="#000000"/>',
  );
  static const cup = RecipeArtwork._(
    '<path stroke="#5B91B5" stroke-width="4" fill="none" d="M32 16C52 10 47 35 33 32"/><path fill="#90CAEB" d="M3 10H37L33 40H10Z"/><path fill="#1A79B9" d="M8 23H33L31 37H12Z"/><path fill="none" stroke="#FCFFFF" stroke-width="2.5" d="M10 16H19M11 22H16M12 28H20M13 33H18"/><path fill="#5297BA" d="M2 9H38V13H6Z"/>',
  );
  static const pot = RecipeArtwork._(
    '<path d="M10 10L7 4M21 9L19 3" stroke="#FFE7AC" stroke-width="3" stroke-linecap="round"/><path d="M4 23H44L39 42H9Z" fill="#632818"/><path d="M1 26H47" stroke="#40251F" stroke-width="5"/><path d="M6 24H42L38 40H10Z" fill="#FFE09B"/><path d="M10 36H39L38 40H10Z" fill="#FFAC32"/><path d="M16 15Q14 6 27 9L29 14Z" fill="#49271B"/><path d="M3 20Q19 5 43 15L45 18L4 23Z" fill="#FFF6DA"/><path d="M13 26V32" stroke="white" stroke-width="4" stroke-linecap="round"/>',
  );
  static const book = RecipeArtwork._(
    '<path fill="#502A20" d="M4 11H24V39H4ZM27 11H44V39H27Z"/><path d="M2 7Q13 3 24 10Q34 3 46 7V36Q33 33 24 40Q13 33 2 36Z" fill="#FFF3CD"/><path fill="#FFD57B" d="M24 10Q34 3 46 7V36Q33 33 24 40Z"/><path stroke="#863818" stroke-width="2.5" d="M7 15L18 16M7 21L18 22M7 27L14 28"/><circle cx="36" cy="32" r="12" fill="#49281F"/><path d="M30 32H41L36 27M41 32L36 37" stroke="#FFE5A1" fill="none" stroke-linejoin="round" stroke-linecap="round" stroke-width="3"/>',
  );
  static const groceries = RecipeArtwork._(
    '<g transform="rotate(24 35 15)"><rect x="30" y="1" width="11" height="31" rx="5.5" fill="#FFF1B7"/><path d="M30 8H36M30 15H36" stroke="#D38A2F" stroke-width="3"/></g><path d="M18 26Q-1 11 6 4Q18 6 17 18Q14 -1 24 3Q34 10 18 26" fill="#68BC4E"/><circle cx="25" cy="17" r="8" fill="#D83122"/><path d="M6 19H42L39 45H9Z" fill="#52291B"/><path d="M7 19H40L36 42H11Z" fill="#FFD264"/><path d="M16 24C16 37 31 37 31 24" fill="none" stroke="#663217" stroke-width="3.5" stroke-linecap="round"/>',
  );
  static const pencil = RecipeArtwork._(
    '<path fill="#000000" d="M30.1 7.4L32.7 4.8Q36.2 1.3 39.7 4.8L43.2 8.3Q46.7 11.8 43.2 15.3L40.6 17.9Z M27.6 9.9L38.1 20.4L17.8 40.7Q16.3 42.2 13.8 42.7L5.5 44.2Q3.2 44.8 3.8 42.5L5.3 34.2Q5.8 31.7 7.3 30.2ZM8.6 33.7L7.7 40.3L14.3 39.4Z" fill-rule="evenodd"/>',
  );
}

final class KitchenArtworkWidget extends StatelessWidget {
  const KitchenArtworkWidget(
    this.artwork, {
    super.key,
    this.size = 35,
    this.tint,
  });
  final KitchenArtwork artwork;
  final double size;
  final Color? tint;
  @override
  Widget build(BuildContext context) => SvgPicture.string(
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">${artwork.vector}</svg>',
    width: size,
    height: size,
    colorFilter: tint == null ? null : ColorFilter.mode(tint!, BlendMode.srcIn),
    excludeFromSemantics: true,
  );
}
