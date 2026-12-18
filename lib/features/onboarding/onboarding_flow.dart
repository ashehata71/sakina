import 'package:flutter/material.dart';

import '../../l10n/strings.dart';
import '../../state/app_state.dart';
import '../../theme/colors.dart';
import '../../theme/motion.dart';
import '../../theme/theme.dart';
import '../../widgets/controls.dart';
import '../../widgets/geometry.dart';
import '../../widgets/layout.dart';
import '../../widgets/sakina_icon.dart';

/// Welcome → permissions → permission result. Always rendered in the
/// morning palette, as designed.
class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final _pages = PageController();
  int _page = 0;

  void _go(int i) {
    setState(() => _page = i);
    _pages.animateToPage(i, duration: Motion.long2, curve: Motion.standard);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: buildTheme(SakinaColors.light),
      child: PopScope(
        canPop: _page == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _go(_page - 1);
        },
        child: Scaffold(
          body: PageView(
            controller: _pages,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _Welcome(onStart: () => _go(1)),
              _Permissions(onBack: () => _go(0), onNext: () => _go(2)),
              _PermissionResult(onBack: () => _go(1)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Welcome extends StatefulWidget {
  const _Welcome({required this.onStart});
  final VoidCallback onStart;

  @override
  State<_Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<_Welcome> with SingleTickerProviderStateMixin {
  late final _draw = AnimationController(vsync: this, duration: Motion.extraLong4 + Motion.medium4)..forward();

  @override
  void dispose() {
    _draw.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final app = AppScope.of(context);
    final top = MediaQuery.paddingOf(context).top;
    return Stack(
      children: [
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFE0A8), Color(0xFFFFEFD2), Color(0xFFFFF8EC)],
                stops: [0, .42, .78],
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 420,
          child: ShaderMask(
            shaderCallback: (r) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.white, Colors.transparent],
            ).createShader(r),
            child: StarPattern(tile: 52, color: c.gold, opacity: .16),
          ),
        ),
        Align(
          alignment: const Alignment(0, -.42),
          child: Container(
            width: 420,
            height: 420,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [Color(0xBFFFD68C), Color(0x00FFD68C)], stops: [0, .68]),
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SakinaChip(
                  label: s.otherLanguage,
                  selected: false,
                  icon: SIcon.globe,
                  height: 40,
                  onTap: () => app.setLanguage(app.isArabic ? 'en' : 'ar'),
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          top: top,
          child: Column(
            children: [
              const Spacer(flex: 3),
              AnimatedBuilder(
                animation: _draw,
                builder: (_, _) => Medallion(
                  size: 260,
                  outer: c.gold,
                  inner: c.pri,
                  progress: Motion.reducedOf(context) ? 1 : Motion.easeInOutCubic.transform((_draw.value / .75).clamp(0, 1)),
                ),
              ),
              const Spacer(flex: 2),
              FadeTransition(
                opacity: CurvedAnimation(parent: _draw, curve: const Interval(.4, 1, curve: Motion.easeOutCubic)),
                child: Column(
                  children: [
                    Text('سَكِينة', style: TextStyle(fontFamily: Fonts.ruqaa, fontSize: 72, height: 1.3, color: c.pri)),
                    Text(s.welcomeTagline, style: TextStyle(fontFamily: Fonts.naskh, fontSize: 26, height: 44 / 26, color: c.on)),
                    const SizedBox(height: 4),
                    Text(s.welcomeTaglineEn, style: TextStyle(fontSize: 15, height: 22 / 15, color: c.onv)),
                  ],
                ),
              ),
              const Spacer(flex: 4),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                child: Column(
                  children: [
                    const PageDots(count: 3, index: 0),
                    const SizedBox(height: 20),
                    SakinaButton(label: s.start, onPressed: widget.onStart, height: 56, expand: true, fontSize: 18),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OnboardingScaffold extends StatelessWidget {
  const _OnboardingScaffold({required this.title, required this.body, required this.onBack, required this.children, required this.footer});

  final String title;
  final String body;
  final VoidCallback onBack;
  final List<Widget> children;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(start: 0, top: 4),
                    child: Transform.translate(
                      offset: Offset(Directionality.of(context) == TextDirection.rtl ? 12 : -12, 0),
                      child: SakinaIconButton(icon: SIcon.back, tooltip: s.back, onPressed: onBack),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(title, style: TextStyle(fontSize: 28, height: 38 / 28, fontWeight: FontWeight.w700, color: c.on)),
                const SizedBox(height: 6),
                Text(body, style: TextStyle(fontSize: 15, height: 24 / 15, color: c.onv)),
                const SizedBox(height: 16),
                ...children,
              ],
            ),
          ),
          footer,
        ],
      ),
    );
  }
}

class _Permissions extends StatelessWidget {
  const _Permissions({required this.onBack, required this.onNext});
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final app = AppScope.of(context);
    return _OnboardingScaffold(
      title: s.permTitle,
      body: app.overlaySupported ? s.permBodyThree : s.permBodyTwo,
      onBack: onBack,
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
        child: Column(
          children: [
            const PageDots(count: 3, index: 1),
            const SizedBox(height: 14),
            SakinaButton(label: s.notNow, kind: ButtonKind.text, foreground: c.onv, height: 44, fontSize: 15, onPressed: onNext),
          ],
        ),
      ),
      children: [
        _PermissionCard(
          icon: SIcon.bell,
          tileBg: c.pric,
          tileFg: c.onPric,
          title: s.notifications,
          granted: app.notificationsGranted,
          body: s.notificationsBody,
          action: SakinaButton(
            label: s.allowNotifications,
            height: 44,
            fontSize: 15,
            expand: true,
            onPressed: app.notificationsGranted ? null : app.requestNotifications,
          ),
        ),
        const SizedBox(height: 12),
        _PermissionCard(
          icon: SIcon.pin,
          tileBg: c.pric,
          tileFg: c.onPric,
          title: s.location,
          granted: app.locationGranted,
          body: s.locationBody,
          action: SakinaButton(
            label: s.allowLocation,
            kind: ButtonKind.tonal,
            height: 44,
            fontSize: 15,
            expand: true,
            onPressed: app.locationGranted ? null : app.requestLocation,
          ),
        ),
        if (app.overlaySupported) ...[
          const SizedBox(height: 12),
          _PermissionCard(
            icon: SIcon.layers,
            tileBg: c.goldc,
            tileFg: c.onGoldc,
            title: s.displayOver,
            granted: app.overlayGranted,
            body: s.displayOverBody,
            extra: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _OverlayIllustration(),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SakinaIcon(SIcon.info, size: 16, color: c.onv, strokeWidth: 1.9),
                    const SizedBox(width: 8),
                    Expanded(child: Text(s.displayOverHint, style: TextStyle(fontSize: 12, height: 18 / 12, color: c.onv))),
                  ],
                ),
                const SizedBox(height: 10),
              ],
            ),
            action: SakinaButton(
              label: s.openSystemSettings,
              kind: ButtonKind.tonal,
              height: 44,
              fontSize: 15,
              expand: true,
              onPressed: () async {
                await app.requestOverlay();
                onNext();
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.tileBg,
    required this.tileFg,
    required this.title,
    required this.granted,
    required this.body,
    required this.action,
    this.extra,
  });

  final SIcon icon;
  final Color tileBg, tileFg;
  final String title;
  final bool granted;
  final String body;
  final Widget action;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    return SectionCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(icon: icon, background: tileBg, foreground: tileFg),
              const SizedBox(width: 12),
              Expanded(child: Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: c.on))),
              granted
                  ? StatusPill(label: s.on, background: c.pric, foreground: c.onPric)
                  : StatusPill(label: s.off, background: Colors.transparent, foreground: c.onv, border: c.out),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 12),
            child: Text(body, style: TypeScale.bodySmall.copyWith(color: c.onv)),
          ),
          ?extra,
          action,
        ],
      ),
    );
  }
}

