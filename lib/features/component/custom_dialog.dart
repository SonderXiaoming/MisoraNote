import 'dart:async';

import 'package:flutter/material.dart';

class LoadingDialog extends StatelessWidget {
  final String title;
  const LoadingDialog({super.key, required this.title});

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    Future<T?>? task,
    bool autoClose = true,
  }) async {
    BuildContext? dialogContext;
    // 显示弹窗
    showDialog<T>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext ctx) {
        dialogContext = ctx; // 保存弹窗的上下文
        return LoadingDialog(title: title);
      },
    );
    // 执行任务
    try {
      final result = await task;
      // 任务完成，关闭弹窗
      if (autoClose && dialogContext != null && dialogContext!.mounted) {
        Navigator.of(dialogContext!).pop(result);
      }
      return result;
    } catch (e) {
      // 出错时关闭弹窗
      if (dialogContext != null && dialogContext!.mounted) {
        Navigator.of(dialogContext!).pop();
      }
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Row(
        children: [
          CircularProgressIndicator(
            color: Theme.of(context).colorScheme.primary,
          ),
          SizedBox(width: 16),
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class ProgressDialog extends StatelessWidget {
  final String title;
  final double progress;
  final String? message;
  final VoidCallback? onCancel;
  final bool canCancel;

  const ProgressDialog({
    super.key,
    required this.title,
    required this.progress,
    this.message,
    this.onCancel,
    this.canCancel = false,
  });

  /// 显示进度弹窗的工具方法
  static Future<T> show<T>(
    BuildContext context, {
    required String title,
    VoidCallback? onCancel,
    required Future<T> Function(
      void Function(double progress, String? message) updateProgress,
      VoidCallback disableCancellation,
    )
    task,
  }) async {
    final state = ValueNotifier<(double, String?, bool)>((
      0.0,
      null,
      onCancel != null,
    ));
    void disableCancellation() {
      final (progress, message, _) = state.value;
      state.value = (progress, message, false);
    }

    final navigator = Navigator.of(context, rootNavigator: true);
    final route = DialogRoute<T>(
      context: context,
      themes: InheritedTheme.capture(from: context, to: navigator.context),
      barrierDismissible: false,
      builder: (context) => PopScope<T>(
        canPop: false,
        child: ValueListenableBuilder(
          valueListenable: state,
          builder: (context, value, _) => ProgressDialog(
            title: title,
            progress: value.$1,
            message: value.$2,
            canCancel: value.$3,
            onCancel: onCancel == null
                ? null
                : () {
                    if (!state.value.$3) return;
                    disableCancellation();
                    onCancel();
                  },
          ),
        ),
      ),
    );
    unawaited(navigator.push(route));

    try {
      return await task(
        (progress, message) =>
            state.value = (progress, message, state.value.$3),
        disableCancellation,
      );
    } finally {
      if (route.isActive) navigator.removeRoute(route);
      state.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(
              Theme.of(context).colorScheme.primary,
            ),
          ),
          SizedBox(height: 16),
          Text(
            message ?? '${(progress * 100).toStringAsFixed(1)}%',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
      actions: [
        if (onCancel != null)
          TextButton(
            onPressed: canCancel ? onCancel : null,
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
      ],
    );
  }
}
