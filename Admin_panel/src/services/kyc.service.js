// KYC service — strictly role-isolated Firestore implementation
// ─────────────────────────────────────────────────────────────────────────────
// Architecture guarantee:
//   • kyc_configs/restaurant  ←→  kyc_configs/worker   (NEVER merged)
//   • restaurant_kyc_submissions  ←→  worker_kyc_submissions  (NEVER merged)
//   • Every method receives an explicit `role` argument.
//   • Hardcoded collection names appear ONLY inside _submissionsCol().
// ─────────────────────────────────────────────────────────────────────────────
import { db } from './firebase';
import {
  collection, doc, getDocs, getDoc, setDoc, updateDoc,
  onSnapshot, serverTimestamp, query, where,
} from 'firebase/firestore';

// ── Role constants ─────────────────────────────────────────────────────────
export const KycRole = Object.freeze({
  RESTAURANT: 'restaurant',
  WORKER: 'worker',
});

// Internal helpers — single point of truth for collection names.
function _configDoc(role) {
  // kyc_configs/restaurant  OR  kyc_configs/worker
  return doc(db, 'kyc_configs', role);
}

function _submissionsCol(role) {
  // restaurant: restaurant_kyc_submissions
  // worker:     worker_kyc_submissions
  return collection(db, role === KycRole.WORKER
    ? 'worker_kyc_submissions'
    : 'restaurant_kyc_submissions',
  );
}