/// Mini app with a breathing bubble in the corner.
class _OverlayIllustration extends StatefulWidget {
  const _OverlayIllustration();

  @override
  State<_OverlayIllustration> createState() => _OverlayIllustrationState();
}

class _OverlayIllustrationState extends State<_OverlayIllustration> with SingleTickerProviderStateMixin {
  late final _breathe = AnimationController(vsync: this, duration: Motion.breathe);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    Motion.reducedOf(context) ? _breathe.stop() : _breathe.repeat(reverse: true);
  }

  @override
  void dispose() {
    _breathe.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget bar(double f) => FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: f,
          child: Container(height: 8, decoration: BoxDecoration(color: c.outv, borderRadius: BorderRadius.circular(4))),
        );
    return Container(
      height: 72,
      decoration: BoxDecoration(color: c.sc, borderRadius: BorderRadius.circular(18), border: Border.all(color: c.outv)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [bar(.62), const SizedBox(height: 8), bar(.44), const SizedBox(height: 8), bar(.54)],
            ),
          ),
          PositionedDirectional(
            end: 14,
            top: 8,
            child: AnimatedBuilder(
              animation: _breathe,
              builder: (_, _) {
                final t = Motion.easeInOutSine.transform(_breathe.value);
                return Opacity(
                  opacity: .55 + .4 * t,
                  child: Transform.scale(
                    scale: 1 + .16 * t,
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(colors: [Color(0xCCE8C468), Color(0x00E8C468)], stops: [0, .7]),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          PositionedDirectional(
            end: 22,
            top: 16,
            child: Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Brand.goldLeafLight, Brand.tealHeroStart]),
              ),
              child: const Center(child: StarMark(size: 22, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionResult extends StatelessWidget {
  const _PermissionResult({required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final app = AppScope.of(context);
    return _OnboardingScaffold(
      title: s.almostReady,
      body: s.almostReadyBody,
      onBack: onBack,
      footer: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
        child: Column(
          children: [
            const PageDots(count: 3, index: 2),
            const SizedBox(height: 20),
            SakinaButton(label: s.start, height: 56, expand: true, fontSize: 18, onPressed: app.finishOnboarding),
          ],
        ),
      ),
      children: [
        const SizedBox(height: 4),
        if (app.notificationsGranted)
          SectionCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                IconTile(icon: SIcon.check, background: c.pri, foreground: c.onPri, strokeWidth: 2.4),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.notifications, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: c.on)),
                      Text(s.enabled, style: TextStyle(fontSize: 13, height: 20 / 13, color: c.onv)),
                    ],
                  ),
                ),
                StatusPill(label: s.on, background: c.pric, foreground: c.onPric),
              ],
            ),
          )
        else
          _NotGrantedCard(title: s.notifications, icon: SIcon.bell, onRetry: app.requestNotifications),
        if (app.overlaySupported) ...[
          const SizedBox(height: 12),
          if (app.overlayGranted)
            SectionCard(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  IconTile(icon: SIcon.check, background: c.pri, foreground: c.onPri, strokeWidth: 2.4),
                  const SizedBox(width: 12),
                  Expanded(child: Text(s.displayOver, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: c.on))),
                  StatusPill(label: s.on, background: c.pric, foreground: c.onPric),
                ],
              ),
            )
          else
            _OverlayFallbackCard(onRetry: app.requestOverlay),
        ],
      ],
    );
  }
}

