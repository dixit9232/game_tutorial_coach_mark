import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';

import '../controller/game_tutorial_controller.dart';
import '../models/game_tutorial_config.dart';
import '../models/game_tutorial_graphics.dart';
import '../models/game_tutorial_step.dart';
import '../theme/game_tutorial_theme.dart';

typedef _Position = GameTutorialTooltipPosition;

enum TutorialSlot { tooltip, diagnostics }

/// Measure the tooltip first so diagnostics never move the controls.
class TooltipLayout extends MultiChildLayoutDelegate {
  TooltipLayout(
    this.target,
    this.padding,
    this.step,
    this.maxWidth, {
    this.panelAlignment = Alignment.topRight,
    this.debugBounds = Rect.zero,
  });

  final Alignment panelAlignment;
  final Rect debugBounds;
  final double maxWidth;
  final Rect target;
  final EdgeInsets padding;
  final GameTutorialStep step;
  Rect _safe(Size s) {
    final r = padding.deflateRect(Offset.zero & s);
    return r.shortestSide > 32 ? r.deflate(12) : Offset.zero & s;
  }

  Rect _area(Size size) {
    final r = _safe(size);
    if (target.isEmpty ||
        step.tooltipPosition == _Position.center ||
        step.positionBuilder != null) {
      return r;
    }
    final areas = {
      _Position.below: Rect.fromLTRB(
        r.left,
        target.bottom + 14,
        r.right,
        r.bottom,
      ),
      _Position.above: Rect.fromLTRB(r.left, r.top, r.right, target.top - 14),
      _Position.right: Rect.fromLTRB(
        target.right + 14,
        r.top,
        r.right,
        r.bottom,
      ),
      _Position.left: Rect.fromLTRB(r.left, r.top, target.left - 14, r.bottom),
    };
    double score(Rect a) =>
        math.min(a.width, maxWidth) * math.min(a.height, 260.0);
    Rect? best;
    for (final entry in areas.entries) {
      final a = entry.value.intersect(r);
      if (a.width < math.min(205, r.width) || a.height < 72) continue;
      if (step.tooltipPosition == entry.key) return a;
      if (best == null || score(a) > score(best)) best = a;
    }
    return best ?? r;
  }

  Rect _layoutTooltip(Size size) {
    final a = _area(size);
    final childSize = layoutChild(
      TutorialSlot.tooltip,
      BoxConstraints.tightFor(width: math.min(a.width, maxWidth))
          .copyWith(maxHeight: a.height),
    );
    final preferred =
        step.positionBuilder?.call(size, childSize, target) ??
        a.center - childSize.center(Offset.zero);
    final offset = Offset(
      preferred.dx.clamp(a.left, math.max(a.left, a.right - childSize.width)),
      preferred.dy.clamp(a.top, math.max(a.top, a.bottom - childSize.height)),
    );
    positionChild(TutorialSlot.tooltip, offset);
    return offset & childSize;
  }

  @override
  void performLayout(Size size) {
    final tooltip = hasChild(TutorialSlot.tooltip)
        ? _layoutTooltip(size)
        : Rect.zero;
    if (!hasChild(TutorialSlot.diagnostics)) return;

    final safe = padding.deflateRect(Offset.zero & size);
    final area = safe.shortestSide > 12 ? safe.deflate(6) : Offset.zero & size;
    final slot = _panelSlot(area, tooltip);
    final panel = layoutChild(
      TutorialSlot.diagnostics,
      BoxConstraints.loose(slot.size),
    );
    positionChild(
      TutorialSlot.diagnostics,
      panelAlignment.inscribe(panel, slot).topLeft,
    );
  }

