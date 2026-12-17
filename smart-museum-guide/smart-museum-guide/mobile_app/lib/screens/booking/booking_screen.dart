import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/app_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../shared/widgets/glow_button.dart';
import '../../models.dart';

class BookingScreen extends StatefulWidget {
  final String museumId;
  const BookingScreen({super.key, required this.museumId});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  int _currentStep = 0;
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  String? _selectedSlotId;
  String _selectedSlotTime = '';
  int _visitorCount = 1;
  String _selectedTicketType = 'adult';
  bool _isLoading = false;

  List<TimeSlot> _slots = [];
  List<TicketType> _ticketTypes = [];

  final Map<String, String> _ticketLabels = {
    'adult': 'بالغ',
    'student': 'طالب',
    'child': 'طفل',
    'foreigner': 'أجنبي',
  };

  final Map<String, double> _ticketPrices = {
    'adult': 100.0,
    'student': 50.0,
    'child': 25.0,
    'foreigner': 200.0,
  };

  double get _totalPrice {
    final basePrice = _ticketPrices[_selectedTicketType] ?? 100.0;
    return basePrice * _visitorCount;
  }

  String get _formattedDate => DateFormat('yyyy/MM/dd').format(_selectedDate);

  @override
  void initState() {
    super.initState();
    _loadSlots();
  }

  Future<void> _loadSlots() async {
    final provider = Provider.of<AppProvider>(context, listen: false);
    try {
      final slots = await provider.fetchMuseumSlots(widget.museumId, _formattedDate);
      final tickets = await provider.fetchMuseumTickets(widget.museumId);
      if (mounted) {
        setState(() {
          _slots = slots.isEmpty ? _defaultSlots() : slots;
          _ticketTypes = tickets.isEmpty ? _defaultTickets() : tickets;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _slots = _defaultSlots();
          _ticketTypes = _defaultTickets();
        });
      }
    }
  }

  List<TimeSlot> _defaultSlots() => [
    TimeSlot(id: 's1', timeString: '٩:٠٠ صباحاً', availableCapacity: 50),
    TimeSlot(id: 's2', timeString: '١١:٠٠ صباحاً', availableCapacity: 40),
    TimeSlot(id: 's3', timeString: '١:٠٠ مساءً', availableCapacity: 35),
    TimeSlot(id: 's4', timeString: '٣:٠٠ مساءً', availableCapacity: 20),
  ];

  List<TicketType> _defaultTickets() => [
    TicketType(id: 't1', name: const _LS(ar: 'بالغ', en: 'Adult'), type: 'adult', price: 100),
    TicketType(id: 't2', name: const _LS(ar: 'طالب', en: 'Student'), type: 'student', price: 50),
    TicketType(id: 't3', name: const _LS(ar: 'طفل', en: 'Child'), type: 'child', price: 25),
  ];