class _NotGrantedCard extends StatelessWidget {
  const _NotGrantedCard({required this.title, required this.icon, required this.onRetry});
  final String title;
  final SIcon icon;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    return SectionCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          IconTile(icon: icon, background: c.sch, foreground: c.onv),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: c.on)),
                Text(s.notYetEnabled, style: TextStyle(fontSize: 13, height: 20 / 13, color: c.onv)),
              ],
            ),
          ),
          SakinaButton(label: s.tryAgain, kind: ButtonKind.text, height: 40, fontSize: 14, onPressed: onRetry),
        ],
      ),
    );
  }
}

class _OverlayFallbackCard extends StatelessWidget {
  const _OverlayFallbackCard({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: c.goldc, borderRadius: BorderRadius.circular(Radii.lg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(icon: SIcon.layers, background: c.goldText, foreground: c.bg),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.displayOver, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: c.onGoldc)),
                    Text(s.notYetEnabled, style: TextStyle(fontSize: 13, height: 20 / 13, color: c.onGoldc)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(s.overlayFallback, style: TypeScale.bodySmall.copyWith(color: c.onGoldc)),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: c.sc, borderRadius: BorderRadius.circular(20), border: Border.all(color: c.outv)),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(gradient: Brand.heroTeal, borderRadius: BorderRadius.circular(11)),
                  child: const Center(child: StarMark(size: 22)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.prayOnProphet, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.on)),
                      Text(s.salawatText, style: TextStyle(fontFamily: Fonts.naskh, fontSize: 17, height: 26 / 17, color: c.onv)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              SakinaButton(
                label: s.tryAgain,
                kind: ButtonKind.outlined,
                foreground: c.onGoldc,
                height: 44,
                fontSize: 15,
                onPressed: onRetry,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(s.enableLaterHint, style: TextStyle(fontSize: 12, height: 18 / 12, color: c.onGoldc))),
            ],
          ),
        ],
      ),
    );
  }
}
