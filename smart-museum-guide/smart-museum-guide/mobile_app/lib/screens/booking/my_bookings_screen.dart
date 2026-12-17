import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../providers/app_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/glow_button.dart';
import '../../models.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _autoShowQrId; // ID of booking to auto-open QR for

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Read route argument for auto-opening QR
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Map<String, dynamic> && args['autoShowQrId'] != null) {
        _autoShowQrId = args['autoShowQrId'] as String;
      }

      final provider = Provider.of<AppProvider>(context, listen: false);
      await provider.fetchMyBookings();

      // After bookings are loaded, auto-open QR sheet if we have an ID
      if (_autoShowQrId != null && mounted) {
        _tryAutoShowQr(provider);
      }
    });
  }

  void _tryAutoShowQr(AppProvider provider) {
    // Find the booking by ID in the loaded list
    final booking = provider.myBookings.where((b) => b.id == _autoShowQrId).firstOrNull
        ?? provider.lastBooking;

    if (booking != null && mounted) {
      // Small delay to let the UI settle
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) {
          _showTicketDetails(booking);
        }
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('تذاكري', style: AppTextStyles.headlineLarge),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'نشطة'),
            Tab(text: 'منتهية'),
            Tab(text: 'ملغاة'),
          ],
        ),
      ),
      body: Consumer<AppProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.goldPrimary));
          }

          if (!provider.isLoggedIn) {
            return _buildLoginPrompt(context);
          }

          final active = provider.myBookings.where((b) => b.ticketStatus == TicketStatus.active).toList();
          final used = provider.myBookings.where((b) => b.ticketStatus == TicketStatus.used).toList();
          final cancelled = provider.myBookings.where((b) => b.ticketStatus == TicketStatus.expired).toList();

          return RefreshIndicator(
            color: AppColors.goldPrimary,
            backgroundColor: AppColors.bgCard,
            onRefresh: provider.fetchMyBookings,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTicketList(active, 'active'),
                _buildTicketList(used, 'used'),
                _buildTicketList(cancelled, 'cancelled'),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoginPrompt(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🔐', style: TextStyle(fontSize: 64)).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
            const SizedBox(height: 20),
            Text('سجّل دخولك لعرض تذاكرك', style: AppTextStyles.headlineSmall, textAlign: TextAlign.center),
            const SizedBox(height: 30),
            GlowButton(
              text: 'تسجيل الدخول',
              width: 200,
              onTap: () => Navigator.of(context).pushNamed('/login'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTicketList(List<Booking> bookings, String type) {
    if (bookings.isEmpty) {
      return _buildEmpty(type);
    }
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: bookings.length,
      itemBuilder: (context, index) => _buildTicketCard(bookings[index])
          .animate()
          .fadeIn(delay: Duration(milliseconds: index * 100))
          .slideY(begin: 0.1, end: 0),
    );
  }

  Widget _buildTicketCard(Booking booking) {
    final isActive = booking.ticketStatus == TicketStatus.active;
    final statusColor = isActive
        ? AppColors.success
        : (booking.ticketStatus == TicketStatus.used ? AppColors.goldPrimary : AppColors.error);
    final statusText = isActive ? 'نشطة' : (booking.ticketStatus == TicketStatus.used ? 'مستخدمة' : 'ملغاة');

    return GestureDetector(
      onTap: () => _showTicketDetails(booking),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.bgCard, AppColors.bgSurface],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isActive ? AppColors.goldPrimary.withOpacity(0.4) : AppColors.divider,
            width: isActive ? 1.5 : 0.5,
          ),
          boxShadow: isActive
              ? [BoxShadow(color: AppColors.goldGlow, blurRadius: 20, spreadRadius: 0)]
              : null,
        ),
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        isActive ? '🎫' : (booking.ticketStatus == TicketStatus.used ? '✅' : '❌'),
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(booking.museumName, style: AppTextStyles.labelLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 3),
                        Text('${booking.visitorCount} زائر · ${booking.slotTime}', style: AppTextStyles.captionText),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: statusColor.withOpacity(0.4)),
                    ),
                    child: Text(statusText, style: AppTextStyles.captionText.copyWith(color: statusColor)),
                  ),
                ],
              ),
            ),
            // Separator with dots
            Row(
              children: [
                _ticket_notch(alignment: Alignment.centerRight),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Flex(
                        direction: Axis.horizontal,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(
                          (constraints.constrainWidth() / 8).floor(),
                          (_) => Container(width: 4, height: 1, color: AppColors.divider),
                        ),
                      );
                    },
                  ),
                ),
                _ticket_notch(alignment: Alignment.centerLeft),
              ],
            ),
            // Bottom info
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('التاريخ', style: AppTextStyles.captionText),
                      Text(
                        booking.bookingDate.length >= 10 ? booking.bookingDate.substring(0, 10) : booking.bookingDate,
                        style: AppTextStyles.labelMedium,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text('الإجمالي', style: AppTextStyles.captionText),
                      Text('${booking.totalPrice.toInt()} ج.م', style: AppTextStyles.labelMedium.copyWith(color: AppColors.goldPrimary)),
                    ],
                  ),
                  if (isActive)
                    GlowButton(
                      text: 'عرض QR',
                      width: 100,
                      height: 36,
                      fontSize: 13,
                      onTap: () => _showTicketDetails(booking),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _ticket_notch({required Alignment alignment}) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        shape: BoxShape.circle,
      ),
    );
  }

  void _showTicketDetails(Booking booking) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _TicketQRSheet(booking: booking),
    );
  }

  Widget _buildEmpty(String type) {
    final msgs = {
      'active': ('🎫', 'لا تذاكر نشطة', 'احجز تذكرة للبدء'),
      'used': ('✅', 'لا جولات مكتملة', 'ابدأ رحلتك الأولى'),
      'cancelled': ('❌', 'لا تذاكر ملغاة', 'رائع! كل تذاكرك سليمة'),
    };
    final data = msgs[type]!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(data.$1, style: const TextStyle(fontSize: 64)).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
          const SizedBox(height: 16),
          Text(data.$2, style: AppTextStyles.headlineSmall),
          const SizedBox(height: 8),
          Text(data.$3, style: AppTextStyles.bodyMedium),
          if (type == 'active') ...[
            const SizedBox(height: 24),
            GlowButton(
              text: 'استكشف المتاحف',
              width: 200,
              onTap: () => Navigator.of(context).pushNamed('/museums'),
            ),
          ],
        ],
      ),
    );
  }
}

