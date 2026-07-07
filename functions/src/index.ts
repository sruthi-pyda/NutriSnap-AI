import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

admin.initializeApp();
const db = admin.firestore();

// ==================== CONSTANTS ====================

const TRIAL_DAYS = 7;
const DAILY_SCAN_LIMIT = 10;
const DAILY_CHAT_LIMIT = 20;
const PREMIUM_ENTITLEMENT = "Premium";

// ==================== HELPERS ====================

/**
 * Get today's date string in UTC (YYYY-MM-DD).
 * Using UTC ensures consistency regardless of client timezone.
 */
function getTodayDateStringUTC(): string {
  const now = new Date();
  const y = now.getUTCFullYear();
  const m = String(now.getUTCMonth() + 1).padStart(2, "0");
  const d = String(now.getUTCDate()).padStart(2, "0");
  return `${y}-${m}-${d}`;
}

/**
 * Delete a Firestore collection in batches.
 * Firestore batch limit is 500 operations.
 */
async function deleteCollection(
  collectionRef: FirebaseFirestore.CollectionReference,
  batchSize: number = 500
): Promise<void> {
  let snapshot = await collectionRef.limit(batchSize).get();

  while (!snapshot.empty) {
    const batch = db.batch();
    snapshot.docs.forEach((doc) => {
      batch.delete(doc.ref);
    });
    await batch.commit();

    // Fetch next batch
    snapshot = await collectionRef.limit(batchSize).get();
  }
}

/**
 * Check if the user has an active premium subscription.
 * Active means: status === "active" OR (status === "trial" AND trial hasn't expired).
 */
function hasPremiumAccess(subData: FirebaseFirestore.DocumentData | undefined): boolean {
  if (!subData) return false;

  const status = subData.status as string | undefined;
  if (status === "active") return true;

  if (status === "trial") {
    const trialEndDate = subData.trialEndDate;
    if (!trialEndDate) return false;
    const endDate = trialEndDate.toDate ? trialEndDate.toDate() : new Date(trialEndDate);
    return new Date() < endDate;
  }

  return false;
}

/**
 * Check if the user's trial has expired.
 */
function isTrialExpired(subData: FirebaseFirestore.DocumentData | undefined): boolean {
  if (!subData) return false;

  const status = subData.status as string | undefined;
  if (status !== "trial") return false;

  const trialEndDate = subData.trialEndDate;
  if (!trialEndDate) return false;

  const endDate = trialEndDate.toDate ? trialEndDate.toDate() : new Date(trialEndDate);
  return new Date() >= endDate;
}

// ==================== CLOUD FUNCTIONS ====================

/**
 * startTrial
 *
 * Creates a trial with server timestamps. Uses a Firestore transaction
 * to prevent duplicate trial creation (idempotent).
 *
 * Returns: { success: true, trialEndDate: string } or { success: false, error: string }
 */
export const startTrial = functions.https.onCall(async (_data, context) => {
  // Auth check
  if (!context.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Must be logged in.");
  }

  const uid = context.auth.uid;
  const userRef = db.collection("users").doc(uid);

  try {
    const result = await db.runTransaction(async (tx) => {
      const userDoc = await tx.get(userRef);
      const userData = userDoc.data();
      const existingSub = userData?.subscription;

      // If trial already started, return existing data (idempotent)
      if (existingSub?.trialStartDate) {
        return {
          success: true,
          alreadyStarted: true,
          trialEndDate: existingSub.trialEndDate?.toDate?.()?.toISOString() ??
            existingSub.trialEndDate,
        };
      }

      // Create trial with server-side timestamps
      const now = new Date();
      const trialEnd = new Date(now.getTime() + TRIAL_DAYS * 24 * 60 * 60 * 1000);

      const subscriptionData = {
        status: "trial",
        tier: "none",
        trialStartDate: admin.firestore.Timestamp.fromDate(now),
        trialEndDate: admin.firestore.Timestamp.fromDate(trialEnd),
        revenueCatUserId: uid,
        entitlements: [PREMIUM_ENTITLEMENT],
        lastVerified: admin.firestore.Timestamp.fromDate(now),
        subscriptionStartDate: null,
        subscriptionEndDate: null,
      };

      tx.set(userRef, {subscription: subscriptionData}, {merge: true});

      return {
        success: true,
        alreadyStarted: false,
        trialEndDate: trialEnd.toISOString(),
      };
    });

    return result;
  } catch (error) {
    console.error("startTrial error:", error);
    throw new functions.https.HttpsError("internal", "Failed to start trial.");
  }
});

