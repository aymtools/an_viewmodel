part of 'view_model.dart';

/// 稳定抛出ViewModel状态异常的错误
Never _throwViewModelClearedError() {
  throw StateError('ViewModel is cleared');
}

extension ViewModelExt on ViewModel {
  /// 添加一个自动清理的回调
  void onDispose(void Function() onDispose) {
    makeLiveCancellable(weakRef: false).onCancel.then((_) => onDispose());
  }

  /// 生成一个基于viewModel生命周期的cancellable
  /// - 默认强关联
  Cancellable makeCloseable() => makeLiveCancellable(weakRef: false);

  /// 生成一个基于viewModel生命周期的cancellable
  Cancellable makeLiveCancellable({Cancellable? other, bool weakRef = true}) {
    return _cancellable.makeCancellable(
        father: other, infectious: false, weakRef: weakRef);
  }

  /// 判断当前 viewmodel isCleared
  bool get isCleared => _cancellable.isUnavailable;

  /// 使用宿主的[lifecycle]，
  /// 推荐使用[lifecycle]后不要持有引用，用完即弃
  T useHostLifecycle<T>(
      {required T Function(Lifecycle) block,
      T Function() onCleared = _throwViewModelClearedError}) {
    if (isCleared) return onCleared();
    final lifecycle = _hostLifecycle?.target?.call() ?? _lifecycle?.target;
    if (lifecycle == null) return onCleared();
    return block(lifecycle);
  }
}
