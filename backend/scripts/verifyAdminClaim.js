/**
 * Script to verify admin custom claim
 * 
 * This script checks if a user has the admin custom claim set.
 * Use this to verify that the admin claim was successfully applied.
 * 
 * USAGE:
 * 1. Replace ADMIN_EMAIL with your admin user's email
 * 2. Run: node scripts/verifyAdminClaim.js
 */

const admin = require('firebase-admin');
const serviceAccount = require('../serviceAccountKey.json');

// Initialize Firebase Admin SDK
admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

// ⚠️ REPLACE WITH YOUR ADMIN USER'S EMAIL
const ADMIN_EMAIL = 'your-admin@email.com'; // <-- CHANGE THIS

async function verifyAdminClaim() {
  try {
    console.log('🔍 Looking up user by email:', ADMIN_EMAIL);
    
    // Get user by email
    const user = await admin.auth().getUserByEmail(ADMIN_EMAIL);
    
    console.log('✅ User found:');
    console.log('   Email:', user.email);
    console.log('   UID:', user.uid);
    console.log('   Created:', user.metadata.creationTime);
    console.log('   Last Sign In:', user.metadata.lastSignInTime);
    
    // Check custom claims
    if (user.customClaims && user.customClaims.admin === true) {
      console.log('\n🎉 ADMIN CLAIM: ✅ SET');
      console.log('   This user has admin privileges.');
      console.log('   They can approve/reject branches in the Admin Panel.\n');
    } else {
      console.log('\n❌ ADMIN CLAIM: NOT SET');
      console.log('   This user does NOT have admin privileges.');
      console.log('\n💡 TO FIX: Run the setAdminClaim.js script:');
      console.log('   node scripts/setAdminClaim.js\n');
    }
    
  } catch (error) {
    console.error('❌ Error verifying admin claim:', error.message);
    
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
verifyAdminClaim();
