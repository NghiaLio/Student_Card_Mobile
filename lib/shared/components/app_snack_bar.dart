import 'dart:async';

import 'package:flutter/material.dart';

import 'package:student_card_mobile/core/theme/app_colors.dart';
import 'package:student_card_mobile/core/theme/app_dimensions.dart';
import 'package:student_card_mobile/core/theme/app_text_styles.dart';

enum AppFlushbarType {
  success,
  error,
  warning,
  info,
}

/// Top slide-down flushbar notification modeled after mPOS `BaseFlushbar`,
/// implemented with Flutter's built-in [OverlayEntry] so it requires no extra
/// packages and never interferes with `GoRouter` navigation stacks.
abstract final class AppFlushbar {
  static OverlayEntry? _activeEntry;
  static VoidCallback? _dismissActive;

  static void show(
    BuildContext context, {
    required String message,
    String? title,
    AppFlushbarType type = AppFlushbarType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    dismiss();

    final (Color accent, IconData icon) = switch (type) {
      AppFlushbarType.success => (AppColors.success, Icons.check_circle_rounded),
      AppFlushbarType.error => (AppColors.error, Icons.error_rounded),
      AppFlushbarType.warning => (
        AppColors.warning,
        Icons.warning_amber_rounded,
      ),
      AppFlushbarType.info => (AppColors.secondary, Icons.info_rounded),
    };

    late final OverlayEntry entry;
    void removeEntry() {
      if (_activeEntry == entry) {
        _activeEntry = null;
        _dismissActive = null;
      }
      if (entry.mounted) {
        entry.remove();
      }
    }

    entry = OverlayEntry(
      builder: (_) => _TopFlushbarWidget(
        message: message,
        title: title,
        accent: accent,
        icon: icon,
        duration: duration,
        onDismissed: removeEntry,
        onRegisterDismiss: (fn) => _dismissActive = fn,
      ),
    );

    _activeEntry = entry;
    overlay.insert(entry);
  }

  static void dismiss() {
    final activeDismiss = _dismissActive;
    _dismissActive = null;
    if (activeDismiss != null) {
      activeDismiss();
      return;
    }
    final entry = _activeEntry;
    _activeEntry = null;
    if (entry != null && entry.mounted) {
      entry.remove();
    }
  }

  static void showSuccess(
    BuildContext context,
    String message, {
    String? title,
    Duration? duration,
  }) => show(
    context,
    message: message,
    title: title,
    type: AppFlushbarType.success,
    duration: duration ?? const Duration(seconds: 2),
  );

  static void showError(
    BuildContext context,
    String message, {
    String? title,
    Duration? duration,
  }) => show(
    context,
    message: message,
    title: title,
    type: AppFlushbarType.error,
    duration: duration ?? const Duration(seconds: 3),
  );

  static void showWarning(
    BuildContext context,
    String message, {
    String? title,
    Duration? duration,
  }) => show(
    context,
    message: message,
    title: title,
    type: AppFlushbarType.warning,
    duration: duration ?? const Duration(seconds: 3),
  );

  static void showInfo(
    BuildContext context,
    String message, {
    String? title,
    Duration? duration,
  }) => show(
    context,
    message: message,
    title: title,
    duration: duration ?? const Duration(seconds: 2),
  );
}

/// Keeps the existing `showAppSnackBar` API across all call sites while
/// rendering notifications as a top slide-down flushbar.
void showAppSnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
  bool isSuccess = false,
  Duration? duration,
}) {
  final type = isError
      ? AppFlushbarType.error
      : (isSuccess ? AppFlushbarType.success : AppFlushbarType.info);
  AppFlushbar.show(
    context,
    message: message,
    type: type,
    duration: duration ?? const Duration(seconds: 3),
  );
}

class _TopFlushbarWidget extends StatefulWidget {
  const _TopFlushbarWidget({
    required this.message,
    required this.accent,
    required this.icon,
    required this.duration,
    required this.onDismissed,
    required this.onRegisterDismiss,
    this.title,
  });

  final String message;
  final String? title;
  final Color accent;
  final IconData icon;
  final Duration duration;
  final VoidCallback onDismissed;
  final ValueChanged<VoidCallback> onRegisterDismiss;

  @override
  State<_TopFlushbarWidget> createState() => _TopFlushbarWidgetState();
}

class _TopFlushbarWidgetState extends State<_TopFlushbarWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
    reverseDuration: const Duration(milliseconds: 200),
  );
  late final Animation<Offset> _offset = Tween<Offset>(
    begin: const Offset(0, -1),
    end: Offset.zero,
  ).animate(
    CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    ),
  );
  Timer? _timer;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    widget.onRegisterDismiss(_closeImmediately);
    unawaited(_controller.forward());
    _timer = Timer(widget.duration, _dismissAnimated);
  }

  void _closeImmediately() {
    _timer?.cancel();
    if (_closing) return;
    _closing = true;
    widget.onDismissed();
  }

  Future<void> _dismissAnimated() async {
    _timer?.cancel();
    if (_closing || !mounted) return;
    _closing = true;
    await _controller.reverse();
    if (mounted) widget.onDismissed();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = Color.lerp(AppColors.surface, widget.accent, 0.08)!;
    final displayText = widget.title != null && widget.title!.trim().isNotEmpty
        ? '${widget.title}: ${widget.message}'
        : widget.message;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingLg,
            vertical: AppDimensions.spacingSm,
          ),
          child: SlideTransition(
            position: _offset,
            child: Dismissible(
              key: ValueKey<String>('flushbar_${widget.message}_${widget.hashCode}'),
              direction: DismissDirection.up,
              onDismissed: (_) => _closeImmediately(),
              child: Material(
                color: Colors.transparent,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                    border: Border.all(
                      color: widget.accent.withValues(alpha: 0.35),
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: AppColors.onBackground.withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.spacingLg,
                      vertical: AppDimensions.spacingMd,
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          widget.icon,
                          color: widget.accent,
                          size: AppDimensions.iconSize,
                        ),
                        const SizedBox(width: AppDimensions.spacingSm),
                        Expanded(
                          child: Text(
                            displayText,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.labelLg.copyWith(
                              color: widget.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