  // Keep full-width and full-height strips. With two obstacles there are
  // at most sixteen candidates, independent of the number of targets.
  Rect _panelSlot(Rect area, Rect tooltip) {
    var slots = [area];
    for (final obstacle in [tooltip, debugBounds]) {
      if (obstacle.isEmpty) continue;
      final blocked = obstacle.inflate(6);
      final next = <Rect>[];
      for (final r in slots) {
        if (!r.overlaps(blocked)) {
          next.add(r);
          continue;
        }
        if (r.left < blocked.left) {
          next.add(Rect.fromLTRB(r.left, r.top, blocked.left, r.bottom));
        }
        if (r.right > blocked.right) {
          next.add(Rect.fromLTRB(blocked.right, r.top, r.right, r.bottom));
        }
        if (r.top < blocked.top) {
          next.add(Rect.fromLTRB(r.left, r.top, r.right, blocked.top));
        }
        if (r.bottom > blocked.bottom) {
          next.add(Rect.fromLTRB(r.left, blocked.bottom, r.right, r.bottom));
        }
      }
      // A full-board target can leave no free space. Keep the tooltip clear.
      if (next.isNotEmpty) slots = next;
    }

    final anchor = panelAlignment.withinRect(area);
    // Favor a readable panel, then the requested corner among equal fits.
    double fit(Rect r) =>
        math.min(1.0, math.min(r.width / 232, r.height / 180));
    double distance(Rect r) =>
        (panelAlignment.withinRect(r) - anchor).distanceSquared;
    return slots.reduce(
      (a, b) =>
          fit(b) > fit(a) || (fit(a) == fit(b) && distance(b) < distance(a))
          ? b
          : a,
    );
  }

  @override
  bool shouldRelayout(TooltipLayout old) =>
      panelAlignment != old.panelAlignment ||
      debugBounds != old.debugBounds ||
      maxWidth != old.maxWidth ||
      target != old.target ||
      padding != old.padding ||
      step != old.step;
}

Widget _control(
  BuildContext context,
  GameTutorialGraphics graphics,
  GameTutorialTheme theme,
  GameTutorialButton role,
  String label,
  VoidCallback action, {
  bool primary = false,
}) {
  final child = _Button(theme, label, action, primary: primary);
  return graphics.buttonBuilder?.call(context, role, label, action, child) ??
      child;
}

class TutorialTooltip extends StatelessWidget {
  const TutorialTooltip({
    super.key,
    required this.controller,
    required this.theme,
    required this.reduced,
  });
  final GameTutorialController controller;
  final GameTutorialTheme theme;
  final bool reduced;
  @override
  Widget build(BuildContext context) {
    final c = controller, s = c.currentStep, config = c.config;
    final labels = config.labels;
    final color = theme.tooltipTextColor;
    final progress =
        labels.progress?.call(c.currentIndex + 1, c.stepCount) ??
        '${c.currentIndex + 1} / ${c.stepCount}';
    final state = GameTutorialStepState(
      stepIndex: c.currentIndex,
      stepCount: c.stepCount,
    );
    if (s.customTooltipBuilder != null) {
      return s.customTooltipBuilder!(context, state);
    }
    final manual =
        s.showNext ?? s.interaction == GameTutorialInteraction.demonstration;
    final graphics = c.graphics;
    Widget buildProgress() {
      final child = Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                height: 6,
                child: ColoredBox(
                  color: color.withValues(alpha: .16),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      heightFactor: 1,
                      widthFactor: c.progress.value,
                      child: ColoredBox(color: theme.primaryColor),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 110),
            child: Text(
              progress,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
        ],
      );
      return graphics.progressBuilder?.call(
            context,
            c.currentIndex + 1,
            c.stepCount,
            progress,
            child,
          ) ??
          child;
    }

