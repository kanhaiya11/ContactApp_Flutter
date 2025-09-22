import '../models/contact.dart';

class RecentCallsService {
  static final List<Contact> _recentCalls = [];

  static void addRecentCall(Contact contact) {
   
    _recentCalls.removeWhere((c) => c.phone == contact.phone);

  
    _recentCalls.insert(0, contact);
  }

  static List<Contact> getRecentCalls() {
    return List.unmodifiable(_recentCalls);
  }

  static void clearRecentCalls() {
    _recentCalls.clear();
  }
}