class _TicketQRSheet extends StatefulWidget {
  final Booking booking;
  const _TicketQRSheet({required this.booking});

  @override
  State<_TicketQRSheet> createState() => _TicketQRSheetState();
}

class _TicketQRSheetState extends State<_TicketQRSheet> {
  Timer? _pollingTimer;

  @override
  void initState() {
    super.initState();
    _startPolling();
  }

  void _startPolling() {
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      final provider = Provider.of<AppProvider>(context, listen: false);
      final status = await provider.pollTicketStatus(widget.booking.id);
      if (status == 'checked_in' || status == 'used') {
        _pollingTimer?.cancel();
        if (mounted) {
          Navigator.pop(context); // close bottom sheet
          Navigator.of(context).pushNamed('/welcome', arguments: {
            'museumId': widget.booking.museumId,
            'museumName': widget.booking.museumName,
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final qrData = (widget.booking.qrCode != null && widget.booking.qrCode!.isNotEmpty) ? widget.booking.qrCode! : widget.booking.id;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.goldPrimary.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(child: Text(widget.booking.museumName, style: AppTextStyles.headlineMedium, maxLines: 1, overflow: TextOverflow.ellipsis)),
              IconButton(
                icon: const Icon(Icons.close, color: AppColors.textHint),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: AppColors.goldGlow, blurRadius: 20)],
            ),
            child: QrImageView(
              data: qrData,
              size: 200,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Text('امسح هذا الرمز عند الدخول', style: AppTextStyles.bodySmall),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _infoItem('📅', widget.booking.bookingDate.length >= 10 ? widget.booking.bookingDate.substring(0, 10) : widget.booking.bookingDate),
              const SizedBox(width: 20),
              _infoItem('🕐', widget.booking.slotTime),
              const SizedBox(width: 20),
              _infoItem('👥', '${widget.booking.visitorCount}'),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                width: 20, 
                height: 20, 
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.goldPrimary)
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'بانتظار مسح التذكرة وتأكيد الدخول من البوابة...',
                  style: AppTextStyles.bodySmall.copyWith(color: AppColors.goldPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () async {
              _pollingTimer?.cancel();
              final provider = Provider.of<AppProvider>(context, listen: false);
              await provider.setIsInMuseum(true);
              if (mounted) {
                Navigator.pop(context);
                Navigator.of(context).pushNamed('/welcome', arguments: {
                  'museumId': widget.booking.museumId,
                  'museumName': widget.booking.museumName,
                });
              }
            },
            child: Text(
              'محاكاة تأكيد الدخول (للتجربة)',
              style: TextStyle(color: AppColors.textSecondary, decoration: TextDecoration.underline),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoItem(String emoji, String text) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(text, style: AppTextStyles.captionText),
      ],
    );
  }
}
