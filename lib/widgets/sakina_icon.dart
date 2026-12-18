import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Icon set from "Design system · pattern and icons": 24 dp grid, 1.8 dp
/// stroke, round caps. Directional icons mirror in RTL.
enum SIcon {
  home('<path d="M3 11l9-8 9 8M5 9.5V20h5v-6h4v6h5V9.5"/>'),
  book('<path d="M12 6.5C10 5 7 4.4 4 4.4V18c3 0 6 .6 8 2.2 2-1.6 5-2.2 8-2.2V4.4c-3 0-6 .6-8 2.1zM12 6.5v13.7"/>'),
  beads('<circle cx="12" cy="4.4" r="2.3"/><circle cx="18.58" cy="8.2" r="2.3"/><circle cx="18.58" cy="15.8" r="2.3"/><circle cx="12" cy="19.6" r="2.3"/><circle cx="5.42" cy="15.8" r="2.3"/><circle cx="5.42" cy="8.2" r="2.3"/>'),
  star('<polygon points="12,2 14.37,6.27 19.07,4.93 17.73,9.63 22,12 17.73,14.37 19.07,19.07 14.37,17.73 12,22 9.63,17.73 4.93,19.07 6.27,14.37 2,12 6.27,9.63 4.93,4.93 9.63,6.27"/>'),
  sliders('<path d="M4 7h9M19 7h1M4 17h1M11 17h9"/><circle cx="16" cy="7" r="2.2"/><circle cx="8" cy="17" r="2.2"/>'),
  sun('<circle cx="12" cy="12" r="4"/><path d="M12 2.5v2.2M12 19.3v2.2M2.5 12h2.2M19.3 12h2.2M5.3 5.3l1.6 1.6M17.1 17.1l1.6 1.6M5.3 18.7l1.6-1.6M17.1 6.9l1.6-1.6"/>'),
  moon('<path d="M20 14.6A8.6 8.6 0 119.4 4a7 7 0 0010.6 10.6z"/>'),
  bell('<path d="M6 16.5V11a6 6 0 1112 0v5.5l1.8 1.8H4.2L6 16.5zM10 21h4"/>'),
  layers('<path d="M12 3l9 5-9 5-9-5 9-5zM3 12.6l9 5 9-5M3 16.8l9 5 9-5"/>'),
  clock('<circle cx="12" cy="12" r="9"/><path d="M12 7v5.2l3.2 2"/>'),
  cal('<rect x="3.5" y="5" width="17" height="15.5" rx="3"/><path d="M3.5 10h17M8 3v4M16 3v4"/>'),
  vib('<rect x="8" y="4.5" width="8" height="15" rx="2.2"/><path d="M4.5 8v8M19.5 8v8M1.8 10.5v3M22.2 10.5v3"/>'),
  vol('<path d="M4 10v4h3.6l5 4V6l-5 4H4zM16 9.2a4 4 0 010 5.6M18.6 6.6a7.6 7.6 0 010 10.8"/>'),
  mute('<path d="M4 10v4h3.6l5 4V6l-5 4H4zM16.5 9.5l5 5M21.5 9.5l-5 5"/>'),
  globe('<circle cx="12" cy="12" r="9"/><path d="M3 12h18M12 3c3.2 3.2 3.2 14.8 0 18M12 3c-3.2 3.2-3.2 14.8 0 18"/>'),
  text('<path d="M3.5 19L9 5l5.5 14M5.5 14h7M15.5 19l3-8 3 8M16.7 16.5h4.6"/>'),
  theme('<circle cx="12" cy="12" r="9"/><path d="M12 3a9 9 0 010 18z" fill="currentColor"/>'),
  history('<path d="M3.5 12a8.5 8.5 0 108.5-8.5A8.5 8.5 0 005.9 6L3.5 8.5M3.5 3.5v5h5M12 7.5v5l3 1.8"/>'),
  reset('<path d="M4 12a8 8 0 108-8 8 8 0 00-5.7 2.4L4 8.6M4 3.6v5h5"/>'),
  undo('<path d="M9 8L4.5 12.5 9 17M5 12.5h9a5.5 5.5 0 015.5 5.5v1"/>'),
  plus('<path d="M12 5v14M5 12h14"/>'),
  minus('<path d="M5 12h14"/>'),
  check('<path d="M5 12.5l4.6 4.6L19 7.6"/>'),
  close('<path d="M6 6l12 12M18 6L6 18"/>'),
  pencil('<path d="M4 20l4-1 11-11-3-3L5 16l-1 4zM14 7l3 3"/>'),
  lock('<rect x="5" y="11" width="14" height="9.5" rx="2.4"/><path d="M8 11V8a4 4 0 018 0v3"/>'),
  info('<circle cx="12" cy="12" r="9"/><path d="M12 11v5.5M12 7.8v.2"/>'),
  pin('<path d="M12 21s-6.5-5.7-6.5-11a6.5 6.5 0 0113 0c0 5.3-6.5 11-6.5 11z"/><circle cx="12" cy="10" r="2.4"/>'),
  shield('<path d="M12 3l7.5 3v5.5c0 4.4-3 8-7.5 9.5-4.5-1.5-7.5-5.1-7.5-9.5V6L12 3z"/><path d="M8.8 12l2.4 2.4 4-4.4"/>'),
  play('<path d="M8 5.5v13l11-6.5-11-6.5z"/>'),
  grip('<circle cx="9" cy="7" r="1.1"/><circle cx="15" cy="7" r="1.1"/><circle cx="9" cy="12" r="1.1"/><circle cx="15" cy="12" r="1.1"/><circle cx="9" cy="17" r="1.1"/><circle cx="15" cy="17" r="1.1"/>'),
  move('<path d="M12 3v18M3 12h18M9 6l3-3 3 3M9 18l3 3 3-3M6 9l-3 3 3 3M18 9l3 3-3 3"/>'),
  spark('<path d="M12 3c.6 4.8 2.2 6.4 7 7-4.8.6-6.4 2.2-7 7-.6-4.8-2.2-6.4-7-7 4.8-.6 6.4-2.2 7-7z"/>'),
  phone('<rect x="7" y="2.5" width="10" height="19" rx="2.6"/><path d="M11 18.5h2"/>'),
  eye('<path d="M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z"/><circle cx="12" cy="12" r="2.8"/>'),
  dots('<circle cx="12" cy="5.5" r="1.4"/><circle cx="12" cy="12" r="1.4"/><circle cx="12" cy="18.5" r="1.4"/>'),
  chevDown('<path d="M6 9l6 6 6-6"/>'),

