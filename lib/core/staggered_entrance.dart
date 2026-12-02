import 'dart:async';
import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// Staggered list entrance that replays in BOTH scroll directions.
///
/// The animation triggers when an item first becomes visible and RESETS
/// when it leaves the viewport, so scrolling up replays it per item —
/// items never appear as one solid block. Fade + small upward slide,
/// 260ms, easeOutCubic, with a small per-index delay (capped at 300ms).
///
/// [group] must be unique per list on screen (different routes stay in the
/// widget tree while navigating), so two lists never share a detector key.
class StaggeredItem extends StatefulWidget {
  final int index;
  final String group;
  final Widget child;

  const StaggeredItem({
    super.key,
    required this.index,
    this.group = 'list',
    required this.child,
  });

  @override
  State<StaggeredItem> createState() => _StaggeredItemState();
}

class _StaggeredItemState extends State<StaggeredItem> {
  bool _visible = false;
  bool _scheduled = false;

  void _onVisibilityChanged(VisibilityInfo info) {
    if (info.visibleFraction > 0.05) {
      if (!_visible && !_scheduled) {
        _scheduled = true;
        final delay = Duration(milliseconds: (widget.index * 60).clamp(0, 300));
        Timer(delay, () {
          if (!mounted) return;
          _scheduled = false;
          setState(() => _visible = true);
        });
      }
    } else if (info.visibleFraction == 0 && _visible) {
      setState(() => _visible = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key('stagger-${widget.group}-${widget.index}'),
      onVisibilityChanged: _onVisibilityChanged,
      child: AnimatedOpacity(
        opacity: _visible ? 1 : 0,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
        child: AnimatedSlide(
          offset: _visible ? Offset.zero : const Offset(0, 0.12),
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          child: widget.child,
        ),
      ),
    );
  }
}
