/**
 * Script to set admin custom claim for Admin Panel user
 * 
 * This script grants admin privileges to a user by setting a custom claim.
 * Admin users can:
 * - View all branches (not just their own)
 * - Approve or reject branch registration requests
 * - Update any branch including approvalStatus field
 * 
 * USAGE:
 * 1. Replace ADMIN_EMAIL with your admin user's email
 * 2. Run: node scripts/setAdminClaim.js
 * 3. User must sign out and sign in again for claim to take effect
 */

const admin = require('firebase-admin');
const serviceAccount = require('../serviceAccountKey.json');

// Initialize Firebase Admin SDK
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

// ⚠️ REPLACE WITH YOUR ADMIN USER'S EMAIL
const ADMIN_EMAIL = 'your-admin@email.com'; // <-- CHANGE THIS

async function setAdminClaim() {
  try {
    console.log('🔍 Looking up user by email:', ADMIN_EMAIL);
    
    // Get user by email
    const user = await admin.auth().getUserByEmail(ADMIN_EMAIL);
    
    console.log('✅ User found:');
    console.log('   Email:', user.email);
    console.log('   UID:', user.uid);
    
    // Set admin custom claim
    await admin.auth().setCustomUserClaims(user.uid, { admin: true });
    
    console.log('\n🎉 Admin claim successfully set!');
    console.log('\n⚠️  IMPORTANT: User must sign out and sign in again for the claim to take effect.');
    console.log('   1. Go to Admin Panel');
    console.log('   2. Sign out');
    console.log('   3. Sign in again');
    console.log('   4. The admin privileges will now be active\n');
    
  } catch (error) {
    console.error('❌ Error setting admin claim:', error.message);
    
    if (error.code === 'auth/user-not-found') {
      console.error('\n💡 SOLUTION: Make sure the email address is correct and the user exists in Firebase Authentication.');
      console.error('   1. Go to Firebase Console → Authentication → Users');
      console.error('   2. Verify the email exists');
      console.error('   3. Update ADMIN_EMAIL in this script\n');
    }
  }
  
  process.exit(0);
}

// Run the function
setAdminClaim();