/**
 * useCredit
 *
 * Single call that:
 * 1. Checks subscription validity (server time)
 * 2. Premium users bypass daily limits entirely
 * 3. Free/trial users: checks daily usage limit + increments counter atomically
 *
 * Input: { type: "aiScan" | "chatMessage" }
 * Returns: { allowed: true, remaining: number } or { allowed: false, reason: string, paywallType: string }
 */
export const useCredit = functions.https.onCall(async (data, context) => {
  // Auth check
  if (!context.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Must be logged in.");
  }

  const uid = context.auth.uid;
  const type = data?.type as string | undefined;

  if (type !== "aiScan" && type !== "chatMessage") {
    throw new functions.https.HttpsError("invalid-argument", "type must be 'aiScan' or 'chatMessage'.");
  }

  const limit = type === "aiScan" ? DAILY_SCAN_LIMIT : DAILY_CHAT_LIMIT;
  const fieldUsed = type === "aiScan" ? "aiScansUsed" : "chatMessagesUsed";
  const typeLabel = type === "aiScan" ? "AI scans" : "chat messages";

  const userRef = db.collection("users").doc(uid);
  const todayStr = getTodayDateStringUTC();
  const usageRef = userRef.collection("dailyUsage").doc(todayStr);

  try {
    const result = await db.runTransaction(async (tx) => {
      const userDoc = await tx.get(userRef);
      const subData = userDoc.data()?.subscription;

      // Check if trial expired and no premium
      if (isTrialExpired(subData) && !hasPremiumAccess(subData)) {
        return {
          allowed: false,
          reason: "Your trial has expired. Subscribe to continue using THAL AI.",
          paywallType: "hard",
        };
      }

      // Check if user has no subscription/trial at all
      if (!hasPremiumAccess(subData)) {
        return {
          allowed: false,
          reason: "No active subscription or trial found.",
          paywallType: "hard",
        };
      }

      // Premium users (active subscription) bypass daily limits entirely
      const status = subData?.status as string | undefined;
      if (status === "active") {
        return {
          allowed: true,
          remaining: -1, // unlimited
        };
      }

      // Trial/free users: check and increment daily usage
      const usageDoc = await tx.get(usageRef);
      const usageData = usageDoc.data();
      const currentUsed = usageData?.[fieldUsed] ?? 0;

      if (currentUsed >= limit) {
        // Determine paywall type based on trial day
        let paywallType = "none";
        if (subData?.trialStartDate) {
          const startDate = subData.trialStartDate.toDate
            ? subData.trialStartDate.toDate()
            : new Date(subData.trialStartDate);
          const daysIn = Math.floor(
            (new Date().getTime() - startDate.getTime()) / (24 * 60 * 60 * 1000)
          );
          if (daysIn >= 3) {
            paywallType = "soft";
          }
        }

        return {
          allowed: false,
          reason: `You've used all your daily ${typeLabel}. Limits reset at midnight.`,
          paywallType: paywallType,
        };
      }

      // Increment usage atomically
      const now = admin.firestore.Timestamp.now();
      if (usageDoc.exists) {
        tx.update(usageRef, {
          [fieldUsed]: currentUsed + 1,
          lastUpdated: now,
        });
      } else {
        // Create the usage doc for today
        tx.set(usageRef, {
          date: todayStr,
          aiScansUsed: type === "aiScan" ? 1 : 0,
          aiScansLimit: DAILY_SCAN_LIMIT,
          chatMessagesUsed: type === "chatMessage" ? 1 : 0,
          chatMessagesLimit: DAILY_CHAT_LIMIT,
          lastUpdated: now,
          resetAt: now, // Will be overridden by client display logic
        });
      }

      return {
        allowed: true,
        remaining: limit - (currentUsed + 1),
      };
    });

    return result;
  } catch (error) {
    // If it's already an HttpsError, rethrow
    if (error instanceof functions.https.HttpsError) {
      throw error;
    }
    console.error("useCredit error:", error);
    throw new functions.https.HttpsError("internal", "Failed to check usage credit.");
  }
});

