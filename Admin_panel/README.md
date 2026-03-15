# Staffly Admin Panel

A production-ready React + Firebase admin dashboard for managing the Staffly platform.

## Features

✅ **Admin Authentication** - Secure login with Firebase Auth  
✅ **Dashboard** - Real-time overview of platform metrics  
✅ **Restaurants Management** - View, manage, and block restaurants  
✅ **Workers Management** - Monitor workers and their status  
✅ **KYC Approval** - Review and approve/reject worker KYC documents  
✅ **Training Approval** - Approve training completions  
✅ **Jobs Monitoring** - Track active, completed, and cancelled jobs  
✅ **Disputes Resolution** - Manage worker vs restaurant conflicts  
✅ **Payments & Payouts** - Monitor earnings and process payouts  
✅ **Notifications** - Send push notifications and announcements  
✅ **Analytics** - Platform insights with usage trends and heatmaps  

## Tech Stack

- **React 18** - UI framework
- **Vite** - Fast build tool and dev server
- **Tailwind CSS** - Utility-first styling
- **Firebase** - Backend (Auth, Firestore, Storage, Cloud Messaging)
- **React Router** - Navigation
- **Lucide React** - Icon library

## Project Structure

```
Admin_panel/
├── src/
│   ├── app/
│   │   ├── App.jsx              # Main app component
│   │   ├── routes.jsx           # Route definitions
│   │   └── ProtectedRoute.jsx   # Auth guard
│   │
│   ├── pages/                   # Page components
│   │   ├── Login.jsx
│   │   ├── Dashboard.jsx
│   │   ├── Restaurants.jsx
│   │   ├── Workers.jsx
│   │   ├── KYC.jsx
│   │   ├── Training.jsx
│   │   ├── Jobs.jsx
│   │   ├── Disputes.jsx
│   │   ├── Payments.jsx
│   │   ├── Notifications.jsx
│   │   └── Analytics.jsx
│   │
│   ├── components/              # Reusable components
│   │   ├── Sidebar.jsx
│   │   ├── Topbar.jsx
│   │   ├── StatCard.jsx
│   │   ├── Table.jsx
│   │   ├── Modal.jsx
│   │   └── ConfirmDialog.jsx
│   │
│   ├── services/                # Firebase & API services
│   │   ├── firebase.js
│   │   ├── auth.service.js
│   │   ├── users.service.js
│   │   ├── jobs.service.js
│   │   ├── kyc.service.js
│   │   ├── training.service.js
│   │   ├── dispute.service.js
│   │   ├── payments.service.js
│   │   ├── notifications.service.js
│   │   └── analytics.service.js
│   │
│   ├── utils/                   # Utility functions
│   │   ├── constants.js
│   │   └── formatters.js
│   │
│   ├── styles/                  # Global styles
│   │   └── tailwind.css
│   │
│   └── main.jsx                 # Entry point
│
├── public/                      # Static assets
├── index.html
├── package.json
├── vite.config.js
├── tailwind.config.js
├── postcss.config.js
└── README.md
```

## Setup Instructions

### Prerequisites
- Node.js 16+ and npm
- Firebase project setup (same as Flutter app)

### Installation

1. **Navigate to Admin_panel folder**
   ```bash
   cd Admin_panel
   ```

2. **Install dependencies**
   ```bash
   npm install
   ```

3. **Start development server**
   ```bash
   npm run dev
   ```
   - Opens at `http://localhost:5173`

4. **Build for production**
   ```bash
   npm run build
   ```

## Firebase Setup

The admin panel uses the same Firebase project as the worker app. The configuration is already set in `src/services/firebase.js`:

```javascript
const firebaseConfig = {
  apiKey: "AIzaSyBnqqaKhKZp1YfDEGtfRw-sYvnCRe6LgOA",
  authDomain: "staffly-app-5f3c6.firebaseapp.com",
  projectId: "staffly-app-5f3c6",
  storageBucket: "staffly-app-5f3c6.appspot.com",
  messagingSenderId: "506821649451",
  appId: "1:506821649451:web:47fdf923c8f42f8f7c63e2"
};
```

### Required Firestore Collections

The following collections must exist in Firestore:

- `admins` - Admin user records
- `workers` - Worker profiles
- `restaurants` - Restaurant profiles
- `jobs` - Job listings
- `kyc_submissions` - KYC documents
- `training_submissions` - Training records
- `disputes` - Dispute records
- `payouts` - Payout records
- `notifications_sent` - Notification history

### Authentication

Only users with an admin profile in the `admins` collection can log in. Create admin accounts:

1. Create user in Firebase Authentication
2. Add document in `admins` collection with user UID as document ID

## Key Features

### Dashboard
- Real-time statistics (workers, restaurants, jobs)
- Weekly activity chart
- Top earning workers
- Quick action buttons

### Restaurants Management
- List all restaurants with filtering
- View detailed restaurant information
- Activate/Block restaurants
- Track join dates and status

### Workers Management
- Comprehensive worker directory
- View detailed worker profiles
- Block/Unblock workers
- Monitor worker status

### KYC Approval
- Review pending KYC submissions
- View uploaded documents
- Approve with confidence
- Reject with detailed reasons

### Training Management
- List training submissions
- Review completion certificates
- Approve/Reject trainings
- Track completion scores

### Jobs Monitoring
- Monitor active jobs in real-time
- View completed jobs
- Track cancelled jobs
- See job details and assignments

### Dispute Resolution
- Track open disputes
- Review dispute details
- Resolve with winner selection
- Document resolution reasons

### Payments & Payouts
- Monitor worker earnings
- Track pending payouts
- Confirm completed payments
- View payment history

### Notifications
- Send broadcast announcements
- Target specific user groups (workers/restaurants)
- Track notification history
- Schedule/Send notifications

### Analytics
- Platform usage statistics
- Job demand by city (heatmap)
- Monthly revenue trends
- Top earning workers
- Worker and restaurant counts

## Customization

### Colors & Theme

Modify `tailwind.config.js`:
```javascript
theme: {
  extend: {
    colors: {
      primary: '#BF5700',      // Orange
      secondary: '#111111',    // Black
      // Add more colors...
    }
  }
}
```

### Add New Features

1. Create service in `src/services/`
2. Create page component in `src/pages/`
3. Add route in `src/app/routes.jsx`
4. Add menu item in `src/components/Sidebar.jsx`

## Deployment

### Firebase Hosting

1. Install Firebase CLI
   ```bash
   npm install -g firebase-tools
   ```

2. Build the project
   ```bash
   npm run build
   ```

3. Deploy to Firebase
   ```bash
   firebase deploy
   ```

### Vercel

```bash
# One-click deploy
vercel deploy
```

## API Integration

All services use Firebase Firestore. To integrate with a backend API:

1. Create service wrapper in `src/services/api.js`
2. Replace Firebase calls with API endpoints
3. Update services to use API instead

Example:
```javascript
// Before: Direct Firestore
const workers = await usersService.getAllWorkers();

// After: Via API
const response = await fetch('/api/workers');
const workers = await response.json();
```

## Performance Optimization

- Lazy loading on routes
- Memoized components
- Efficient re-renders with React hooks
- Pagination support in tables
- Image optimization

## Security

- ✅ Protected routes require authentication
- ✅ Admin-only access via Firestore rules
- ✅ No hardcoded credentials
- ✅ Firebase security rules enforcement
- ✅ HTTPS only communication

## Browser Support

- Chrome (latest)
- Firefox (latest)
- Safari (latest)
- Edge (latest)

## Troubleshooting

### "Not authorized as admin" error
- Ensure user exists in `admins` collection in Firestore
- Use correct Firebase project

### Tables showing no data
- Check browser console for errors
- Verify Firestore collections exist
- Check Firebase security rules

### Build errors
- Clear `node_modules` and `package-lock.json`
- Run `npm install` again
- Check Node.js version (16+)

## Development

### Code Style
- Use functional components
- Follow React hooks patterns
- Use Tailwind for styling
- Keep components small and reusable

### Naming Conventions
- Components: PascalCase (Dashboard.jsx)
- Services: camelCase (authService)
- Utilities: camelCase (formatters.js)
- Constants: UPPER_SNAKE_CASE

## Contributing

1. Create feature branch: `git checkout -b feature/name`
2. Make changes
3. Test thoroughly
4. Submit pull request

## License

Proprietary - Staffly App

## Support

For issues or questions:
- Check existing GitHub issues
- Review Firebase documentation
- Contact development team

---

**Built with ❤️ for Staffly**
