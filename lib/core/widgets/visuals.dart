import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/models/enums.dart';
import '../../shared/providers/providers.dart';
import '../database/app_database.dart';

/// Bundled device illustration. Android and Apple phones use different,
/// purpose-drawn artwork (not a recoloured generic phone).
class DeviceIcon extends StatelessWidget {
  const DeviceIcon({
    super.key,
    required this.type,
    required this.platform,
    this.size = 44,
  });

  DeviceIcon.of(Device device, {super.key, this.size = 44})
    : type = device.deviceType,
      platform = device.platform;

  final DeviceType type;
  final DevicePlatform platform;
  final double size;

  static String assetFor(DeviceType type, DevicePlatform platform) =>
      switch (type) {
        DeviceType.smartphone => switch (platform) {
          DevicePlatform.android => 'assets/icons/devices/android_phone.svg',
          DevicePlatform.apple => 'assets/icons/devices/apple_phone.svg',
          DevicePlatform.other => 'assets/icons/devices/other_phone.svg',
        },
        DeviceType.tablet => 'assets/icons/devices/tablet.svg',
        DeviceType.router => 'assets/icons/devices/router.svg',
        DeviceType.hotspot ||
        DeviceType.dongle => 'assets/icons/devices/hotspot.svg',
        DeviceType.other => 'assets/icons/devices/other_phone.svg',
      };

  static String semanticLabel(DeviceType type, DevicePlatform platform) =>
      type == DeviceType.smartphone
      ? switch (platform) {
          DevicePlatform.android => 'Android phone',
          DevicePlatform.apple => 'Apple iPhone',
          DevicePlatform.other => 'Phone',
        }
      : type.label;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    assetFor(type, platform),
    width: size,
    height: size,
    semanticsLabel: semanticLabel(type, platform),
  );
}

/// Icon for a connection kind (used when no provider badge exists).
class KindIcon extends StatelessWidget {
  const KindIcon(this.kind, {super.key, this.size = 44});

  final ConnectionKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final asset = switch (kind) {
      ConnectionKind.mobileSim ||
      ConnectionKind.dataConnection => 'assets/icons/misc/sim_generic.svg',
      ConnectionKind.broadband => 'assets/icons/devices/broadband_fiber.svg',
      ConnectionKind.fixedWireless => 'assets/icons/devices/router.svg',
      ConnectionKind.other => 'assets/icons/misc/network_generic.svg',
    };
    return SvgPicture.asset(
      asset,
      width: size,
      height: size,
      semanticsLabel: kind.label,
    );
  }
}

/// Provider badge: the user's own logo image, else the bundled SVG, else a
/// drawn monogram in the brand colour, else the generic icon for the kind.
class ProviderLogo extends ConsumerWidget {
  const ProviderLogo({
    super.key,
    this.provider,
    required this.kind,
    this.size = 44,
  });

  final TelecomProvider? provider;
  final ConnectionKind kind;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = provider;
    if (p == null) return KindIcon(kind, size: size);
    final custom = p.customLogoPath;
    if (custom != null) {
      final file = ref.read(fileStorageProvider).resolve(custom);
      if (file.existsSync()) {
        return Semantics(
          label: p.name,
          image: true,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.28),
            child: Image.file(
              file,
              width: size,
              height: size,
              fit: BoxFit.cover,
              // A changed image keeps its path only if re-saved; key on the
              // modification time so a replaced logo is shown at once.
              key: ValueKey('${file.path}:${file.lastModifiedSync()}'),
              errorBuilder: (_, _, _) => _Monogram(p, size),
            ),
          ),
        );
      }
    }
    if (p.logoAsset != null) {
      return SvgPicture.asset(
        p.logoAsset!,
        width: size,
        height: size,
        semanticsLabel: p.name,
        placeholderBuilder: (_) => _Monogram(p, size),
      );
    }
    if (p.brandColor != null) return _Monogram(p, size);
    return KindIcon(kind, size: size);
  }
}

class _Monogram extends StatelessWidget {
  const _Monogram(this.provider, this.size);

  final TelecomProvider provider;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Color(
      provider.brandColor ?? Theme.of(context).colorScheme.primary.toARGB32(),
    );
    final dark = color.computeLuminance() < 0.55;
    final words = provider.name
        .split(RegExp(r'[\s\-&]+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final text = provider.name.length <= 3
        ? provider.name
        : words.length > 1
        ? '${words[0][0]}${words[1][0]}'.toUpperCase()
        : provider.name.substring(0, 2);
    return Semantics(
      label: provider.name,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(size * 0.27),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: dark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w800,
            fontSize: size * (text.length <= 2 ? 0.36 : 0.28),
          ),
        ),
      ),
    );
  }
}

/// Owner photo (stored locally) or coloured initials. When [photoFile] isn't
/// given, the owner's saved photo is looked up, so every avatar in the app
/// shows the photo.
class OwnerAvatar extends ConsumerWidget {
  const OwnerAvatar({
    super.key,
    required this.owner,
    this.size = 44,
    this.photoFile,
  });

  final Owner? owner;
  final double size;

  /// Resolved file for [Owner.photoPath], if it exists.
  final File? photoFile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final o = owner;
    var photoFile = this.photoFile;
    final path = o?.photoPath;
    if (photoFile == null && path != null) {
      final f = ref.read(fileStorageProvider).resolve(path);
      if (f.existsSync()) photoFile = f;
    }
    final color = o?.colorValue != null
        ? Color(o!.colorValue!)
        : scheme.secondaryContainer;
    final onColor = color.computeLuminance() < 0.5
        ? Colors.white
        : Colors.black87;
    if (photoFile != null) {
      return CircleAvatar(
        radius: size / 2,
        backgroundColor: color,
        backgroundImage: FileImage(photoFile),
      );
    }
    final initials = o == null
        ? '?'
        : o.name
              .trim()
              .split(RegExp(r'\s+'))
              .take(2)
              .map((w) => w.isEmpty ? '' : w[0])
              .join()
              .toUpperCase();
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: color,
      child: Text(
        initials,
        style: TextStyle(
          color: onColor,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.36,
        ),
      ),
    );
  }
}

/// Small coloured dot + flag + country code.
class CountryBadge extends StatelessWidget {
  const CountryBadge(this.iso, {super.key});

  final String iso;

  @override
  Widget build(BuildContext context) {
    final flag = iso.length == 2
        ? String.fromCharCodes(
            iso.toUpperCase().codeUnits.map((u) => 0x1F1E6 + u - 0x41),
          )
        : '';
    return Text('$flag $iso', style: Theme.of(context).textTheme.labelMedium);
  }
}
