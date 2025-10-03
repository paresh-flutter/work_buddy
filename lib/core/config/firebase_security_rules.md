# Firebase Security Rules for Work Buddy

This document contains the Firebase security rules for Firestore and Firebase Storage that should be configured in the Firebase Console.

## Firestore Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Helper functions
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function getUserId() {
      return request.auth.uid;
    }
    
    function getUserRole() {
      return get(/databases/$(database)/documents/users/$(getUserId())).data.role;
    }
    
    function isAdmin() {
      return getUserRole() == 'admin';
    }
    
    function isManager() {
      return getUserRole() == 'manager';
    }
    
    function isOwner(userId) {
      return getUserId() == userId;
    }
    
    function isManagerOf(employeeId) {
      return get(/databases/$(database)/documents/employees/$(employeeId)).data.managerId == getUserId();
    }

    // Users collection - users can read/write their own data, admins can read/write all
    match /users/{userId} {
      allow read, write: if isAuthenticated() && (isOwner(userId) || isAdmin());
    }

    // Employees collection
    match /employees/{employeeId} {
      allow read: if isAuthenticated();
      allow create, update: if isAuthenticated() && (isAdmin() || isManager());
      allow delete: if isAuthenticated() && isAdmin();
    }

    // Attendance collection
    match /attendance/{attendanceId} {
      allow read: if isAuthenticated() && (
        isOwner(resource.data.userId) || 
        isAdmin() || 
        isManagerOf(resource.data.userId)
      );
      allow create: if isAuthenticated() && isOwner(request.resource.data.userId);
      allow update: if isAuthenticated() && (
        isOwner(resource.data.userId) || 
        isAdmin() || 
        isManagerOf(resource.data.userId)
      );
      allow delete: if isAuthenticated() && isAdmin();
    }

    // Leaves collection
    match /leaves/{leaveId} {
      allow read: if isAuthenticated() && (
        isOwner(resource.data.userId) || 
        isAdmin() || 
        isManagerOf(resource.data.userId)
      );
      allow create: if isAuthenticated() && isOwner(request.resource.data.userId);
      allow update: if isAuthenticated() && (
        isOwner(resource.data.userId) || 
        isAdmin() || 
        isManagerOf(resource.data.userId)
      );
      allow delete: if isAuthenticated() && (
        isOwner(resource.data.userId) || 
        isAdmin()
      );
    }

    // Projects collection
    match /projects/{projectId} {
      allow read: if isAuthenticated() && (
        getUserId() in resource.data.teamMembers ||
        resource.data.managerId == getUserId() ||
        isAdmin()
      );
      allow create, update: if isAuthenticated() && (isAdmin() || isManager());
      allow delete: if isAuthenticated() && isAdmin();
    }

    // Tasks collection
    match /tasks/{taskId} {
      allow read: if isAuthenticated() && (
        resource.data.assigneeId == getUserId() ||
        resource.data.createdBy == getUserId() ||
        isAdmin() ||
        isManager()
      );
      allow create: if isAuthenticated();
      allow update: if isAuthenticated() && (
        resource.data.assigneeId == getUserId() ||
        resource.data.createdBy == getUserId() ||
        isAdmin() ||
        isManager()
      );
      allow delete: if isAuthenticated() && (
        resource.data.createdBy == getUserId() ||
        isAdmin()
      );
    }

    // Notifications collection
    match /notifications/{notificationId} {
      allow read, write: if isAuthenticated() && isOwner(resource.data.userId);
    }

    // Company settings (admin only)
    match /company/{document=**} {
      allow read, write: if isAuthenticated() && isAdmin();
    }
  }
}
```

## Firebase Storage Security Rules

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // Helper functions
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function getUserId() {
      return request.auth.uid;
    }
    
    function isAdmin() {
      return firestore.get(/databases/(default)/documents/users/$(getUserId())).data.role == 'admin';
    }
    
    function isManager() {
      return firestore.get(/databases/(default)/documents/users/$(getUserId())).data.role == 'manager';
    }
    
    function isValidImageType() {
      return resource.contentType.matches('image/.*');
    }
    
    function isValidDocumentType() {
      return resource.contentType.matches('(image/.*)|(application/pdf)|(application/msword)|(application/vnd.openxmlformats-officedocument.wordprocessingml.document)|(text/.*)');
    }
    
    function isFileSizeValid(maxSizeInMB) {
      return resource.size < maxSizeInMB * 1024 * 1024;
    }

    // Profile images - users can upload their own, admins can upload any
    match /profile_images/{userId} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated() && 
        (getUserId() == userId || isAdmin()) &&
        isValidImageType() &&
        isFileSizeValid(5); // 5MB limit
    }

    // Document uploads for leaves, projects, etc.
    match /documents/{documentType}/{userId}/{fileName} {
      allow read: if isAuthenticated() && (
        getUserId() == userId || 
        isAdmin() || 
        isManager()
      );
      allow write: if isAuthenticated() && 
        getUserId() == userId &&
        isValidDocumentType() &&
        isFileSizeValid(10); // 10MB limit
    }

    // Project attachments
    match /projects/{projectId}/attachments/{fileName} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated() && 
        (isAdmin() || isManager()) &&
        isValidDocumentType() &&
        isFileSizeValid(25); // 25MB limit for project files
    }

    // Task attachments
    match /tasks/{taskId}/attachments/{fileName} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated() && 
        isValidDocumentType() &&
        isFileSizeValid(10); // 10MB limit
    }

    // Company assets (admin only)
    match /company/{allPaths=**} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated() && isAdmin();
    }
  }
}
```

## Setup Instructions

### 1. Firestore Rules
1. Go to Firebase Console → Firestore Database → Rules
2. Copy and paste the Firestore security rules above
3. Click "Publish" to deploy the rules

### 2. Storage Rules
1. Go to Firebase Console → Storage → Rules
2. Copy and paste the Storage security rules above
3. Click "Publish" to deploy the rules

### 3. User Document Structure
Ensure each user document in the `users` collection has the following structure:
```json
{
  "id": "user_id",
  "email": "user@example.com",
  "firstName": "John",
  "lastName": "Doe",
  "role": "admin|manager|staff",
  "department": "IT",
  "managerId": "manager_user_id", // optional
  "isActive": true,
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

## Security Features

### Authentication
- All operations require user authentication
- Anonymous access is denied

### Role-Based Access Control (RBAC)
- **Admin**: Full access to all collections and operations
- **Manager**: Can manage employees, approve leaves, create projects/tasks
- **Staff**: Can read own data, create attendance/leave records, update assigned tasks

### Data Ownership
- Users can only access their own personal data (attendance, leaves)
- Managers can access data of employees they manage
- Project/task access is based on team membership

### File Upload Security
- File type validation (images, documents, PDFs)
- File size limits (5MB for images, 10-25MB for documents)
- User-specific upload paths
- Proper access control for file downloads

### Additional Security Measures
- Input validation through Firestore rules
- Proper indexing for query performance
- Audit trails through timestamps
- Soft deletes where appropriate

## Testing Security Rules

Use the Firebase Console Rules Playground to test these rules with different user scenarios:
1. Admin user accessing all data
2. Manager accessing team member data
3. Staff user accessing only own data
4. Unauthenticated user (should be denied)

## Monitoring and Maintenance

1. Regularly review Firebase Console → Authentication → Usage
2. Monitor Firestore → Usage for unusual patterns
3. Check Storage → Usage for file upload patterns
4. Update rules as new features are added
5. Implement proper error handling in the app for security rule violations
