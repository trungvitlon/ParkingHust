import 'package:flutter/material.dart';
import '../models/parking_lot.dart';
import '../screens/search_screen.dart'; // Để lấy thông tin CampusBuilding
import '../screens/navigation_screen.dart';
import '../utils/navigation_utils.dart';

class RouteNavigationModal extends StatefulWidget {
  final ParkingLot lot;
  final CampusBuilding building;
  final double distance;
  final int walkingMinutes;

  const RouteNavigationModal({
    super.key,
    required this.lot,
    required this.building,
    required this.distance,
    required this.walkingMinutes,
  });

  @override
  State<RouteNavigationModal> createState() => _RouteNavigationModalState();
}

class _RouteNavigationModalState extends State<RouteNavigationModal> {
  late TimeOfDay _classStartTime;

  @override
  void initState() {
    super.initState();
    final defaultStart = DateTime.now().add(const Duration(minutes: 20));
    _classStartTime = TimeOfDay.fromDateTime(defaultStart);
  }

  DateTime _getClassStartDateTime() {
    final now = DateTime.now();
    return DateTime(
      now.year,
      now.month,
      now.day,
      _classStartTime.hour,
      _classStartTime.minute,
    );
  }

  String _formatHm(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _pickClassTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _classStartTime,
    );
    if (picked != null) {
      setState(() => _classStartTime = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final eta = NavigationUtils.calculateClassArrival(
      walkingMinutes: widget.walkingMinutes,
      classStartTime: _getClassStartDateTime(),
    );

    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Thanh gạt modal
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10),
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
          ),

