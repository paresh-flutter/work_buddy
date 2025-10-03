import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user ID
  String? get currentUserId => _auth.currentUser?.uid;

  // Generic CRUD operations
  
  // Create document
  Future<String> createDocument({
    required String collection,
    required Map<String, dynamic> data,
    String? documentId,
  }) async {
    try {
      data['createdAt'] = FieldValue.serverTimestamp();
      data['updatedAt'] = FieldValue.serverTimestamp();
      
      if (documentId != null) {
        await _firestore.collection(collection).doc(documentId).set(data);
        return documentId;
      } else {
        final docRef = await _firestore.collection(collection).add(data);
        return docRef.id;
      }
    } catch (e) {
      throw Exception('Failed to create document: ${e.toString()}');
    }
  }

  // Read document
  Future<Map<String, dynamic>?> getDocument({
    required String collection,
    required String documentId,
  }) async {
    try {
      final doc = await _firestore.collection(collection).doc(documentId).get();
      if (doc.exists) {
        final data = doc.data()!;
        data['id'] = doc.id;
        return data;
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get document: ${e.toString()}');
    }
  }

  // Update document
  Future<void> updateDocument({
    required String collection,
    required String documentId,
    required Map<String, dynamic> data,
  }) async {
    try {
      data['updatedAt'] = FieldValue.serverTimestamp();
      await _firestore.collection(collection).doc(documentId).update(data);
    } catch (e) {
      throw Exception('Failed to update document: ${e.toString()}');
    }
  }

  // Delete document
  Future<void> deleteDocument({
    required String collection,
    required String documentId,
  }) async {
    try {
      await _firestore.collection(collection).doc(documentId).delete();
    } catch (e) {
      throw Exception('Failed to delete document: ${e.toString()}');
    }
  }

  // Get collection with optional filters
  Future<List<Map<String, dynamic>>> getCollection({
    required String collection,
    Query<Map<String, dynamic>>? query,
    int? limit,
  }) async {
    try {
      Query<Map<String, dynamic>> baseQuery = _firestore.collection(collection);
      
      if (query != null) {
        baseQuery = query;
      }
      
      if (limit != null) {
        baseQuery = baseQuery.limit(limit);
      }

      final querySnapshot = await baseQuery.get();
      return querySnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      throw Exception('Failed to get collection: ${e.toString()}');
    }
  }

  // Stream collection changes
  Stream<List<Map<String, dynamic>>> streamCollection({
    required String collection,
    Query<Map<String, dynamic>>? query,
    int? limit,
  }) {
    try {
      Query<Map<String, dynamic>> baseQuery = _firestore.collection(collection);
      
      if (query != null) {
        baseQuery = query;
      }
      
      if (limit != null) {
        baseQuery = baseQuery.limit(limit);
      }

      return baseQuery.snapshots().map((querySnapshot) {
        return querySnapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return data;
        }).toList();
      });
    } catch (e) {
      throw Exception('Failed to stream collection: ${e.toString()}');
    }
  }

  // Batch operations
  Future<void> batchWrite(List<Map<String, dynamic>> operations) async {
    try {
      final batch = _firestore.batch();
      
      for (final operation in operations) {
        final type = operation['type'] as String;
        final collection = operation['collection'] as String;
        final documentId = operation['documentId'] as String?;
        final data = operation['data'] as Map<String, dynamic>?;

        switch (type) {
          case 'create':
            if (data != null) {
              data['createdAt'] = FieldValue.serverTimestamp();
              data['updatedAt'] = FieldValue.serverTimestamp();
              if (documentId != null) {
                batch.set(_firestore.collection(collection).doc(documentId), data);
              } else {
                batch.set(_firestore.collection(collection).doc(), data);
              }
            }
            break;
          case 'update':
            if (data != null && documentId != null) {
              data['updatedAt'] = FieldValue.serverTimestamp();
              batch.update(_firestore.collection(collection).doc(documentId), data);
            }
            break;
          case 'delete':
            if (documentId != null) {
              batch.delete(_firestore.collection(collection).doc(documentId));
            }
            break;
        }
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to execute batch operations: ${e.toString()}');
    }
  }

  // Query builders for common patterns
  
  // Get documents where field equals value
  Query<Map<String, dynamic>> whereEquals(String collection, String field, dynamic value) {
    return _firestore.collection(collection).where(field, isEqualTo: value);
  }

  // Get documents where field is in array
  Query<Map<String, dynamic>> whereIn(String collection, String field, List<dynamic> values) {
    return _firestore.collection(collection).where(field, whereIn: values);
  }

  // Get documents where field is greater than value
  Query<Map<String, dynamic>> whereGreaterThan(String collection, String field, dynamic value) {
    return _firestore.collection(collection).where(field, isGreaterThan: value);
  }

  // Get documents where field is less than value
  Query<Map<String, dynamic>> whereLessThan(String collection, String field, dynamic value) {
    return _firestore.collection(collection).where(field, isLessThan: value);
  }

  // Order by field
  Query<Map<String, dynamic>> orderBy(Query<Map<String, dynamic>> query, String field, {bool descending = false}) {
    return query.orderBy(field, descending: descending);
  }

  // Limit results
  Query<Map<String, dynamic>> limitResults(Query<Map<String, dynamic>> query, int limit) {
    return query.limit(limit);
  }

  // User-specific operations
  
  // Get current user's documents
  Future<List<Map<String, dynamic>>> getCurrentUserDocuments(String collection) async {
    if (currentUserId == null) {
      throw Exception('No user signed in');
    }
    
    return await getCollection(
      collection: collection,
      query: whereEquals(collection, 'userId', currentUserId),
    );
  }

  // Stream current user's documents
  Stream<List<Map<String, dynamic>>> streamCurrentUserDocuments(String collection) {
    if (currentUserId == null) {
      throw Exception('No user signed in');
    }
    
    return streamCollection(
      collection: collection,
      query: whereEquals(collection, 'userId', currentUserId),
    );
  }

  // Company/Organization operations
  
  // Get documents for user's company
  Future<List<Map<String, dynamic>>> getCompanyDocuments({
    required String collection,
    required String companyId,
  }) async {
    return await getCollection(
      collection: collection,
      query: whereEquals(collection, 'companyId', companyId),
    );
  }

  // Stream documents for user's company
  Stream<List<Map<String, dynamic>>> streamCompanyDocuments({
    required String collection,
    required String companyId,
  }) {
    return streamCollection(
      collection: collection,
      query: whereEquals(collection, 'companyId', companyId),
    );
  }

  // Advanced queries for specific use cases
  
  // Get attendance records for date range
  Future<List<Map<String, dynamic>>> getAttendanceForDateRange({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final query = _firestore
        .collection('attendance')
        .where('userId', isEqualTo: userId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
        .orderBy('date', descending: true);

    return await getCollection(collection: 'attendance', query: query);
  }

  // Get pending leave requests
  Future<List<Map<String, dynamic>>> getPendingLeaveRequests({
    String? managerId,
  }) async {
    Query<Map<String, dynamic>> query = _firestore
        .collection('leaves')
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true);

    if (managerId != null) {
      query = query.where('managerId', isEqualTo: managerId);
    }

    return await getCollection(collection: 'leaves', query: query);
  }

  // Get active projects
  Future<List<Map<String, dynamic>>> getActiveProjects({
    String? userId,
  }) async {
    Query<Map<String, dynamic>> query = _firestore
        .collection('projects')
        .where('status', isEqualTo: 'active')
        .orderBy('createdAt', descending: true);

    if (userId != null) {
      query = query.where('teamMembers', arrayContains: userId);
    }

    return await getCollection(collection: 'projects', query: query);
  }

  // Get tasks by status
  Future<List<Map<String, dynamic>>> getTasksByStatus({
    required String status,
    String? assigneeId,
    String? projectId,
  }) async {
    Query<Map<String, dynamic>> query = _firestore
        .collection('tasks')
        .where('status', isEqualTo: status)
        .orderBy('dueDate');

    if (assigneeId != null) {
      query = query.where('assigneeId', isEqualTo: assigneeId);
    }

    if (projectId != null) {
      query = query.where('projectId', isEqualTo: projectId);
    }

    return await getCollection(collection: 'tasks', query: query);
  }

  // Get projects for a specific user
  Future<List<Map<String, dynamic>>> getProjectsForUser({
    required String userId,
  }) async {
    try {
      final query = _firestore
          .collection('projects')
          .where('teamMembers', arrayContains: userId)
          .orderBy('createdAt', descending: true);

      final querySnapshot = await query.get();
      return querySnapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data(),
      }).toList();
    } catch (e) {
      throw Exception('Failed to get projects for user: ${e.toString()}');
    }
  }

  // Get tasks for a specific project
  Future<List<Map<String, dynamic>>> getTasksForProject({
    required String projectId,
  }) async {
    try {
      final query = _firestore
          .collection('tasks')
          .where('projectId', isEqualTo: projectId)
          .orderBy('createdAt', descending: true);

      final querySnapshot = await query.get();
      return querySnapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data(),
      }).toList();
    } catch (e) {
      throw Exception('Failed to get tasks for project: ${e.toString()}');
    }
  }
}
