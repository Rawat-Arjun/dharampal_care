import 'package:dharampal_care/app/theme/app_colors.dart';
import 'package:dharampal_care/app/theme/app_spacing.dart';
import 'package:dharampal_care/core/widgets/app_card.dart';
import 'package:dharampal_care/core/widgets/app_notice.dart';
import 'package:flutter/material.dart';

/// Shared centered, scrollable page frame for empty, loading and error states.
///
/// Mirrors the authentication screen layout so state screens stay readable on
/// narrow phones and tablets and respect safe areas.
class _StatusPageLayout extends StatelessWidget {
  const _StatusPageLayout({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({
    required this.icon,
    required this.foregroundColor,
    required this.backgroundColor,
    required this.size,
  });

  final IconData icon;
  final Color foregroundColor;
  final Color backgroundColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      height: 88,
      decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
      child: Icon(icon, size: size, color: foregroundColor),
    );
  }
}

/// Placeholder shown when a patient destination has no content yet.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;

  /// Optional call to action shown below the message.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return _StatusPageLayout(
      children: <Widget>[
        Align(
          child: _StatusIcon(
            icon: icon,
            foregroundColor: AppColors.primary,
            backgroundColor: AppColors.primaryContainer,
            size: 40,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Text(
          title,
          style: textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          message,
          style: textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
        if (action != null) ...<Widget>[
          const SizedBox(height: AppSpacing.xl),
          action!,
        ],
      ],
    );
  }
}

/// Compact empty state for a section that loads independently inside a page.
///
/// Unlike [AppEmptyState], this variant is sized to sit inside an existing
/// scrollable page without taking over the whole screen.
class AppSectionEmpty extends StatelessWidget {
  const AppSectionEmpty({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;

  /// Optional call to action shown below the message.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Align(
            child: Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: AppColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: AppColors.primary),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            style: textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            message,
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          if (action != null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            action!,
          ],
        ],
      ),
    );
  }
}

/// Compact loading state for a section that loads independently inside a page.
class AppSectionLoading extends StatelessWidget {
  const AppSectionLoading({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Semantics(
        liveRegion: true,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Flexible(
              child: Text(
                message,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact error state for a section that loads independently inside a page.
class AppSectionError extends StatelessWidget {
  const AppSectionError({
    super.key,
    required this.title,
    required this.message,
    this.action,
  });

  final String title;
  final String message;

  /// Optional retry action shown below the error notice.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.error_outline, color: AppColors.error),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(title, style: textTheme.titleMedium)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppNotice(message: message, type: AppNoticeType.error),
          if (action != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            action!,
          ],
        ],
      ),
    );
  }
}

/// Full-screen loading state with a progress indicator and status message.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key, required this.message, this.appBar});

  final String message;

  /// Optional app bar for pushed routes that must keep a back action.
  final PreferredSizeWidget? appBar;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: appBar,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Semantics(
              liveRegion: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const CircularProgressIndicator(color: AppColors.primary),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    message,
                    style: textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-screen error state with a title, error notice and action buttons.
///
/// The caller supplies the action buttons so primary retry and secondary
/// actions such as sign out keep the same spacing and ordering everywhere.
class AppErrorState extends StatelessWidget {
  const AppErrorState({
    super.key,
    required this.title,
    required this.message,
    this.messageKey,
    this.icon = Icons.error_outline,
    this.actions = const <Widget>[],
    this.appBar,
  });

  final String title;
  final String message;

  /// Optional key applied to the error notice for tests and semantics.
  final Key? messageKey;
  final IconData icon;
  final List<Widget> actions;

  /// Optional app bar for pushed routes that must keep a back action.
  final PreferredSizeWidget? appBar;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: appBar,
      body: _StatusPageLayout(
        children: <Widget>[
          Align(
            child: _StatusIcon(
              icon: icon,
              foregroundColor: AppColors.error,
              backgroundColor: AppColors.errorContainer,
              size: 44,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            title,
            style: textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppNotice(
            key: messageKey,
            message: message,
            type: AppNoticeType.error,
          ),
          if (actions.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xl),
            for (int index = 0; index < actions.length; index++) ...<Widget>[
              if (index > 0) const SizedBox(height: AppSpacing.md),
              actions[index],
            ],
          ],
        ],
      ),
    );
  }
}
