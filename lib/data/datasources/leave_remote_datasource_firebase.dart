import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/leave_model.dart';
import '../../core/services/firestore_service.dart';

abstract class LeaveRemoteDataSource {
  Future<List<LeaveModel>> getLeavesByUserId(String userId);
  Future<List<LeaveModel>> getPendingLeaves({String? managerId});
  Future<LeaveModel> createLeave(LeaveModel leave);
  Future<LeaveModel> updateLeave(LeaveModel leave);
  Future<LeaveModel> approveLeave(String leaveId, String approverId);
  Future<LeaveModel> rejectLeave(String leaveId, String approverId, String reason);
  Future<void> deleteLeave(String id);
  Future<LeaveModel> getLeaveById(String id);
  Future<List<LeaveModel>> getLeavesByDateRange(DateTime startDate, DateTime endDate);
}

class LeaveRemoteDataSourceFirebase implements LeaveRemoteDataSource {
  final FirestoreService _firestoreService;
  static const String _collection = 'leaves';

  LeaveRemoteDataSourceFirebase(this._firestoreService);

  @override
  Future<List<LeaveModel>> getLeavesByUserId(String userId) async {
    try {
      final query = _firestoreService.whereEquals(_collection, 'userId', userId);
      final orderedQuery = _firestoreService.orderBy(query, 'createdAt', descending: true);
      final docs = await _firestoreService.getCollection(
        collection: _collection,
        query: orderedQuery,
      );
      return docs.map((doc) => LeaveModel.fromJson(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get leaves by user: ${e.toString()}');
    }
  }

  @override
  Future<List<LeaveModel>> getPendingLeaves({String? managerId}) async {
    try {
      return await _firestoreService.getPendingLeaveRequests(managerId: managerId)
          .then((docs) => docs.map((doc) => LeaveModel.fromJson(doc)).toList());
    } catch (e) {
      throw Exception('Failed to get pending leaves: ${e.toString()}');
    }
  }

  @override
  Future<LeaveModel> createLeave(LeaveModel leave) async {
    try {
      final data = leave.toJson();
      data.remove('id'); // Remove ID to let Firestore generate it
      data['startDate'] = Timestamp.fromDate(leave.startDate);
      data['endDate'] = Timestamp.fromDate(leave.endDate);
      data['createdAt'] = Timestamp.fromDate(leave.createdAt);
      
      final docId = await _firestoreService.createDocument(
        collection: _collection,
        data: data,
      );
      
      return leave.copyWith(id: docId);
    } catch (e) {
      throw Exception('Failed to create leave: ${e.toString()}');
    }
  }

  @override
  Future<LeaveModel> updateLeave(LeaveModel leave) async {
    try {
      final data = leave.toJson();
      data.remove('id'); // Remove ID from update data
      data['startDate'] = Timestamp.fromDate(leave.startDate);
      data['endDate'] = Timestamp.fromDate(leave.endDate);
      data['createdAt'] = Timestamp.fromDate(leave.createdAt);
      
      if (leave.approvedAt != null) {
        data['approvedAt'] = Timestamp.fromDate(leave.approvedAt!);
      }
      
      await _firestoreService.updateDocument(
        collection: _collection,
        documentId: leave.id,
        data: data,
      );
      
      return leave;
    } catch (e) {
      throw Exception('Failed to update leave: ${e.toString()}');
    }
  }

  @override
  Future<LeaveModel> approveLeave(String leaveId, String approverId) async {
    try {
      final updateData = {
        'status': 'approved',
        'approverId': approverId,
        'approvedAt': Timestamp.fromDate(DateTime.now()),
      };

      await _firestoreService.updateDocument(
        collection: _collection,
        documentId: leaveId,
        data: updateData,
      );

      // Get updated leave
      final doc = await _firestoreService.getDocument(
        collection: _collection,
        documentId: leaveId,
      );

      if (doc == null) {
        throw Exception('Leave not found after approval');
      }

      return LeaveModel.fromJson(doc);
    } catch (e) {
      throw Exception('Failed to approve leave: ${e.toString()}');
    }
  }

  @override
  Future<LeaveModel> rejectLeave(String leaveId, String approverId, String reason) async {
    try {
      final updateData = {
        'status': 'rejected',
        'approverId': approverId,
        'approvedAt': Timestamp.fromDate(DateTime.now()),
        'rejectionReason': reason,
      };

      await _firestoreService.updateDocument(
        collection: _collection,
        documentId: leaveId,
        data: updateData,
      );

      // Get updated leave
      final doc = await _firestoreService.getDocument(
        collection: _collection,
        documentId: leaveId,
      );

      if (doc == null) {
        throw Exception('Leave not found after rejection');
      }

      return LeaveModel.fromJson(doc);
    } catch (e) {
      throw Exception('Failed to reject leave: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteLeave(String id) async {
    try {
      await _firestoreService.deleteDocument(
        collection: _collection,
        documentId: id,
      );
    } catch (e) {
      throw Exception('Failed to delete leave: ${e.toString()}');
    }
  }

  @override
  Future<LeaveModel> getLeaveById(String id) async {
    try {
      final doc = await _firestoreService.getDocument(
        collection: _collection,
        documentId: id,
      );

      if (doc == null) {
        throw Exception('Leave not found');
      }

      return LeaveModel.fromJson(doc);
    } catch (e) {
      throw Exception('Failed to get leave: ${e.toString()}');
    }
  }

  @override
  Future<List<LeaveModel>> getLeavesByDateRange(DateTime startDate, DateTime endDate) async {
    try {
      final query = FirebaseFirestore.instance
          .collection(_collection)
          .where('startDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('startDate', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .orderBy('startDate');

      final docs = await _firestoreService.getCollection(
        collection: _collection,
        query: query,
      );

      return docs.map((doc) => LeaveModel.fromJson(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get leaves by date range: ${e.toString()}');
    }
  }
}
