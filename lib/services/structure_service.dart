import 'package:intl/intl.dart';

class StructureService {
  List<String> generateTimeSlots({
    required String startTime,
    required int totalPeriods,
    required int lunchAfter,
  }) {
    List<String> slots = [];
    try {
      // Parse start time (e.g., "09:00 AM")
      DateTime current = DateFormat("hh:mm a").parse(startTime);

      for (int i = 0; i < totalPeriods; i++) {
        // If we just finished the periods before lunch, skip 1 hour
        if (i == lunchAfter) {
          current = current.add(const Duration(hours: 1));
        }

        DateTime end = current.add(const Duration(hours: 1));
        // Format as "9AM-10AM" to match the Excel sheet
        String startStr = DateFormat("hA").format(current);
        String endStr = DateFormat("hA").format(end);
        slots.add("$startStr-$endStr");
        
        current = end;
      }
    } catch (e) {
      return List.generate(totalPeriods, (index) => "Period ${index + 1}");
    }
    return slots;
  }
}