  Future<void> _confirmBooking() async {
    if (_selectedSlotId == null) return;
    setState(() => _isLoading = true);

    try {
      final provider = Provider.of<AppProvider>(context, listen: false);

      if (!provider.isLoggedIn) {
        Navigator.of(context).pushReplacementNamed('/login');
        return;
      }

      final success = await provider.bookTicket(
        museumId: widget.museumId,
        ticketType: _selectedTicketType,
        slotId: _selectedSlotId!,
        originalSlotId: _selectedSlotId!,
        bookingDate: _formattedDate,
        visitorCount: _visitorCount,
      );

      if (!mounted) return;

      if (success) {
        // Refresh bookings list to get the latest booking with full details
        await provider.fetchMyBookings();

        if (!mounted) return;

        // Get the ID of the newly created booking so my-tickets can auto-open its QR sheet
        final lastBooking = provider.lastBooking;
        final newBookingId = lastBooking?.id;

        Navigator.of(context).pushReplacementNamed(
          '/my-tickets',
          arguments: newBookingId != null ? {'autoShowQrId': newBookingId} : null,
        );
      } else {
        _showError(provider.errorMessage ?? 'فشل الحجز. تأكد من اتصالك وحالة الجلسة.');
      }
    } catch (e) {
      _showError('حدث خطأ أثناء الحجز');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: Text('حجز تذكرة', style: AppTextStyles.headlineMedium),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_ios),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          _buildStepIndicator(),
          Expanded(child: _buildStepContent()),
          _buildBottomButtons(),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    final steps = ['التاريخ', 'الوقت', 'الزوار', 'النوع', 'التأكيد'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: steps.asMap().entries.map((e) {
          final i = e.key;
          final label = e.value;
          final isDone = i < _currentStep;
          final isActive = i == _currentStep;
          return Expanded(
            child: Row(
              children: [
                Column(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: isDone || isActive ? AppColors.goldGradient : null,
                        color: isDone || isActive ? null : AppColors.bgSurface,
                        border: Border.all(
                          color: isDone || isActive ? AppColors.goldPrimary : AppColors.divider,
                        ),
                      ),
                      child: Center(
                        child: isDone
                            ? const Icon(Icons.check, color: AppColors.bgPrimary, size: 14)
                            : Text(
                                '${i + 1}',
                                style: AppTextStyles.badgeText.copyWith(
                                  color: isActive ? AppColors.bgPrimary : AppColors.textHint,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(label, style: AppTextStyles.captionText.copyWith(fontSize: 9)),
                  ],
                ),
                if (i < steps.length - 1)
                  Expanded(
                    child: Container(
                      height: 1,
                      margin: const EdgeInsets.only(bottom: 20),
                      color: i < _currentStep ? AppColors.goldPrimary : AppColors.divider,
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildDateStep();
      case 1:
        return _buildTimeStep();
      case 2:
        return _buildVisitorsStep();
      case 3:
        return _buildTicketTypeStep();
      case 4:
        return _buildSummaryStep();
      default:
        return const SizedBox();
    }
  }

  Widget _buildDateStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('اختر تاريخ الزيارة', style: AppTextStyles.headlineMedium).animate().fadeIn(),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              color: AppColors.bgSurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.divider),
            ),
            child: CalendarDatePicker(
              initialDate: _selectedDate,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 90)),
              onDateChanged: (date) {
                setState(() => _selectedDate = date);
                _loadSlots();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('اختر وقت الزيارة', style: AppTextStyles.headlineMedium).animate().fadeIn(),
          const SizedBox(height: 6),
          Text(_formattedDate, style: AppTextStyles.bodySmall.copyWith(color: AppColors.goldPrimary)),
          const SizedBox(height: 20),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 2.2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: _slots.length,
              itemBuilder: (context, index) {
                final slot = _slots[index];
                final isSelected = _selectedSlotId == slot.id;
                final isFull = slot.availableCapacity <= 0;
                return GestureDetector(
                  onTap: isFull ? null : () => setState(() {
                    _selectedSlotId = slot.id;
                    _selectedSlotTime = slot.timeString;
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      gradient: isSelected ? AppColors.goldGradient : null,
                      color: isSelected ? null : (isFull ? AppColors.bgSurface.withOpacity(0.5) : AppColors.bgSurface),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected ? AppColors.goldPrimary : AppColors.divider,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          slot.timeString,
                          style: AppTextStyles.labelMedium.copyWith(
                            color: isSelected ? AppColors.bgPrimary : (isFull ? AppColors.textHint : AppColors.textPrimary),
                          ),
                        ),
                        Text(
                          isFull ? 'ممتلئ' : '${slot.availableCapacity} مقعد متاح',
                          style: AppTextStyles.captionText.copyWith(
                            color: isSelected ? AppColors.bgPrimary.withOpacity(0.7) : (isFull ? AppColors.error : AppColors.textHint),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisitorsStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('عدد الزوار', style: AppTextStyles.headlineMedium).animate().fadeIn(),
          const SizedBox(height: 40),
          Center(
            child: Column(
              children: [
                const Text('👥', style: TextStyle(fontSize: 60)),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _counterButton(Icons.remove_rounded, () {
                      if (_visitorCount > 1) setState(() => _visitorCount--);
                    }),
                    const SizedBox(width: 32),
                    Text(
                      '$_visitorCount',
                      style: AppTextStyles.displayLarge.copyWith(color: AppColors.goldPrimary),
                    ),
                    const SizedBox(width: 32),
                    _counterButton(Icons.add_rounded, () {
                      if (_visitorCount < 10) setState(() => _visitorCount++);
                    }),
                  ],
                ),
                const SizedBox(height: 12),
                Text('زائر', style: AppTextStyles.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _counterButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          gradient: AppColors.goldGradient,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: AppColors.goldGlow, blurRadius: 15)],
        ),
        child: Icon(icon, color: AppColors.bgPrimary, size: 24),
      ),
    );
  }

  Widget _buildTicketTypeStep() {
    final types = [
      {'type': 'adult', 'label': 'بالغ', 'desc': 'فوق ١٨ سنة', 'emoji': '👤', 'price': _ticketPrices['adult']!},
      {'type': 'student', 'label': 'طالب', 'desc': 'مع بطاقة جامعية', 'emoji': '🎓', 'price': _ticketPrices['student']!},
      {'type': 'child', 'label': 'طفل', 'desc': 'أقل من ١٢ سنة', 'emoji': '👦', 'price': _ticketPrices['child']!},
    ];

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('نوع التذكرة', style: AppTextStyles.headlineMedium).animate().fadeIn(),
          const SizedBox(height: 20),
          ...types.map((t) {
            final isSelected = _selectedTicketType == t['type'];
            return GestureDetector(
              onTap: () => setState(() => _selectedTicketType = t['type'] as String),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: isSelected ? const LinearGradient(
                    colors: [Color(0xFF1A1508), AppColors.bgCard],
                  ) : null,
                  color: isSelected ? null : AppColors.bgCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected ? AppColors.goldPrimary : AppColors.divider,
                    width: isSelected ? 1.5 : 0.5,
                  ),
                ),
                child: Row(
                  children: [
                    Text(t['emoji'] as String, style: const TextStyle(fontSize: 28)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t['label'] as String, style: AppTextStyles.labelLarge),
                          Text(t['desc'] as String, style: AppTextStyles.captionText),
                        ],
                      ),
                    ),
                    Text(
                      '${(t['price'] as double).toInt()} ج.م',
                      style: AppTextStyles.priceText,
                    ),
                    const SizedBox(width: 10),
                    Icon(
                      isSelected ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                      color: isSelected ? AppColors.goldPrimary : AppColors.textHint,
                      size: 22,
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSummaryStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ملخص الحجز', style: AppTextStyles.headlineMedium).animate().fadeIn(),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.goldPrimary.withOpacity(0.3)),
              boxShadow: [BoxShadow(color: AppColors.goldGlow, blurRadius: 15)],
            ),
            child: Column(
              children: [
                _summaryRow('📅 التاريخ', _formattedDate),
                _summaryRow('🕐 الوقت', _selectedSlotTime.isEmpty ? 'غير محدد' : _selectedSlotTime),
                _summaryRow('👥 عدد الزوار', '$_visitorCount زائر'),
                _summaryRow('🎫 نوع التذكرة', _ticketLabels[_selectedTicketType] ?? _selectedTicketType),
                const Divider(color: AppColors.divider, height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('الإجمالي', style: AppTextStyles.headlineSmall),
                    Text(
                      '${_totalPrice.toInt()} ج.م',
                      style: AppTextStyles.priceText,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.info.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.info.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: AppColors.info, size: 18),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'سيتم إرسال رمز QR إلى حسابك فور تأكيد الحجز',
                    style: AppTextStyles.captionText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMedium),
          Text(value, style: AppTextStyles.labelMedium.copyWith(color: AppColors.textPrimary)),
        ],
      ),
    );
  }

  Widget _buildBottomButtons() {
    final isLastStep = _currentStep == 4;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        border: Border(top: BorderSide(color: AppColors.divider, width: 0.5)),
      ),
      child: Row(
        children: [
          if (_currentStep > 0) ...[
            Expanded(
              child: GlowButton(
                text: 'رجوع',
                isOutlined: true,
                height: 48,
                onTap: () => setState(() => _currentStep--),
              ),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            flex: isLastStep ? 1 : 2,
            child: GlowButton(
              text: isLastStep ? 'تأكيد الحجز' : 'التالي',
              isLoading: _isLoading,
              height: 48,
              onTap: () {
                if (_currentStep == 1 && _selectedSlotId == null) {
                  _showError('الرجاء اختيار وقت الزيارة');
                  return;
                }
                if (isLastStep) {
                  _confirmBooking();
                } else {
                  setState(() => _currentStep++);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Local helper
class _LS {
  final String ar;
  final String en;
  const _LS({required this.ar, required this.en});
}