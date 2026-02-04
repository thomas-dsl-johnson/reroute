import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class HorizontalTimePicker extends StatefulWidget {
  final double currentTime;
  final ValueChanged<double> onTimeChanged;
  final VoidCallback? onTimeChangeEnd;
  final bool isEnabled;

  const HorizontalTimePicker({
    super.key,
    required this.currentTime,
    required this.onTimeChanged,
    this.onTimeChangeEnd,
    this.isEnabled = true,
  });

  @override
  State<HorizontalTimePicker> createState() => HorizontalTimePickerState();
}

class HorizontalTimePickerState extends State<HorizontalTimePicker>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late ScrollController _scrollController;
  
  bool _isVisible = false;
  Timer? _snapTimer;
  final double _itemWidth = 60.0;
  final List<int> _timeValues = [0, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 60];

  @override
  void initState() {
    super.initState();
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    // Initialize scroll controller with simple initial offset
    _scrollController = ScrollController(initialScrollOffset: 0);
    _scrollController.addListener(_onScroll);
    
    // Auto-show the picker when enabled
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.isEnabled && mounted) {
        show();
        // Simple centering after widget is built
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted && _scrollController.hasClients) {
            final initialIndex = _timeValues.indexOf(widget.currentTime.toInt());
            final validIndex = initialIndex >= 0 ? initialIndex : 0;
            final targetOffset = validIndex * _itemWidth;
            
            _scrollController.animateTo(
              targetOffset,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _snapTimer?.cancel();
    _scrollController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!widget.isEnabled || !mounted || !_scrollController.hasClients) return;
    
    // Simple calculation using scroll position and item width
    final scrollOffset = _scrollController.offset;
    final centerIndex = (scrollOffset / _itemWidth).round().clamp(0, _timeValues.length - 1);
    final newTime = _timeValues[centerIndex].toDouble();
    
    if (newTime != widget.currentTime) {
      // Provide haptic feedback when time value changes
      HapticFeedback.selectionClick();
      widget.onTimeChanged(newTime);
    }
    
    // Cancel any existing snap timer
    _snapTimer?.cancel();
    
    // Start a new timer to auto-snap after scrolling stops
    _snapTimer = Timer(const Duration(milliseconds: 100), () {
      if (mounted) {
        _snapToNearest();
      }
    });
  }

  void show() {
    if (!_isVisible) {
      setState(() => _isVisible = true);
      _fadeController.forward();
    }
  }

  void hide() {
    if (_isVisible) {
      _fadeController.reverse().then((_) {
        if (mounted) {
          setState(() => _isVisible = false);
        }
      });
    }
  }

  void _snapToNearest() {
    if (!_scrollController.hasClients) return;
    
    // Simple snap calculation
    final scrollOffset = _scrollController.offset;
    final centerIndex = (scrollOffset / _itemWidth).round().clamp(0, _timeValues.length - 1);
    final targetOffset = centerIndex * _itemWidth;
    
    // Only snap if we're not too close to avoid excessive snapping
    if ((targetOffset - scrollOffset).abs() > 2.0) {
      _scrollController.animateTo(
        targetOffset,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
    
    widget.onTimeChangeEnd?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      padding: const EdgeInsets.symmetric(
        vertical: AppTheme.spacingS,
        horizontal: AppTheme.spacingXS,
      ),
      child: Column(
        children: [
          Text(
            widget.isEnabled 
                ? 'How much spare time do you have?'
                : 'Enter destinations to set spare time',
            style: AppTheme.bodyLarge.copyWith(
              color: Colors.white70, // Keep text at same opacity regardless of enabled state
            ),
          ),
          const SizedBox(height: 4),
          _buildScrollablePicker(),
        ],
      ),
    );
  }

  Widget _buildScrollablePicker() {
    return Expanded(
      child: Stack(
        children: [
          // Scrollable time values
          NotificationListener<ScrollEndNotification>(
            onNotification: (notification) {
              _snapToNearest();
              return true;
            },
            child: ListView.builder(
              controller: _scrollController,
              scrollDirection: Axis.horizontal,
              physics: widget.isEnabled 
                  ? const ClampingScrollPhysics()
                  : const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: math.max(0, (MediaQuery.of(context).size.width / 2) - (_itemWidth / 2)),
              ),
              itemCount: _timeValues.length,
              itemBuilder: (context, index) {
                return _buildTimeItem(_timeValues[index], index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeItem(int timeValue, int index) {
    // Simple implementation without complex animations
    final isSelected = widget.currentTime.toInt() == timeValue;
        
        return SizedBox(
          width: _itemWidth,
                child: Container(
                  width: _itemWidth,
          height: 50,
                  alignment: Alignment.center,
                  child: Text(
                    timeValue == 0 ? '0' : timeValue.toString(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: widget.isEnabled 
                  ? (isSelected ? Colors.white : Colors.white.withValues(alpha: 0.6))
                  : (isSelected ? Colors.white.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.3)),
              fontSize: isSelected ? 28 : 20,
              fontWeight: isSelected ? FontWeight.w900 : FontWeight.w400,
              height: 1.2,
              ),
            ),
          ),
    );
  }
} 