    final card = Semantics(
      container: true,
      liveRegion: true,
      child: _Card(
        theme: theme,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (s.showProgress ?? config.enableProgressIndicator)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: buildProgress(),
              ),
            if (s.icon != null) s.icon!,
            Text(
              s.title,
              style: TextStyle(
                color: color,
                fontSize: 21,
                fontWeight: FontWeight.w900,
              ).merge(theme.titleStyle),
            ),
            if (s.subtitle != null)
              Text(
                s.subtitle!,
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
            const SizedBox(height: 6),
            Text(
              reduced
                  ? s.reducedMotionDescription ?? s.description
                  : s.description,
              style: TextStyle(
                color: color,
                height: 1.35,
                fontSize: 16,
              ).merge(theme.bodyStyle),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                runSpacing: 4,
                children: [
                  if (s.showSkip ?? config.enableSkipButton)
                    _control(
                      context,
                      graphics,
                      theme,
                      GameTutorialButton.skip,
                      labels.skip,
                      () async {
                        final revision = c.revision;
                        if ((await config.confirmSkip?.call() ?? true) &&
                            context.mounted &&
                            revision == c.revision) {
                          c.skip();
                        }
                      },
                    ),
                  if ((s.showBack ?? config.enableBackButton) && c.hasPrevious)
                    _control(
                      context,
                      graphics,
                      theme,
                      GameTutorialButton.back,
                      labels.back,
                      c.previous,
                    ),
                  if (s.customAction != null) s.customAction!,
                  if (manual)
                    _control(
                      context,
                      graphics,
                      theme,
                      c.currentIndex == c.stepCount - 1
                          ? GameTutorialButton.finish
                          : GameTutorialButton.next,
                      c.currentIndex == c.stepCount - 1
                          ? labels.finish
                          : labels.next,
                      c.next,
                      primary: true,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    return graphics.tooltipBuilder?.call(context, card) ?? card;
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.theme, required this.child});
  final GameTutorialTheme theme;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: theme.tooltipPadding,
    decoration: BoxDecoration(
      color: theme.tooltipColor,
      borderRadius: BorderRadius.circular(theme.cornerRadius),
      boxShadow: theme.shadows,
    ),
    child: child,
  );
}

class _Button extends StatefulWidget {
  const _Button(this.theme, this.label, this.action, {this.primary = false});
  final GameTutorialTheme theme;
  final String label;
  final VoidCallback action;
  final bool primary;
  @override
  State<_Button> createState() => _ButtonState();
}

class _ButtonState extends State<_Button> {
  bool focused = false;
  @override
  Widget build(BuildContext context) {
    final t = widget.theme;
    final ink = widget.primary
        ? (t.primaryColor.computeLuminance() > .18
              ? const Color(0xff000000)
              : const Color(0xffffffff))
        : t.tooltipTextColor;
    return Semantics(
      button: true,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.enter): widget.action,
          const SingleActivator(LogicalKeyboardKey.space): widget.action,
        },
        child: FocusableActionDetector(
          autofocus: widget.primary,
          mouseCursor: SystemMouseCursors.click,
          onShowFocusHighlight: (v) => setState(() => focused = v),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.action,
            child: Container(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              decoration: BoxDecoration(
                color: widget.primary ? t.primaryColor : null,
                borderRadius: BorderRadius.circular(t.buttonRadius),
                border: Border.all(
                  width: 2,
                  color: focused ? ink : const Color(0x00000000),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  widget.label,
                  style: TextStyle(
                    color: ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ).merge(t.buttonStyle),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CompletionPanel extends StatelessWidget {
  const CompletionPanel({
    super.key,
    required this.controller,
    required this.theme,
  });
  final GameTutorialController controller;
  final GameTutorialTheme theme;
  @override
  Widget build(BuildContext context) {
    final config = controller.config;
    final graphics = controller.graphics;
    final child = ColoredBox(
      color: const Color(0xaa000000),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: _Card(
              theme: theme,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (config.completionTitle != null)
                    Text(
                      config.completionTitle!,
                      style: TextStyle(
                        color: theme.tooltipTextColor,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  const SizedBox(height: 16),
                  _control(
                    context,
                    graphics,
                    theme,
                    GameTutorialButton.close,
                    config.labels.close,
                    controller.closeCompletion,
                    primary: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    final builder = graphics.completionBuilder;
    if (builder == null) return child;
    return Stack(
      fit: StackFit.expand,
      children: [
        const AbsorbPointer(child: SizedBox.expand()),
        builder(context, controller.closeCompletion, child),
      ],
    );
  }
}
