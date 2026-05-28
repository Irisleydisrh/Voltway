import 'package:flutter/material.dart';

enum BatteryStatus {
  charging,
  low,
  full,
}

class BatteryIndicator extends StatefulWidget {
  final double percentage;
  final BatteryStatus status;
  final double size;
  final Duration animationDuration;

  const BatteryIndicator({
    super.key,
    required this.percentage,
    this.status = BatteryStatus.full,
    this.size = 48,
    this.animationDuration = const Duration(milliseconds: 1500),
  });

  @override
  State<BatteryIndicator> createState() => _BatteryIndicatorState();
}

class _BatteryIndicatorState extends State<BatteryIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _chargeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    _chargeAnimation = Tween<double>(
      begin: 0,
      end: widget.percentage,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    if (widget.status == BatteryStatus.charging) {
      _controller.repeat(reverse: true);
    } else {
      _controller.forward();
    }
  }

  @override
  void didUpdateWidget(BatteryIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.percentage != widget.percentage) {
      _chargeAnimation = Tween<double>(
        begin: oldWidget.percentage,
        end: widget.percentage,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ));
      _controller.forward(from: 0);
    }

    if (oldWidget.status != widget.status) {
      if (widget.status == BatteryStatus.charging) {
        _controller.repeat(reverse: true);
      } else {
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getBatteryColor() {
    switch (widget.status) {
      case BatteryStatus.charging:
        return Colors.blue;
      case BatteryStatus.low:
        return Colors.red;
      case BatteryStatus.full:
        return Colors.green;
    }
  }

  String _getBatteryImage() {
    switch (widget.status) {
      case BatteryStatus.charging:
        return 'assets/images/UI/bateria-cargando.png';
      case BatteryStatus.low:
        return 'assets/images/UI/bateria-baja.png';
      case BatteryStatus.full:
        return 'assets/images/UI/bateria-cargada.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        children: [
          // Imagen de fondo de la batería
          Image.asset(
            _getBatteryImage(),
            width: widget.size,
            height: widget.size,
            color: Colors.grey[300],
          ),
          // Nivel de carga animado
          AnimatedBuilder(
            animation: _chargeAnimation,
            builder: (context, child) {
              return ClipRect(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  heightFactor: _chargeAnimation.value / 100,
                  child: Image.asset(
                    _getBatteryImage(),
                    width: widget.size,
                    height: widget.size,
                    color: _getBatteryColor(),
                  ),
                ),
              );
            },
          ),
          // Porcentaje
          Center(
            child: Text(
              '${widget.percentage.toInt()}%',
              style: TextStyle(
                color: Colors.white,
                fontSize: widget.size * 0.3,
                fontWeight: FontWeight.bold,
                shadows: [
                  Shadow(
                    color: Colors.black.withValues(alpha: 0.5),
                    offset: const Offset(1, 1),
                    blurRadius: 2,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
} 
