import 'package:flutter/widgets.dart';
import 'package:flutter_dynamic_tabs/flutter_dynamic_tabs.dart';

/// Bridges a [DynamicTabsController]'s [ChangeNotifier] to a
/// [ValueListenable] so widgets can observe the active identifier without
/// rebuilding the entire controller.
extension ActiveIdentifierNotifier on DynamicTabsController {
  ValueListenable<String> get activeIdentifierNotifier =>
      _ActiveIdentifierNotifier(this);
}

class _ActiveIdentifierNotifier extends ChangeNotifier
    implements ValueListenable<String> {
  _ActiveIdentifierNotifier(this._controller) {
    _controller.addListener(_notify);
  }

  final DynamicTabsController _controller;
  bool _disposed = false;
  final Set<VoidCallback> _listeners = {};

  @override
  String get value => _controller.activeIdentifier;

  @override
  void addListener(VoidCallback listener) => _listeners.add(listener);

  @override
  void removeListener(VoidCallback listener) => _listeners.remove(listener);

  void _notify() {
    if (_disposed) return;
    for (final listener in _listeners.toList()) {
      listener();
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _controller.removeListener(_notify);
    _listeners.clear();
    super.dispose();
  }
}
