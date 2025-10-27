import 'package:flutter/material.dart';

/// Animated player selection widget with enhanced visual effects
class AnimatedPlayerSelection extends StatefulWidget {
  final List<Map<String, dynamic>> players;
  final Function(String playerId) onPlayerSelected;
  final String? selectedPlayerId;

  const AnimatedPlayerSelection({
    super.key,
    required this.players,
    required this.onPlayerSelected,
    this.selectedPlayerId,
  });

  @override
  State<AnimatedPlayerSelection> createState() =>
      _AnimatedPlayerSelectionState();
}

class _AnimatedPlayerSelectionState extends State<AnimatedPlayerSelection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    // Start animation
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        width: 300,
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          color: Colors.grey.shade900,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              spreadRadius: 2,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'SELECT PLAYER',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            ...widget.players.map((player) {
              final playerId = player['id'] as String;
              final playerName = player['name'] as String;
              final isSelected = widget.selectedPlayerId == playerId;

              return _AnimatedPlayerItem(
                playerId: playerId,
                playerName: playerName,
                isSelected: isSelected,
                onTap: () => widget.onPlayerSelected(playerId),
              );
            }),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 5,
              ),
              child: const Text(
                'CANCEL',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Individual animated player item with selection effects
class _AnimatedPlayerItem extends StatefulWidget {
  final String playerId;
  final String playerName;
  final bool isSelected;
  final VoidCallback onTap;

  const _AnimatedPlayerItem({
    required this.playerId,
    required this.playerName,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_AnimatedPlayerItem> createState() => _AnimatedPlayerItemState();
}

class _AnimatedPlayerItemState extends State<_AnimatedPlayerItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: widget.isSelected ? 1.05 : 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _opacityAnimation = Tween<double>(
      begin: 0.7,
      end: widget.isSelected ? 1.0 : 0.7,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    // Initialize with current state
    if (widget.isSelected) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant _AnimatedPlayerItem oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Animate when selection changes
    if (oldWidget.isSelected != widget.isSelected) {
      if (widget.isSelected) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: Card(
              margin: const EdgeInsets.symmetric(vertical: 8.0),
              color: widget.isSelected
                  ? Colors.blueGrey.shade800
                  : Colors.grey.shade800,
              elevation: widget.isSelected ? 8 : 2,
              child: InkWell(
                onTap: widget.onTap,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      // Player avatar
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _getPlayerColor(widget.playerId),
                        ),
                        child: Center(
                          child: Text(
                            widget.playerName.substring(0, 1).toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Player name
                      Expanded(
                        child: Text(
                          widget.playerName,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: widget.isSelected
                                ? Colors.white
                                : Colors.grey.shade300,
                          ),
                        ),
                      ),
                      // Selection indicator
                      if (widget.isSelected)
                        const Icon(
                          Icons.check_circle,
                          color: Colors.blue,
                          size: 32,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getPlayerColor(String playerId) {
    final colors = [
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
    ];

    return colors[playerId.hashCode % colors.length];
  }
}