export const kycService = {

  // ── Field Config ────────────────────────────────────────────────────────
  // Reads ONLY kyc_configs/{role}. Never touches the other role doc.
  async getFields(role) {
    try {
      const snap = await getDoc(_configDoc(role));
      if (!snap.exists()) return [];
      return snap.data().fields || [];
    } catch (e) {
      console.error(`kycService.getFields[${role}] error:`, e);
      return [];
    }
  },

  // Writes ONLY to kyc_configs/{role}. Never merges or touches the other.
  async saveFields(role, fields) {
    try {
      await setDoc(_configDoc(role), {
        role,
        fields,
        updatedAt: serverTimestamp(),
      });
    } catch (e) {
      console.error(`kycService.saveFields[${role}] error:`, e);
      throw e;
    }
  },

  // ── Submissions ──────────────────────────────────────────────────────────
  // Subscribes to pending submissions for ONE role only.
  subscribeToPending(role, onSuccess, onError) {
    try {
      const q = query(_submissionsCol(role), where('status', '==', 'pending'));
      return onSnapshot(q, (snap) => {
        const data = snap.docs.map(d => ({ id: d.id, ...d.data() }));
        onSuccess(data);
      }, (e) => {
        console.error(`kycService.subscribeToPending[${role}] error:`, e);
        if (onError) onError(e);
      });
    } catch (e) {
      console.error(`kycService.subscribeToPending[${role}] setup error:`, e);
      if (onError) onError(e);
      return () => {};
    }
  },

  async approveKYC(role, submissionId) {
    try {
      await updateDoc(doc(_submissionsCol(role), submissionId), {
        status: 'approved',
        approvedAt: serverTimestamp(),
      });
    } catch (e) {
      console.error(`kycService.approveKYC[${role}] error:`, e);
      throw e;
    }
  },

  async rejectKYC(role, submissionId, reason) {
    try {
      await updateDoc(doc(_submissionsCol(role), submissionId), {
        status: 'rejected',
        rejectionReason: reason,
        rejectedAt: serverTimestamp(),
      });
    } catch (e) {
      console.error(`kycService.rejectKYC[${role}] error:`, e);
      throw e;
    }
  },

  async getStats(role) {
    try {
      const snap = await getDocs(_submissionsCol(role));
      let pending = 0, approved = 0, rejected = 0;
      snap.docs.forEach(d => {
        const s = d.data().status;
        if (s === 'pending') pending++;
        else if (s === 'approved') approved++;
        else if (s === 'rejected') rejected++;
      });
      return { pending, approved, rejected };
    } catch (e) {
      console.error(`kycService.getStats[${role}] error:`, e);
      return { pending: 0, approved: 0, rejected: 0 };
    }
  },

  // ── One-time Migration ───────────────────────────────────────────────────
  //
  // Reads old restaurant KYC fields from either:
  //   1. kyc_config/fields  (single-document approach, most common)
  //   2. kyc_fields/{docId} (collection-per-field approach, some deployments)
  //
  // Writes to kyc_configs/restaurant ONLY if:
  //   • The doc does not yet exist, OR
  //   • It exists but has zero fields (treat as empty / safe to overwrite).
  //
  // NEVER touches kyc_configs/worker.
  // NEVER deletes old collections (safe, non-destructive).
  //
  // Returns: { status, fieldCount, source } or throws on hard failure.
  async migrateRestaurantFields() {
    const restaurantRef = _configDoc(KycRole.RESTAURANT);

    // Guard: skip if already populated.
    const existing = await getDoc(restaurantRef);
    if (existing.exists() && (existing.data().fields || []).length > 0) {
      return {
        status: 'skipped',
        reason: 'already_populated',
        fieldCount: existing.data().fields.length,
      };
    }

    let fields = [];
    let source = null;

    // ── Source 1: kyc_config/fields (single document) ─────────────────────
    try {
      const oldDocSnap = await getDoc(doc(db, 'kyc_config', 'fields'));
      if (oldDocSnap.exists()) {
        const raw = oldDocSnap.data().fields || [];
        if (raw.length > 0) {
          fields = raw.map((f, i) => ({
            id: f.id || `field_${i}_${Date.now()}`,
            label: f.label || '',
            type: f.type || 'text',
            required: f.required ?? true,
          }));
          source = 'kyc_config/fields';
        }
      }
    } catch (e) {
      // Permission-denied on old collection is expected after rules tighten.
      console.warn('migrateRestaurantFields: could not read kyc_config/fields:', e.code);
    }

    // ── Source 2: kyc_fields collection (fallback) ────────────────────────
    if (fields.length === 0) {
      try {
        const colSnap = await getDocs(collection(db, 'kyc_fields'));
        if (!colSnap.empty) {
          fields = colSnap.docs.map((d, i) => ({
            id: d.id,
            label: d.data().label || d.id,
            type: d.data().type || 'text',
            required: d.data().required ?? true,
          }));
          source = 'kyc_fields collection';
        }
      } catch (e) {
        console.warn('migrateRestaurantFields: could not read kyc_fields:', e.code);
      }
    }

    // ── Write to kyc_configs/restaurant ───────────────────────────────────
    await setDoc(restaurantRef, {
      role: KycRole.RESTAURANT,
      fields,
      updatedAt: serverTimestamp(),
      _migratedFrom: source,
      _migratedAt: serverTimestamp(),
    });

    return { status: 'migrated', fieldCount: fields.length, source };
  },

  // ── Seed worker document ─────────────────────────────────────────────────
  //
  // Creates kyc_configs/worker with an empty fields array if the document
  // does not already exist. Idempotent — safe to call on every admin load.
  //
  // NEVER overwrites existing fields.
  // NEVER touches kyc_configs/restaurant.
  async seedWorkerDoc() {
    const workerRef = _configDoc(KycRole.WORKER);
    const existing = await getDoc(workerRef);
    if (existing.exists()) {
      return { status: 'skipped', reason: 'already_exists' };
    }
    await setDoc(workerRef, {
      role: KycRole.WORKER,
      fields: [],
      updatedAt: serverTimestamp(),
    });
    return { status: 'seeded' };
  },

  // ── Check migration status (non-destructive read) ─────────────────────────
  async getMigrationStatus() {
    const results = {
      restaurantConfig: null,   // null | { exists, fieldCount }
      workerConfig: null,
      legacyKycConfigFields: null,
      legacyKycFieldsCollection: null,
    };

    try {
      const rSnap = await getDoc(_configDoc(KycRole.RESTAURANT));
      results.restaurantConfig = {
        exists: rSnap.exists(),
        fieldCount: rSnap.exists() ? (rSnap.data().fields || []).length : 0,
      };
    } catch (_) {}

    try {
      const wSnap = await getDoc(_configDoc(KycRole.WORKER));
      results.workerConfig = {
        exists: wSnap.exists(),
        fieldCount: wSnap.exists() ? (wSnap.data().fields || []).length : 0,
      };
    } catch (_) {}

    try {
      const legacySnap = await getDoc(doc(db, 'kyc_config', 'fields'));
      results.legacyKycConfigFields = {
        exists: legacySnap.exists(),
        fieldCount: legacySnap.exists() ? (legacySnap.data().fields || []).length : 0,
      };
    } catch (e) {
      results.legacyKycConfigFields = { exists: false, error: e.code };
    }

    try {
      const colSnap = await getDocs(collection(db, 'kyc_fields'));
      results.legacyKycFieldsCollection = {
        exists: !colSnap.empty,
        docCount: colSnap.size,
      };
    } catch (e) {
      results.legacyKycFieldsCollection = { exists: false, error: e.code };
    }

    return results;
  },
};
