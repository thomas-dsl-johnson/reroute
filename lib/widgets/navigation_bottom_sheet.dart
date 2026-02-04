import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/navigation_service.dart';
import '../theme/app_theme.dart';

class NavigationBottomSheet extends StatefulWidget {
  final NavigationInstruction? currentInstruction;
  final List<NavigationInstruction> upcomingInstructions;
  final VoidCallback? onStop;
  final VoidCallback? onComplete;
  final VoidCallback? onStart;
  final bool isNavigationStarted;
  final bool isLoadingOSMData;

  const NavigationBottomSheet({
    super.key,
    this.currentInstruction,
    this.upcomingInstructions = const [],
    this.onStop,
    this.onComplete,
    this.onStart,
    this.isNavigationStarted = false,
    this.isLoadingOSMData = false,
  });

  @override
  State<NavigationBottomSheet> createState() => _NavigationBottomSheetState();
}

class _NavigationBottomSheetState extends State<NavigationBottomSheet>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<double> _slideAnimation;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _slideAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    HapticFeedback.lightImpact();
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _slideController.forward();
      } else {
        _slideController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _slideAnimation,
      builder: (context, child) {
        final screenHeight = MediaQuery.of(context).size.height;
        final collapsedHeight = 80.0;
        final maxExpandedHeight = screenHeight - 250; // Leave more space at top
        final expandedHeight = math.min(screenHeight * 0.4, maxExpandedHeight);
        final currentHeight = collapsedHeight + 
            (expandedHeight - collapsedHeight) * _slideAnimation.value;

        return Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: math.min(currentHeight, screenHeight - 100), // Safety constraint
                      child: GestureDetector(
              onTap: _toggleExpanded,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildDragHandle(),
                  _buildCurrentInstruction(),
                  Expanded(
                    child: AnimatedBuilder(
                      animation: _slideAnimation,
                      builder: (context, childWidget) {
                        // Hide content if animation value is below 0.35 (mostly collapsed)
                        // or if fully collapsed and not in the process of expanding.
                        if (_slideAnimation.value < 0.35 || (_slideAnimation.value == 0.0 && !_isExpanded)) {
                          return const SizedBox.shrink();
                        }
                        // Keep the Opacity and ClipRect for smooth transition and safety
                        return Opacity(
                          opacity: _slideAnimation.value,
                          child: ClipRect(
                            child: childWidget!,
                          ),
                        );
                      },
                      child: _buildExpandedContentLayout(), 
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDragHandle() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(top: 8),
      width: _isExpanded ? 50 : 40,
      height: 4,
      decoration: BoxDecoration(
        color: _isExpanded ? Colors.grey[400] : Colors.grey[300],
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildCurrentInstruction() {
    final instruction = widget.currentInstruction;

    // Show start button when navigation not started
    if (!widget.isNavigationStarted) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            // Route icon with loading animation
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              child: widget.isLoadingOSMData
                  ? SizedBox(
                      key: const ValueKey('loading'),
                      width: 36,
                      height: 36,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppTheme.primaryMedium.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Center(
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryMedium),
                            ),
                          ),
                        ),
                      ),
                    )
                  : Container(
                      key: const ValueKey('route'),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryMedium,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Icon(
                        Icons.route,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
            ),
            const SizedBox(width: 10),
            
            // Ready text with animation
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 400),
                child: Column(
                  key: ValueKey(widget.isLoadingOSMData),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.isLoadingOSMData
                          ? 'Loading street data...'
                          : 'Ready to navigate',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      widget.isLoadingOSMData
                          ? 'Getting real street names for navigation'
                          : _isExpanded ? 'Tap to close route details' : 'Tap to view route details',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            
            // Start button with disabled state during loading
            AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: widget.isLoadingOSMData ? 0.5 : 1.0,
              child: ElevatedButton(
                onPressed: widget.isLoadingOSMData ? null : widget.onStart != null ? () {
                  HapticFeedback.mediumImpact();
                  widget.onStart!();
                } : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryMedium,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.play_arrow, size: 14),
                    SizedBox(width: 3),
                    Text('Start', style: TextStyle(fontSize: 12)),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Show navigation instruction when started
    if (instruction == null) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Text('No navigation instructions available'),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          // Turn icon
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.primaryMedium,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              instruction.icon,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          
          // Instruction details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  instruction.instruction,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Row(
                  children: [
                    if (instruction.distanceMeters > 0) ...[
                      Text(
                        'in ${instruction.distanceText}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 3,
                        height: 3,
                        decoration: BoxDecoration(
                          color: Colors.grey[400],
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: Text(
                        instruction.streetName,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingInstructionsSectionHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Text(
        'All upcoming turns (${widget.upcomingInstructions.length})',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.grey[800],
        ),
      ),
    );
  }

  Widget _buildUpcomingInstructionsListView() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: widget.upcomingInstructions.length,
      itemBuilder: (context, index) {
        final instruction = widget.upcomingInstructions[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  instruction.icon,
                  color: Colors.grey[700],
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      instruction.instruction,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      instruction.streetName,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              if (instruction.distanceMeters > 0)
                Text(
                  instruction.distanceText,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActionButtons() {
    return Opacity(
      opacity: _slideAnimation.value,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                onPressed: widget.onStop != null ? () {
                  HapticFeedback.mediumImpact();
                  widget.onStop!();
                } : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[400],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.stop, size: 16),
                    SizedBox(width: 6),
                    Text('Stop Navigation', style: TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: widget.onComplete != null ? () {
                  HapticFeedback.mediumImpact();
                  widget.onComplete!();
                } : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[400],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check, size: 16),
                    SizedBox(width: 6),
                    Text('Complete Early', style: TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpandedContentLayout() {
    // Clip the content to prevent visual overflow during the very end of animations.
    return ClipRect(
      child: Column(
        children: [
          Opacity(
            opacity: _slideAnimation.value,
            child: _buildUpcomingInstructionsSectionHeader(),
          ),
          Expanded(
            // The Opacity needs to be on the child of Expanded, not Expanded itself,
            // to ensure Expanded still correctly calculates its flex.
            child: Opacity(
              opacity: _slideAnimation.value,
              child: _buildUpcomingInstructionsListView(),
            ),
          ),
          Opacity(
            opacity: _slideAnimation.value,
            child: _buildActionButtons(),
          ),
        ],
      ),
    );
  }
} 