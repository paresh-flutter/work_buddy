import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/attendance_model.dart';
import '../../core/services/firestore_service.dart';

abstract class AttendanceRemoteDataSource {
  Future<List<AttendanceModel>> getAttendanceByUserId(String userId);
  Future<List<AttendanceModel>> getAttendanceByDateRange(String userId, DateTime startDate, DateTime endDate);
  Future<AttendanceModel> checkIn(String userId, DateTime timestamp, String location);
  Future<AttendanceModel> checkOut(String attendanceId, DateTime timestamp, String location);
  Future<AttendanceModel> getAttendanceById(String id);
  Future<AttendanceModel?> getTodayAttendance(String userId);
  Future<List<AttendanceModel>> getAttendanceByDate(DateTime date);
}

class AttendanceRemoteDataSourceFirebase implements AttendanceRemoteDataSource {
  final FirestoreService _firestoreService;
  static const String _collection = 'attendance';

  AttendanceRemoteDataSourceFirebase(this._firestoreService);

  @override
  Future<List<AttendanceModel>> getAttendanceByUserId(String userId) async {
    try {
      final query = _firestoreService.whereEquals(_collection, 'userId', userId);
      final orderedQuery = _firestoreService.orderBy(query, 'date', descending: true);
      final docs = await _firestoreService.getCollection(
        collection: _collection,
        query: orderedQuery,
      );
      return docs.map((doc) => AttendanceModel.fromJson(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get attendance by user: ${e.toString()}');
    }
  }

  @override
  Future<List<AttendanceModel>> getAttendanceByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      return await _firestoreService.getAttendanceForDateRange(
        userId: userId,
        startDate: startDate,
        endDate: endDate,
      ).then((docs) => docs.map((doc) => AttendanceModel.fromJson(doc)).toList());
    } catch (e) {
      throw Exception('Failed to get attendance by date range: ${e.toString()}');
    }
  }

  @override
  Future<AttendanceModel> checkIn(String userId, DateTime timestamp, String location) async {
    try {
      final attendanceData = {
        'userId': userId,
        'date': Timestamp.fromDate(DateTime(timestamp.year, timestamp.month, timestamp.day)),
        'checkInTime': Timestamp.fromDate(timestamp),
        'checkInLocation': location,
        'status': 'checked_in',
        'totalHours': 0.0,
      };

      final docId = await _firestoreService.createDocument(
        collection: _collection,
        data: attendanceData,
      );

      return AttendanceModel.fromJson({
        'id': docId,
        ...attendanceData,
      });
    } catch (e) {
      throw Exception('Failed to check in: ${e.toString()}');
    }
  }

  @override
  Future<AttendanceModel> checkOut(String attendanceId, DateTime timestamp, String location) async {
    try {
      // Get the existing attendance record
      final existingDoc = await _firestoreService.getDocument(
        collection: _collection,
        documentId: attendanceId,
      );

      if (existingDoc == null) {
        throw Exception('Attendance record not found');
      }

      final checkInTime = (existingDoc['checkInTime'] as Timestamp).toDate();
      final totalHours = timestamp.difference(checkInTime).inMinutes / 60.0;

      final updateData = {
        'checkOutTime': Timestamp.fromDate(timestamp),
        'checkOutLocation': location,
        'status': 'checked_out',
        'totalHours': totalHours,
      };

      await _firestoreService.updateDocument(
        collection: _collection,
        documentId: attendanceId,
        data: updateData,
      );

      return AttendanceModel.fromJson({
        ...existingDoc,
        ...updateData,
      });
    } catch (e) {
      throw Exception('Failed to check out: ${e.toString()}');
    }
  }

  @override
  Future<AttendanceModel> getAttendanceById(String id) async {
    try {
      final doc = await _firestoreService.getDocument(
        collection: _collection,
        documentId: id,
      );

      if (doc == null) {
        throw Exception('Attendance record not found');
      }

      return AttendanceModel.fromJson(doc);
    } catch (e) {
      throw Exception('Failed to get attendance: ${e.toString()}');
    }
  }

  @override
  Future<AttendanceModel?> getTodayAttendance(String userId) async {
    try {
      final today = DateTime.now();
      final startOfDay = DateTime(today.year, today.month, today.day);
      final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);

      final query = FirebaseFirestore.instance
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .limit(1);

      final docs = await _firestoreService.getCollection(
        collection: _collection,
        query: query,
      );

      if (docs.isEmpty) {
        return null;
      }

      return AttendanceModel.fromJson(docs.first);
    } catch (e) {
      throw Exception('Failed to get today attendance: ${e.toString()}');
    }
  }

  @override
  Future<List<AttendanceModel>> getAttendanceByDate(DateTime date) async {
    try {
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

      final query = FirebaseFirestore.instance
          .collection(_collection)
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .orderBy('date');

      final docs = await _firestoreService.getCollection(
        collection: _collection,
        query: query,
      );

      return docs.map((doc) => AttendanceModel.fromJson(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get attendance by date: ${e.toString()}');
    }
  }
}
