import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vendor/models/view_profile.dart';
import 'package:vendor/providers/app_providers.dart';
import 'package:vendor/theme/app_theme.dart';
import 'package:vendor/widgets/bottom_navbar.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _panelController;
  late Animation<double> _panelAnimation;
  bool _isPanelOpen = false;

  @override
  void initState() {
    super.initState();
    _panelController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _panelAnimation = CurvedAnimation(
      parent: _panelController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void dispose() {
    _panelController.dispose();
    super.dispose();
  }

  void _togglePanel() {
    setState(() => _isPanelOpen = !_isPanelOpen);
    if (_isPanelOpen) {
      _panelController.forward();
    } else {
      _panelController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final requests = ref.watch(customerRequestsProvider);
    final screenH = MediaQuery.of(context).size.height;
    final panelHeight = screenH * 0.52;

    return Scaffold(
      backgroundColor: const Color(0xFFEEEEEE),
      body: Stack(
        children: [
          // ── Full-screen map ────────────────────────────────────────────────
          Positioned.fill(
            child: CustomPaint(
              painter: _FullMapPainter(),
              child: Container(),
            ),
          ),

          // ── Roving status badge ────────────────────────────────────────────
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            child: _RovingStatusBadge(isLive: true),
          ),

          // ── Vendor location dot + direction cone ──────────────────────────
          Positioned(
            top: screenH * 0.48,
            left: MediaQuery.of(context).size.width * 0.5,
            child: const _VendorMarker(),
          ),

          // ── Buyer avatars on map ───────────────────────────────────────────
          Positioned(
            top: screenH * 0.50,
            left: MediaQuery.of(context).size.width * 0.34,
            child: _BuyerAvatar(
              color: const Color(0xFF4A90D9),
              initials: 'JD',
              hasImage: true,
              index: 0,
            ),
          ),
          Positioned(
            top: screenH * 0.535,
            left: MediaQuery.of(context).size.width * 0.32,
            child: _BuyerAvatar(
              color: const Color(0xFFE8A87C),
              initials: 'MS',
              hasImage: true,
              index: 1,
            ),
          ),
          Positioned(
            top: screenH * 0.484,
            left: MediaQuery.of(context).size.width * 0.66,
            child: _BuyerAvatar(
              color: const Color(0xFF9B6B9B),
              initials: 'MB',
              hasImage: true,
              index: 2,
              hasBorder: true,
            ),
          ),

          // ── SOS Button ────────────────────────────────────────────────────
          Positioned(
            right: 16,
            bottom: 100,
            child: _SOSButton(),
          ),

          // ── Set Route Button ──────────────────────────────────────────────
          Positioned(
            right: 16,
            bottom: 44,
            child: _SetRouteButton(),
          ),

          // ── Slide handle (drag up indicator) ─────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: GestureDetector(
              onTap: _togglePanel,
              onVerticalDragEnd: (details) {
                if (details.primaryVelocity != null) {
                  if (details.primaryVelocity! < -200 && !_isPanelOpen) {
                    _togglePanel();
                  } else if (details.primaryVelocity! > 200 && _isPanelOpen) {
                    _togglePanel();
                  }
                }
              },
              child: Container(
                width: double.infinity,
                height: 28,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Slide-up Customer Requests Panel ──────────────────────────────
          AnimatedBuilder(
            animation: _panelAnimation,
            builder: (context, child) {
              final offset = panelHeight * (1 - _panelAnimation.value);
              return Positioned(
                bottom: -offset + 28,
                left: 0,
                right: 0,
                height: panelHeight,
                child: child!,
              );
            },
            child: _CustomerRequestsPanel(
              requests: requests,
              onClose: _togglePanel,
              onAccept: (id) =>
                  ref.read(customerRequestsProvider.notifier).accept(id),
              onDecline: (id) =>
                  ref.read(customerRequestsProvider.notifier).decline(id),
            ),
          ),
        ],
      ),
      // currentIndex: 1 -> Map tab is highlighted since we're on this screen.
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 1),
    );
  }
}

// ─── Roving Status Badge ──────────────────────────────────────────────────────

class _RovingStatusBadge extends StatelessWidget {
  final bool isLive;
  const _RovingStatusBadge({required this.isLive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.navigation_rounded,
            color: AppColors.primary,
            size: 18,
          ),
          const SizedBox(width: 6),
          Text(
            'Roving Status: ',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            isLive ? 'Live' : 'Offline',
            style: TextStyle(
              color: isLive ? AppColors.primary : AppColors.textSecondary,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Vendor Marker ────────────────────────────────────────────────────────────

class _VendorMarker extends StatelessWidget {
  const _VendorMarker();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Direction cone
          CustomPaint(
            size: const Size(36, 28),
            painter: _DirectionConePainter(),
          ),
          // Blue dot
          Positioned(
            bottom: 0,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3B82F6).withOpacity(0.4),
                    blurRadius: 6,
                    spreadRadius: 2,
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

class _DirectionConePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF3B82F6).withOpacity(0.5),
          const Color(0xFF3B82F6).withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

// ─── Buyer Avatar ─────────────────────────────────────────────────────────────

class _BuyerAvatar extends StatelessWidget {
  final Color color;
  final String initials;
  final bool hasImage;
  final int index;
  final bool hasBorder;

  const _BuyerAvatar({
    required this.color,
    required this.initials,
    this.hasImage = false,
    required this.index,
    this.hasBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: hasBorder
            ? Border.all(color: AppColors.primary, width: 2)
            : Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

// ─── SOS Button ──────────────────────────────────────────────────────────────

class _SOSButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('SOS'),
            content: const Text(
                'Are you sure you want to send an SOS alert?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red),
                child: const Text('Send SOS',
                    style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        );
      },
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: const Color(0xFFEF4444),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFEF4444).withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.warning_rounded, color: Colors.white, size: 22),
            Text(
              'SOS',
              style: TextStyle(
                color: Colors.white,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Set Route Button ─────────────────────────────────────────────────────────

class _SetRouteButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.route_rounded, color: Colors.white, size: 20),
          Text(
            'Set Route',
            style: TextStyle(
              color: Colors.white,
              fontSize: 8,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Customer Requests Panel ─────────────────────────────────────────────────

class _CustomerRequestsPanel extends StatelessWidget {
  final List requests;
  final VoidCallback onClose;
  final void Function(String id) onAccept;
  final void Function(String id) onDecline;

  const _CustomerRequestsPanel({
    required this.requests,
    required this.onClose,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Drag handle
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 6),
            child: Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
          // Title
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Customer Requests',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
            ),
          ),
          // List
          Expanded(
            child: requests.isEmpty
                ? const Center(
                    child: Text(
                      'No pending requests',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: requests.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 10),
                    itemBuilder: (context, i) {
                      final r = requests[i];
                      return _RequestCard(
                        request: r,
                        onAccept: () => onAccept(r.id),
                        onDecline: () => onDecline(r.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  final dynamic request;
  final VoidCallback onAccept;
  final VoidCallback onDecline;

  const _RequestCard({
    required this.request,
    required this.onAccept,
    required this.onDecline,
  });

  @override
  Widget build(BuildContext context) {
    final avatarColors = [
      const Color(0xFFC0876A),
      const Color(0xFF4A90D9),
      const Color(0xFFE8A87C),
    ];
    final initials = (request.name as String)
        .split(' ')
        .take(2)
        .map((w) => w[0])
        .join();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: avatarColors[
                      int.parse(request.id) % avatarColors.length],
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Info
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request.name,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${request.distanceKm} km · ${request.time}',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: onDecline,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary, width: 1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: const Text(
                    'Decline',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: onAccept,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: const Text(
                    'Accept',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Full Map Painter ─────────────────────────────────────────────────────────

class _FullMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 10
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final thinRoad = Paint()
      ..color = Colors.white
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final w = size.width;
    final h = size.height;

    // Background
    canvas.drawRect(
        Rect.fromLTWH(0, 0, w, h), Paint()..color = const Color(0xFFEAEAEA));

    // Major horizontal roads
    canvas.drawLine(Offset(0, h * 0.15), Offset(w, h * 0.17), roadPaint);
    canvas.drawLine(Offset(0, h * 0.42), Offset(w * 0.45, h * 0.44), roadPaint);
    canvas.drawLine(Offset(w * 0.55, h * 0.46), Offset(w, h * 0.47), roadPaint);
    canvas.drawLine(Offset(0, h * 0.68), Offset(w, h * 0.70), roadPaint);
    canvas.drawLine(Offset(0, h * 0.82), Offset(w, h * 0.83), roadPaint);

    // Major vertical roads
    canvas.drawLine(Offset(w * 0.22, 0), Offset(w * 0.20, h * 0.42), roadPaint);
    canvas.drawLine(Offset(w * 0.22, h * 0.46), Offset(w * 0.22, h), roadPaint);
    canvas.drawLine(Offset(w * 0.55, 0), Offset(w * 0.54, h), roadPaint);
    canvas.drawLine(Offset(w * 0.82, 0), Offset(w * 0.83, h), roadPaint);

    // Diagonal
    canvas.drawLine(Offset(0, h * 0.05), Offset(w * 0.55, h * 0.46), roadPaint);

    // Thin roads
    canvas.drawLine(Offset(0, h * 0.28), Offset(w * 0.22, h * 0.28), thinRoad);
    canvas.drawLine(Offset(0, h * 0.35), Offset(w * 0.22, h * 0.35), thinRoad);
    canvas.drawLine(Offset(w * 0.07, h * 0.15), Offset(w * 0.07, h * 0.42), thinRoad);
    canvas.drawLine(Offset(w * 0.14, h * 0.15), Offset(w * 0.14, h * 0.35), thinRoad);

    // Curves (roundabout feel)
    final curvePath = Path()
      ..moveTo(w * 0.22, h * 0.42)
      ..quadraticBezierTo(w * 0.34, h * 0.43, w * 0.45, h * 0.44);
    canvas.drawPath(curvePath, roadPaint);

    // Bottom curves
    final bottomCurve = Path()
      ..moveTo(w * 0.1, h * 0.68)
      ..quadraticBezierTo(w * 0.05, h * 0.77, w * 0.1, h * 0.82);
    canvas.drawPath(bottomCurve, roadPaint);

    final bottomCurve2 = Path()
      ..moveTo(w * 0.3, h * 0.68)
      ..cubicTo(w * 0.18, h * 0.72, w * 0.18, h * 0.78, w * 0.3, h * 0.82);
    canvas.drawPath(bottomCurve2, roadPaint);
  }

  @override
  bool shouldRepaint(_) => false;
}