  // Directional. Drawn for LTR and mirrored in RTL.
  back('<path d="M19 12H5M11 6l-6 6 6 6"/>', directional: true),
  forward('<path d="M5 12h14M13 6l6 6-6 6"/>', directional: true),
  chevEnd('<path d="M9 6l6 6-6 6"/>', directional: true);

  const SIcon(this.svg, {this.directional = false});
  final String svg;
  final bool directional;
}

class SakinaIcon extends StatelessWidget {
  const SakinaIcon(this.icon, {super.key, this.size = 24, this.color, this.strokeWidth = 1.8});

  final SIcon icon;
  final double size;
  final Color? color;
  final double strokeWidth;

  static String _hex(Color c) {
    final argb = c.toARGB32();
    return '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? DefaultTextStyle.of(context).style.color ?? Colors.black;
    final hex = _hex(c);
    final body = icon.svg.replaceAll('currentColor', hex);
    final svg = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="$hex" '
        'stroke-width="$strokeWidth" stroke-linecap="round" stroke-linejoin="round">$body</svg>';
    Widget w = SvgPicture.string(svg, width: size, height: size, excludeFromSemantics: true);
    if (c.a < 1) w = Opacity(opacity: c.a, child: w);
    if (icon.directional && Directionality.of(context) == TextDirection.rtl) {
      w = Transform.flip(flipX: true, child: w);
    }
    return SizedBox(width: size, height: size, child: w);
  }
}
