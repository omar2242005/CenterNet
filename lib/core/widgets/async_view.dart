import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../state/view_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'app_button.dart';
import '../theme/app_palette.dart';

/// صندوق الحالات الأربع لأي شاشة بيانات: تحميل · فارغ · خطأ مع إعادة محاولة · نجاح.
///
/// ```dart
/// AsyncView<List<Student>>(
///   state: state,
///   onRetry: cubit.load,
///   emptyMessage: l10n.noStudents,
///   builder: (context, students) => StudentsList(students),
/// )
/// ```
class AsyncView<T> extends StatefulWidget {
  const AsyncView({
    super.key,
    required this.state,
    required this.builder,
    this.onRetry,
    this.onRefresh,
    this.emptyMessage,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyAction,
  });

  final ViewState<T> state;

  /// بيتبني في حالة النجاح بس.
  final Widget Function(BuildContext context, T data) builder;

  /// لو موجود بيظهر زر "إعادة المحاولة" في حالة الخطأ.
  final VoidCallback? onRetry;

  /// لو موجود الشاشة بتدعم السحب للتحديث (pull to refresh). عادةً `cubit.load`.
  /// بنسيب القايمة ظاهرة أثناء التحديث بدل ما تتبدل بدوّامة التحميل.
  final Future<void> Function()? onRefresh;

  /// رسالة الحالة الفاضية (من arb). الافتراضي رسالة عامة.
  final String? emptyMessage;
  final IconData emptyIcon;

  /// زر اختياري تحت الرسالة الفاضية (مثلًا "إضافة طالب").
  final Widget? emptyAction;

  @override
  State<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends State<AsyncView<T>> {
  Widget? _lastSuccess;
  bool _refreshing = false;

  Future<void> _refresh() async {
    _refreshing = true;
    try {
      await widget.onRefresh!();
    } finally {
      _refreshing = false;
      if (mounted) setState(() {});
    }
  }

  Widget _content(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canRefresh = widget.onRefresh != null;
    return switch (widget.state) {
      ViewLoading() =>
        canRefresh && _refreshing && _lastSuccess != null
            ? _lastSuccess!
            : Center(
                child: Semantics(
                  label: l10n.loading,
                  child: const CircularProgressIndicator(),
                ),
              ),
      ViewEmpty() => _MessageView(
        icon: widget.emptyIcon,
        message: widget.emptyMessage ?? l10n.emptyDefault,
        action: widget.emptyAction,
        scrollable: canRefresh,
      ),
      ViewFailed(:final failure) => _MessageView(
        icon: Icons.error_outline,
        iconColor: AppColors.error,
        message: failure.message,
        scrollable: canRefresh,
        action: widget.onRetry == null
            ? null
            : AppButton(
                label: l10n.retry,
                icon: Icons.refresh,
                variant: AppButtonVariant.secondary,
                expand: false,
                onPressed: widget.onRetry,
              ),
      ),
      ViewSuccess(:final data) => _lastSuccess = widget.builder(context, data),
    };
  }

  @override
  Widget build(BuildContext context) {
    final content = _content(context);
    if (widget.onRefresh == null) return content;
    // الـ ListView جوه الـ builder بياخد AlwaysScrollable من الـ ScrollConfiguration
    // فالسحب بيشتغل حتى لو القايمة قصيرة.
    return RefreshIndicator.adaptive(
      onRefresh: _refresh,
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          physics: const AlwaysScrollableScrollPhysics().applyTo(
            ScrollConfiguration.of(context).getScrollPhysics(context),
          ),
        ),
        child: content,
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView({
    required this.icon,
    required this.message,
    this.iconColor,
    this.action,
    this.scrollable = false,
  });

  final IconData icon;
  final Color? iconColor;
  final String message;
  final Widget? action;

  /// بيملا الشاشة وقابل للسحب (لو الشاشة بتدعم التحديث).
  final bool scrollable;

  Widget _column(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 56,
            color: iconColor ?? context.palette.textSecondary,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (action != null) ...[
            const SizedBox(height: AppSpacing.md),
            action!,
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!scrollable) {
      return Center(child: SingleChildScrollView(child: _column(context)));
    }
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Center(child: _column(context)),
        ),
      ),
    );
  }
}