/**
 * syncPurchase
 *
 * Called after a successful RevenueCat purchase or restore.
 * Writes active subscription status to Firestore from server side.
 *
 * Input: {
 *   status: "active" | "cancelled" | "expired",
 *   tier: "monthly" | "yearly" | "none",
 *   productId?: string,
 *   expirationDate?: string (ISO),
 *   originalPurchaseDate?: string (ISO),
 * }
 *
 * Returns: { success: true }
 */
export const syncPurchase = functions.https.onCall(async (data, context) => {
  // Auth check
  if (!context.auth) {
    throw new functions.https.HttpsError("unauthenticated", "Must be logged in.");
  }

  const uid = context.auth.uid;
  const status = data?.status as string | undefined;
  const tier = data?.tier as string | undefined;

  if (!status || !["active", "cancelled", "expired", "none"].includes(status)) {
    throw new functions.https.HttpsError("invalid-argument", "Invalid status value.");
  }

  const userRef = db.collection("users").doc(uid);
  const now = admin.firestore.Timestamp.now();

  try {
    await db.runTransaction(async (tx) => {
      const userDoc = await tx.get(userRef);
      const existingSub = userDoc.data()?.subscription;

      console.log("🔍 syncPurchase - Input status:", status);
      console.log("🔍 syncPurchase - Existing subscription:", JSON.stringify(existingSub));

      // Check if user has an active trial
      const hasActiveTrial = existingSub?.trialStartDate &&
        existingSub?.trialEndDate &&
        new Date() < (existingSub.trialEndDate.toDate
          ? existingSub.trialEndDate.toDate()
          : new Date(existingSub.trialEndDate));

      console.log("🔍 syncPurchase - hasActiveTrial:", hasActiveTrial);

      // If RevenueCat reports "none" but user has an active trial, preserve the trial
      const finalStatus = (status === "none" && hasActiveTrial)
        ? "trial"
        : status;

      console.log("🔍 syncPurchase - Final status:", finalStatus);

      // Build updated subscription object
      const subscriptionData: Record<string, unknown> = {
        status: finalStatus,
        tier: tier ?? "none",
        revenueCatUserId: uid,
        entitlements: (finalStatus === "active" || finalStatus === "trial")
          ? [PREMIUM_ENTITLEMENT]
          : [],
        lastVerified: now,
      };

      // Set subscription dates from client data
      if (data?.originalPurchaseDate) {
        subscriptionData.subscriptionStartDate =
          admin.firestore.Timestamp.fromDate(new Date(data.originalPurchaseDate));
      }
      if (data?.expirationDate) {
        subscriptionData.subscriptionEndDate =
          admin.firestore.Timestamp.fromDate(new Date(data.expirationDate));
      }

      // Preserve existing trial dates
      if (existingSub?.trialStartDate) {
        subscriptionData.trialStartDate = existingSub.trialStartDate;
      }
      if (existingSub?.trialEndDate) {
        subscriptionData.trialEndDate = existingSub.trialEndDate;
      }

      tx.set(userRef, {subscription: subscriptionData}, {merge: true});
    });

    return {success: true};
  } catch (error) {
    console.error("syncPurchase error:", error);
    throw new functions.https.HttpsError("internal", "Failed to sync purchase.");
  }
});

/**
 * onUserDeleted
 *
 * Auth trigger that fires when a Firebase Auth user is deleted.
 * This is a safety net to clean up any leftover Firestore data.
 *
 * Deletes:
 * - users/{uid}/meals subcollection
 * - users/{uid}/dailyUsage subcollection
 * - users/{uid} main document
 */
export const onUserDeleted = functions.auth.user().onDelete(async (user) => {
  const uid = user.uid;
  console.log(`User deleted: ${uid}, cleaning up Firestore data...`);

  try {
    const userRef = db.collection("users").doc(uid);

    // Delete meals subcollection
    await deleteCollection(userRef.collection("meals"));
    console.log(`Deleted meals subcollection for user ${uid}`);

    // Delete dailyUsage subcollection
    await deleteCollection(userRef.collection("dailyUsage"));
    console.log(`Deleted dailyUsage subcollection for user ${uid}`);

    // Delete main user document
    await userRef.delete();
    console.log(`Deleted user document for user ${uid}`);

    console.log(`Successfully cleaned up all data for user ${uid}`);
  } catch (error) {
    console.error(`Error cleaning up data for user ${uid}:`, error);
    // Don't throw - we want the function to complete even if cleanup partially fails
  }
});
