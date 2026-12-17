
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_provider.dart';
import '../../models.dart';
import 'package:intl/intl.dart';

class BookingScreen extends StatefulWidget {
  final Museum museum;
  const BookingScreen({super.key, required this.museum});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  int _adultCount = 1;
  int _studentCount = 0;
  bool _isProcessing = false;

  void _processBooking() async {
      setState(() => _isProcessing = true);
      await Future.delayed(const Duration(seconds: 2)); // Mock Payment
      if (!mounted) return;
      
      final appProvider = Provider.of<AppProvider>(context, listen: false);
      final total = (_adultCount * widget.museum.price.adult) + (_studentCount * widget.museum.price.student);
      
      // Add Ticket (Mock logic - usually provider method)
      // appProvider.addTicket(...) 
      // For now just success dialog
      showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
              backgroundColor: Colors.grey[900],
              content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                      const Icon(Icons.check_circle, color: Colors.green, size: 64),
                      const SizedBox(height: 16),
                      Text(appProvider.t('success') == 'Success' ? 'Booking Confirmed!' : 'تم الحجز بنجاح!', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text("Total: $total ${widget.museum.price.currency.get(appProvider.language)}", style: const TextStyle(color: Colors.grey)),
                      const SizedBox(height: 24),
                      ElevatedButton(
                          onPressed: () {
                              Navigator.of(ctx).pop(); // Close dialog
                              Navigator.of(context).pop(); // Close booking screen
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37), foregroundColor: Colors.black),
                          child: const Text("OK"),
                      )
                  ],
              ),
          )
      );
  }

  @override
  Widget build(BuildContext context) {
    final appProvider = Provider.of<AppProvider>(context);
    final currency = widget.museum.price.currency.get(appProvider.language);
    final total = (_adultCount * widget.museum.price.adult) + (_studentCount * widget.museum.price.student);

    return Scaffold(
        appBar: AppBar(
             title: Text(appProvider.t('bookTicket') == 'Book Ticket' ? 'Book Ticket' : 'حجز تذاكر'),
             backgroundColor: Colors.black,
             foregroundColor: const Color(0xFFD4AF37),
        ),
        body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                    // Museum Info
                    Card(
                        color: Colors.white10,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: ListTile(
                            leading: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.asset(widget.museum.imageUrl, width: 60, height: 60, fit: BoxFit.cover)),
                            title: Text(widget.museum.name.get(appProvider.language), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            subtitle: Text(DateFormat('EEEE, d MMM y').format(_selectedDate), style: const TextStyle(color: Color(0xFFD4AF37))),
                        ),
                    ),
                    const SizedBox(height: 24),

                    // Date Selection
                    Text("Select Date", style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white)),
                    const SizedBox(height: 8),
                    InkWell(
                        onTap: () async {
                            final d = await showDatePicker(
                                context: context, 
                                initialDate: _selectedDate, 
                                firstDate: DateTime.now(), 
                                lastDate: DateTime.now().add(const Duration(days: 30))
                            );
                            if (d != null) setState(() => _selectedDate = d);
                        },
                        child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(12)),
                            child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                    Text(DateFormat('dd/MM/yyyy').format(_selectedDate), style: const TextStyle(color: Colors.white)),
                                    const Icon(Icons.calendar_today, color: Color(0xFFD4AF37))
                                ],
                            ),
                        ),
                    ),
                    const SizedBox(height: 32),
                    
                    // Tickets
                    _buildCounter(
                        label: appProvider.t('adult'), 
                        subLabel: "${widget.museum.price.adult} $currency", 
                        count: _adultCount, 
                        onChanged: (v) => setState(() => _adultCount = v)
                    ),
                    const Divider(color: Colors.grey),
                    _buildCounter(
                        label: appProvider.t('student'), 
                        subLabel: "${widget.museum.price.student} $currency", 
                        count: _studentCount, 
                        onChanged: (v) => setState(() => _studentCount = v)
                    ),
                    
                    const SizedBox(height: 32),
                    // Total
                    Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: const Color(0xFFD4AF37).withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
                        child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                                Text(appProvider.t('total') == 'Total' ? 'Total' : 'الإجمالي', style: const TextStyle(color: Colors.white, fontSize: 18)),
                                Text("$total $currency", style: const TextStyle(color: Color(0xFFD4AF37), fontSize: 24, fontWeight: FontWeight.bold)),
                            ],
                        ),
                    ),
                    
                    const SizedBox(height: 32),
                     SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                          onPressed: _isProcessing ? null : _processBooking,
                          style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD4AF37),
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.all(16),
                              textStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                          ),
                          child: _isProcessing 
                             ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
                             : Text(appProvider.t('confirmBooking') == 'Confirm Booking' ? 'Confirm Booking' : 'تأكيد الحجز'),
                      )
                  ),
                ],
            ),
        )
    );
  }

  Widget _buildCounter({required String label, required String subLabel, required int count, required Function(int) onChanged}) {
      return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
              children: [
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                              Text(label, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                              Text(subLabel, style: const TextStyle(color: Colors.grey)),
                          ],
                      )
                  ),
                  IconButton(
                      icon: const Icon(Icons.remove_circle_outline, color: Colors.grey),
                      onPressed: count > 0 ? () => onChanged(count - 1) : null,
                  ),
                  Text("$count", style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(
                      icon: const Icon(Icons.add_circle_outline, color: Color(0xFFD4AF37)),
                      onPressed: () => onChanged(count + 1),
                  ),
              ],
          ),
      );
  }
}