          // TIÊU ĐỀ LỘ TRÌNH
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.route, color: Color(0xFFB71C1C), size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Lộ trình đến ${widget.building.name}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('Điểm gửi: ${widget.lot.name}', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                    ],
                  ),
                ),
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
              ],
            ),
          ),
          const Divider(),

          // NỘI DUNG CHI TIẾT CÁC CHẶNG
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // THỐNG SỐ TỔNG QUAN
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade100),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildRouteStat(Icons.timer_outlined, 'Tổng thời gian', '~${eta.totalMinutes} phút'),
                      Container(height: 30, width: 1, color: Colors.red.shade200),
                      _buildRouteStat(Icons.directions_walk, 'Đi bộ nội khu', '${widget.distance.toInt()}m (~${widget.walkingMinutes} ph)'),
                      Container(height: 30, width: 1, color: Colors.red.shade200),
                      _buildRouteStat(Icons.local_parking, 'Chỗ trống', '${widget.lot.availableSlots} chỗ'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // THẺ DỰ KIẾN GIỜ ĐẾN LỚP (TASK 9 & 10)
                _buildClassArrivalCard(eta),
                const SizedBox(height: 20),

                const Text('HƯỚNG DẪN TỪNG CHẶNG DI CHUYỂN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.grey, letterSpacing: 1.1)),
                const SizedBox(height: 14),

                // CHẶNG 1: ĐI XE MÁY ĐẾN BÃI
                _buildStepItem(
                  icon: Icons.two_wheeler,
                  color: Colors.blue,
                  title: 'Chặng 1: Di chuyển xe máy đến ${widget.lot.name}',
                  subtitle: 'Đi theo cổng chính khuôn viên (Đại Cồ Việt/Trần Đại Nghĩa) rẽ vào làn gửi xe.',
                  isLast: false,
                ),

                // CHẶNG 2: GỬI XE TẠI BÃI
                _buildStepItem(
                  icon: Icons.check_circle_outline,
                  color: Colors.green,
                  title: 'Chặng 2: Check-in & Để xe tại bãi',
                  subtitle: 'Quẹt thẻ sinh viên tại cổng barrier (${widget.lot.name} hiện còn ${widget.lot.availableSlots} chỗ trống).',
                  isLast: false,
                ),

                // CHẶNG 3: ĐI BỘ VÀO GIẢNG ĐƯỜNG
                _buildStepItem(
                  icon: Icons.directions_walk,
                  color: const Color(0xFFB71C1C),
                  title: 'Chặng 3: Đi bộ vào ${widget.building.name}',
                  subtitle: 'Khoảng cách ${widget.distance.toInt()} mét. Đi theo hành lang nội bộ rẽ vào sảnh chính.',
                  isLast: true,
                ),
              ],
            ),
          ),

          // NÚT BẮT ĐẦU CHỈ ĐƯỜNG
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFB71C1C),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: () async {
                  // 1. Chờ kết quả trả về từ màn hình dẫn đường
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => NavigationScreen(
                        lot: widget.lot,
                        building: widget.building,
                      ),
                    ),
                  );

                  // 2. Nếu người dùng bấm "MỞ CHECK-IN NGAY" (trả về 'open_ticket')
                  if (result == 'open_ticket' && context.mounted) {
                    Navigator.pop(context); // Đóng modal lộ trình lại
                    
                    // Tìm đến thanh điều hướng chính và chuyển thẳng sang Tab 1 (Tab Vé xe)
                    // (Lưu ý: Tab 1 tương ứng với Tab thứ hai - Vé xe)
                    final navState = context.findAncestorStateOfType<State<StatefulWidget>>();
                    // Hoặc dùng thông báo mở vé xe:
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Colors.green,
                        content: Text('🎉 Bạn đã đến nhà xe! Vui lòng chọn Tab "Vé xe" để quét mã Check-in.'),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.navigation),
                label: const Text('Bắt đầu lộ trình', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClassArrivalCard(ClassArrivalEstimate eta) {
    final Color statusColor;
    final String statusLabel;
    final String reassureMessage;

    switch (eta.status) {
      case ArrivalPunctuality.onTime:
        statusColor = Colors.green.shade700;
        statusLabel = 'Kịp giờ vào lớp (dư ${eta.marginMinutes} phút)';
        reassureMessage = 'Bạn hoàn toàn yên tâm, gửi xe xong đi bộ vẫn kịp giờ vào lớp!';
        break;
      case ArrivalPunctuality.tight:
        statusColor = Colors.orange.shade800;
        statusLabel = 'Sát giờ vào lớp (dư ${eta.marginMinutes} phút)';
        reassureMessage = 'Thời gian khá sát, bạn nên di chuyển nhanh để kịp ổn định chỗ ngồi.';
        break;
      case ArrivalPunctuality.late:
        statusColor = Colors.red.shade700;
        statusLabel = 'Có nguy cơ trễ ${eta.marginMinutes.abs()} phút';
        reassureMessage = 'Giờ dự kiến đến sau giờ vào lớp. Hãy cân nhắc bãi gần hơn hoặc đi sớm hơn.';
        break;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withOpacity(0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'GIỜ DỰ KIẾN ĐẾN LỚP',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black54),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatHm(eta.estimatedArrival),
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: statusColor),
                  ),
                ],
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.black87,
                  side: BorderSide(color: Colors.grey.shade400),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                onPressed: _pickClassTime,
                icon: const Icon(Icons.schedule, size: 16),
                label: Text(
                  'Vào lớp: ${_classStartTime.format(context)}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Chi tiết: Gửi xe (~${eta.parkingMinutes} phút) + Đi bộ (~${eta.walkingMinutes} phút) = ~${eta.totalMinutes} phút',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              statusLabel,
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            reassureMessage,
            style: TextStyle(fontSize: 12, color: statusColor, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteStat(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, size: 20, color: const Color(0xFFB71C1C)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.black87)),
      ],
    );
  }

  Widget _buildStepItem({required IconData icon, required Color color, required String title, required String subtitle, required bool isLast}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: color.withOpacity(0.15),
              child: Icon(icon, color: color, size: 18),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 44,
                color: Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(color: Colors.grey.shade600, fontSize: 12, height: 1.3)),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ],
    );
  }
}