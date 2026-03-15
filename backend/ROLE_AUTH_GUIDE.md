# User Role & Auth System

## 🎯 How It Works

### Role Assignment

When a user authenticates for the first time, their role is automatically determined by the client app type:

```
Worker App → role: "worker"
Restaurant App → role: "restaurant"
Admin → manually assigned (not auto-created)
```

### Client-Side Implementation

Mobile apps must send a custom header with requests:

```javascript
// Worker App
headers: {
  'Authorization': 'Bearer <firebase_token>',
  'x-client-type': 'worker'
}

// Restaurant App
headers: {
  'Authorization': 'Bearer <firebase_token>',
  'x-client-type': 'restaurant'
}
```

### Auto User Creation

On first authenticated request:
1. Firebase token is verified
2. Backend checks if user document exists in Firestore
3. If not exists → creates user document with role from `x-client-type` header
4. User document is attached to `req.user`

### User Document Structure

```typescript
users/{uid}
{
  uid: string
  email: string
  role: "worker" | "restaurant" | "admin"
  status: "active" | "blocked"
  createdAt: Timestamp
  updatedAt?: Timestamp
}
```

## 🔐 Middleware

### `authenticate`
Verifies Firebase token and loads user document.

```typescript
import { authenticate } from '../middlewares/auth.middleware';

router.get('/endpoint', authenticate, (req, res) => {
  // req.user is available
  console.log(req.user.role); // "worker" | "restaurant" | "admin"
});
```

### `requireRole(...roles)`
Restricts access to specific roles.

```typescript
import { requireRole } from '../middlewares/role.middleware';

// Only workers can access
router.get('/worker-only', authenticate, requireRole('worker'), handler);

// Workers or restaurants can access
router.get('/multiple', authenticate, requireRole('worker', 'restaurant'), handler);

// Only admins
router.post('/admin', authenticate, requireRole('admin'), handler);
```

## 📡 API Endpoints

### GET /api/me
Returns current user information.

**Headers:**
```
Authorization: Bearer <firebase_token>
x-client-type: worker | restaurant
```

**Response:**
```json
{
  "uid": "abc123",
  "email": "user@example.com",
  "role": "worker",
  "status": "active"
}
```

## 🚫 Blocked Users

If user status is "blocked", authentication middleware returns:
```json
{
  "error": "Forbidden",
  "message": "Your account has been blocked. Please contact support."
}
```

## 🛠️ Usage Examples

### Protect Route by Role

```typescript
// Only restaurants can post shifts
router.post(
  '/shifts',
  authenticate,
  requireRole('restaurant'),
  postShiftHandler
);

// Only workers can apply
router.post(
  '/apply',
  authenticate,
  requireRole('worker'),
  applyHandler
);

// Admin only
router.put(
  '/approve-restaurant/:id',
  authenticate,
  requireRole('admin'),
  approveHandler
);
```

### Access User Info in Handler

```typescript
router.get('/my-data', authenticate, (req, res) => {
  const { uid, role, email } = req.user!;
  
  if (role === 'worker') {
    // Worker-specific logic
  } else if (role === 'restaurant') {
    // Restaurant-specific logic
  }
});
```

## ⚙️ Services

### `user.service.ts`

```typescript
import { getUserDocument, createUserDocument, getOrCreateUser } from '../services/user.service';

// Get existing user
const user = await getUserDocument(uid);

// Create new user
const newUser = await createUserDocument(uid, email, 'worker');

// Get or auto-create
const user = await getOrCreateUser(uid, email, 'worker');
```

## 🔄 Flow Diagram

```
Client Request
    ↓
[authenticate middleware]
    ↓
Verify Firebase Token
    ↓
Check Firestore: users/{uid}
    ↓
    ├─ Exists → Load user doc
    └─ Not Exists → Create user doc (role from x-client-type)
    ↓
Check if blocked
    ↓
Attach req.user
    ↓
[requireRole middleware] (optional)
    ↓
Check role matches
    ↓
Route Handler
```

## 📋 Testing

### Test with cURL

```bash
# Get user info
curl -H "Authorization: Bearer <token>" \
     -H "x-client-type: worker" \
     http://localhost:5000/api/me

# Test role-based access
curl -H "Authorization: Bearer <token>" \
     -H "x-client-type: restaurant" \
     http://localhost:5000/api/restaurant-only
```

### Expected Behavior

1. **First request (new user):**
   - User document is created
   - Role assigned based on `x-client-type`
   - Returns user info

2. **Subsequent requests:**
   - User document loaded from Firestore
   - No new document created

3. **Wrong role:**
   - 403 Forbidden
   - "Access denied. Required role: ..."

4. **Blocked user:**
   - 403 Forbidden
   - "Your account has been blocked..."
