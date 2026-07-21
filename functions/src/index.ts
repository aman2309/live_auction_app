import * as admin from "firebase-admin";
import { onSchedule } from "firebase-functions/v2/scheduler";
import {
  onDocumentCreated,
  onDocumentUpdated,
} from "firebase-functions/v2/firestore";
import { FieldValue } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";

admin.initializeApp();
const db = admin.firestore();
const messaging = getMessaging();

const AUCTIONS = "auctions";
const BIDS = "bids";
const WINNERS = "winners";
const USERS = "users";
const NOTIFICATIONS = "notifications";
const PARTICIPANTS = "participants";

interface NotificationData {
  userId: string;
  title: string;
  body: string;
  type: string;
  referenceId: string;
}

// ─────────────────────────────────────────────────────────────────
// HELPER: Send FCM push notification to a user
// ─────────────────────────────────────────────────────────────────

async function sendPushNotification(
  userId: string,
  title: string,
  body: string,
  data: Record<string, string>
): Promise<void> {
  try {
    const userSnap = await db.collection(USERS).doc(userId).get();
    if (!userSnap.exists) return;

    const userData = userSnap.data()!;
    const fcmToken = userData.fcmToken as string | undefined;

    if (!fcmToken || fcmToken === "") return;

    const message: admin.messaging.Message = {
      token: fcmToken,
      notification: { title, body },
      data,
      android: {
        priority: "high",
        notification: {
          channelId: "live_auction_default",
          priority: "high",
        },
      },
      apns: {
        payload: {
          aps: {
            alert: { title, body },
            sound: "default",
            badge: 1,
          },
        },
      },
    };

    await messaging.send(message);
  } catch (error: any) {
    if (
      error.code === "messaging/registration-token-not-registered" ||
      error.code === "messaging/invalid-registration-token"
    ) {
      await db
        .collection(USERS)
        .doc(userId)
        .update({ fcmToken: FieldValue.delete() });
    }
  }
}

// ─────────────────────────────────────────────────────────────────
// SCHEDULED: Process expired auctions every minute
// ─────────────────────────────────────────────────────────────────

export const processExpiredAuctions = onSchedule(
  {
    schedule: "every 1 minutes",
    timeZone: "UTC",
    retryConfig: { retryCount: 3 },
    memory: "256MiB",
  },
  async () => {
    const now = Timestamp.now();

    const expiredSnap = await db
      .collection(AUCTIONS)
      .where("status", "==", "active")
      .where("endTime", "<=", now)
      .limit(50)
      .get();

    if (expiredSnap.empty) {
      console.log("No expired auctions to process");
      return;
    }

    console.log(`Processing ${expiredSnap.size} expired auction(s)`);

    const results = await Promise.allSettled(
      expiredSnap.docs.map((doc) => processAuction(doc))
    );

    const succeeded = results.filter((r) => r.status === "fulfilled").length;
    const failed = results.filter((r) => r.status === "rejected").length;

    console.log(
      `Finished: ${succeeded} succeeded, ${failed} failed out of ${expiredSnap.size}`
    );
  }
);

async function processAuction(auctionDoc: admin.firestore.DocumentSnapshot) {
  const auctionRef = auctionDoc.ref;

  await db.runTransaction(async (txn) => {
    const snap = await txn.get(auctionRef);
    if (!snap.exists) return;

    const data = snap.data()!;
    if (data.status !== "active") return;
    if (data.winnerId != null && data.winnerId !== "") return;

    const highestBidId = data.highestBidId as string | null;
    const sellerId = data.sellerId as string;
    const currentPrice = (data.currentPrice ?? 0) as number;
    const title = (data.title ?? "") as string;

    if (!highestBidId || highestBidId === "") {
      txn.update(auctionRef, {
        status: "ended",
        winnerId: null,
        winnerBidId: null,
        updatedAt: FieldValue.serverTimestamp(),
      });

      const noBidNotifRef = db.collection(NOTIFICATIONS).doc();
      txn.set(noBidNotifRef, {
        userId: sellerId,
        title: "Auction Ended",
        body: `"${title}" ended with no bids.`,
        type: "auction_ended",
        referenceId: snap.id,
        isRead: false,
        createdAt: FieldValue.serverTimestamp(),
      });

      console.log(`Auction ${snap.id} ended with no bids`);

      await sendPushNotification(
        sellerId,
        "Auction Ended",
        `"${title}" ended with no bids.`,
        { type: "auction_ended", referenceId: snap.id }
      );
      return;
    }

    const bidRef = db.collection(BIDS).doc(highestBidId);
    const bidSnap = await txn.get(bidRef);

    if (!bidSnap.exists) {
      txn.update(auctionRef, {
        status: "ended",
        winnerId: null,
        winnerBidId: null,
        updatedAt: FieldValue.serverTimestamp(),
      });
      console.log(
        `Auction ${snap.id}: highest bid ${highestBidId} not found, ending without winner`
      );
      return;
    }

    const bidData = bidSnap.data()!;
    const winnerId = bidData.bidderId as string;
    const bidderName = (bidData.bidderName ?? "Anonymous") as string;
    const bidderPhotoURL = (bidData.bidderPhotoURL ?? null) as string | null;

    const winnerRef = db.collection(WINNERS).doc();
    txn.set(winnerRef, {
      auctionId: snap.id,
      auctionTitle: title,
      winnerId: winnerId,
      winnerName: bidderName,
      winnerPhotoURL: bidderPhotoURL,
      winningBidId: highestBidId,
      winningAmount: currentPrice,
      sellerId: sellerId,
      status: "pending",
      createdAt: FieldValue.serverTimestamp(),
      updatedAt: FieldValue.serverTimestamp(),
    });

    txn.update(auctionRef, {
      status: "ended",
      winnerId: winnerId,
      winnerBidId: highestBidId,
      updatedAt: FieldValue.serverTimestamp(),
    });

    const winnerUserRef = db.collection(USERS).doc(winnerId);
    txn.set(
      winnerUserRef,
      {
        totalWins: FieldValue.increment(1),
        updatedAt: FieldValue.serverTimestamp(),
      },
      { merge: true }
    );

    const winnerNotifRef = db.collection(NOTIFICATIONS).doc();
    txn.set(winnerNotifRef, {
      userId: winnerId,
      title: "You Won!",
      body: `Congratulations! You won "${title}" for $${currentPrice.toFixed(2)}.`,
      type: "auction_won",
      referenceId: snap.id,
      isRead: false,
      createdAt: FieldValue.serverTimestamp(),
    });

    const sellerNotifRef = db.collection(NOTIFICATIONS).doc();
    txn.set(sellerNotifRef, {
      userId: sellerId,
      title: "Auction Ended",
      body: `"${title}" was won by ${bidderName} for $${currentPrice.toFixed(2)}.`,
      type: "auction_ended",
      referenceId: snap.id,
      isRead: false,
      createdAt: FieldValue.serverTimestamp(),
    });

    console.log(
      `Auction ${snap.id}: winner ${bidderName} (${winnerId}) at $${currentPrice} — winner doc ${winnerRef.id} created`
    );

    await Promise.all([
      sendPushNotification(
        winnerId,
        "You Won!",
        `Congratulations! You won "${title}" for $${currentPrice.toFixed(2)}.`,
        { type: "auction_won", referenceId: snap.id }
      ),
      sendPushNotification(
        sellerId,
        "Auction Ended",
        `"${title}" was won by ${bidderName} for $${currentPrice.toFixed(2)}.`,
        { type: "auction_ended", referenceId: snap.id }
      ),
    ]);
  });
}

// ─────────────────────────────────────────────────────────────────
// TRIGGER: On new bid — notify seller + previous highest bidder
// ─────────────────────────────────────────────────────────────────

export const onBidCreated = onDocumentCreated(
  {
    document: "bids/{bidId}",
    memory: "256MiB",
  },
  async (event) => {
    const bidData = event.data?.data();
    if (!bidData) return;

    const auctionId = bidData.auctionId as string;
    const bidderId = bidData.bidderId as string;
    const bidderName = (bidData.bidderName ?? "Anonymous") as string;
    const amount = (bidData.amount ?? 0) as number;

    const auctionSnap = await db.collection(AUCTIONS).doc(auctionId).get();
    if (!auctionSnap.exists) return;

    const auctionData = auctionSnap.data()!;
    const sellerId = auctionData.sellerId as string;
    const title = (auctionData.title ?? "") as string;
    const previousHighestBidId = auctionData.highestBidId as string | null;

    if (sellerId !== bidderId) {
      const notifRef = db.collection(NOTIFICATIONS).doc();
      await notifRef.set({
        userId: sellerId,
        title: "New Bid",
        body: `${bidderName} placed a bid of $${amount.toFixed(2)} on "${title}".`,
        type: "bid_placed",
        referenceId: auctionId,
        isRead: false,
        createdAt: FieldValue.serverTimestamp(),
      });

      await sendPushNotification(
        sellerId,
        "New Bid",
        `${bidderName} placed a bid of $${amount.toFixed(2)} on "${title}".`,
        { type: "bid_placed", referenceId: auctionId }
      );
    }

    if (previousHighestBidId && previousHighestBidId !== "") {
      const prevBidSnap = await db
        .collection(BIDS)
        .doc(previousHighestBidId)
        .get();

      if (prevBidSnap.exists) {
        const prevBidData = prevBidSnap.data()!;
        const prevBidderId = prevBidData.bidderId as string;

        if (prevBidderId !== bidderId) {
          const outbidNotifRef = db.collection(NOTIFICATIONS).doc();
          await outbidNotifRef.set({
            userId: prevBidderId,
            title: "You've Been Outbid",
            body: `Someone bid $${amount.toFixed(2)} on "${title}". Place a higher bid to stay ahead!`,
            type: "outbid",
            referenceId: auctionId,
            isRead: false,
            createdAt: FieldValue.serverTimestamp(),
          });

          await sendPushNotification(
            prevBidderId,
            "You've Been Outbid",
            `Someone bid $${amount.toFixed(2)} on "${title}". Place a higher bid to stay ahead!`,
            { type: "outbid", referenceId: auctionId }
          );
        }
      }
    }

    console.log(
      `Bid ${event.data?.id}: notified seller + outbid user for auction ${auctionId}`
    );
  }
);

// ─────────────────────────────────────────────────────────────────
// TRIGGER: On auction created — notify seller
// ─────────────────────────────────────────────────────────────────

export const onAuctionCreated = onDocumentCreated(
  {
    document: "auctions/{auctionId}",
    memory: "256MiB",
  },
  async (event) => {
    const auctionData = event.data?.data();
    if (!auctionData) return;

    const auctionId = event.params.auctionId;
    const sellerId = auctionData.sellerId as string;
    const title = (auctionData.title ?? "") as string;
    const status = (auctionData.status ?? "pending") as string;

    if (status === "active") {
      const notifRef = db.collection(NOTIFICATIONS).doc();
      await notifRef.set({
        userId: sellerId,
        title: "Auction Created",
        body: `Your auction "${title}" is now live!`,
        type: "auction_started",
        referenceId: auctionId,
        isRead: false,
        createdAt: FieldValue.serverTimestamp(),
      });

      await sendPushNotification(
        sellerId,
        "Auction Created",
        `Your auction "${title}" is now live!`,
        { type: "auction_started", referenceId: auctionId }
      );
    } else {
      const startTime = auctionData.startTime as admin.firestore.Timestamp;
      const startStr = startTime
        ? new Date(startTime.toDate()).toLocaleString()
        : "the scheduled time";

      const notifRef = db.collection(NOTIFICATIONS).doc();
      await notifRef.set({
        userId: sellerId,
        title: "Auction Scheduled",
        body: `Your auction "${title}" is scheduled for ${startStr}.`,
        type: "auction_scheduled",
        referenceId: auctionId,
        isRead: false,
        createdAt: FieldValue.serverTimestamp(),
      });

      await sendPushNotification(
        sellerId,
        "Auction Scheduled",
        `Your auction "${title}" is scheduled for ${startStr}.`,
        { type: "auction_scheduled", referenceId: auctionId }
      );
    }

    console.log(
      `Auction ${auctionId} created (${status}) — notified seller ${sellerId}`
    );
  }
);

// ─────────────────────────────────────────────────────────────────
// TRIGGER: On auction updated — notify participants when auction starts
// ─────────────────────────────────────────────────────────────────

export const onAuctionUpdated = onDocumentUpdated(
  {
    document: "auctions/{auctionId}",
    memory: "256MiB",
  },
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after) return;

    const auctionId = event.params.auctionId;
    const title = (after.title ?? "") as string;

    if (before.status === "active" && after.status === "ended") {
      console.log(`Auction ${auctionId}: active → ended (handled by processExpiredAuctions)`);
    }

    if (before.status === "ended" && after.status === "completed") {
      console.log(`Auction ${auctionId}: ended → completed (handled by onWinnerStatusChanged)`);
    }

    if (before.status === "pending" && after.status === "active") {
      console.log(`Auction ${auctionId}: pending → active (handled by processPendingAuctions)`);
    }
  }
);

// ─────────────────────────────────────────────────────────────────
// SCHEDULED: Send ending-soon notifications (every 5 minutes)
// ─────────────────────────────────────────────────────────────────

export const sendEndingSoonNotifications = onSchedule(
  {
    schedule: "every 5 minutes",
    timeZone: "UTC",
    retryConfig: { retryCount: 2 },
    memory: "256MiB",
  },
  async () => {
    const now = Timestamp.now();
    const fiveMinutesFromNow = Timestamp.fromDate(
      new Date(Date.now() + 5 * 60 * 1000)
    );
    const thirtyMinutesFromNow = Timestamp.fromDate(
      new Date(Date.now() + 30 * 60 * 1000)
    );

    const endingSoonSnap = await db
      .collection(AUCTIONS)
      .where("status", "==", "active")
      .where("endTime", ">", fiveMinutesFromNow)
      .where("endTime", "<=", thirtyMinutesFromNow)
      .limit(100)
      .get();

    if (endingSoonSnap.empty) {
      console.log("No auctions ending soon");
      return;
    }

    console.log(
      `Found ${endingSoonSnap.size} auction(s) ending soon — sending notifications`
    );

    for (const auctionDoc of endingSoonSnap.docs) {
      const auctionData = auctionDoc.data();
      const title = (auctionData.title ?? "") as string;
      const endTime = auctionData.endTime as admin.firestore.Timestamp;
      const minutesLeft = Math.round(
        (endTime.toDate().getTime() - Date.now()) / 60000
      );

      const participantsSnap = await db
        .collection(PARTICIPANTS)
        .where("auctionId", "==", auctionDoc.id)
        .get();

      if (participantsSnap.empty) continue;

      const participantUserIds = new Set<string>();
      for (const doc of participantsSnap.docs) {
        participantUserIds.add(doc.data().userId as string);
      }

      const notifications: Promise<void>[] = [];

      for (const participantId of participantUserIds) {
        const notifRef = db.collection(NOTIFICATIONS).doc();
        notifications.push(
          notifRef.set({
            userId: participantId,
            title: "Auction Ending Soon",
            body: `"${title}" ends in ${minutesLeft} minute${minutesLeft !== 1 ? "s" : ""}!`,
            type: "auction_ending_soon",
            referenceId: auctionDoc.id,
            isRead: false,
            createdAt: FieldValue.serverTimestamp(),
          })
        );

        notifications.push(
          sendPushNotification(
            participantId,
            "Auction Ending Soon",
            `"${title}" ends in ${minutesLeft} minute${minutesLeft !== 1 ? "s" : ""}!`,
            { type: "auction_ending_soon", referenceId: auctionDoc.id }
          )
        );
      }

      await Promise.all(notifications);
    }

    console.log("Ending-soon notifications sent");
  }
);

// ─────────────────────────────────────────────────────────────────
// SCHEDULED: Process pending auctions → active (every 30 seconds)
// Activates auctions whose startTime has been reached
// ─────────────────────────────────────────────────────────────────

export const processPendingAuctions = onSchedule(
  {
    schedule: "every 30 seconds",
    timeZone: "UTC",
    retryConfig: { retryCount: 3 },
    memory: "256MiB",
  },
  async () => {
    const now = Timestamp.now();

    const pendingSnap = await db
      .collection(AUCTIONS)
      .where("status", "==", "pending")
      .where("startTime", "<=", now)
      .limit(50)
      .get();

    if (pendingSnap.empty) {
      console.log("No pending auctions to activate");
      return;
    }

    console.log(`Activating ${pendingSnap.size} pending auction(s)`);

    const results = await Promise.allSettled(
      pendingSnap.docs.map((doc) => activateAuction(doc))
    );

    const succeeded = results.filter((r) => r.status === "fulfilled").length;
    const failed = results.filter((r) => r.status === "rejected").length;

    console.log(
      `Activation finished: ${succeeded} succeeded, ${failed} failed out of ${pendingSnap.size}`
    );
  }
);

async function activateAuction(
  auctionDoc: admin.firestore.DocumentSnapshot
) {
  const auctionRef = auctionDoc.ref;

  await db.runTransaction(async (txn) => {
    const snap = await txn.get(auctionRef);
    if (!snap.exists) return;

    const data = snap.data()!;
    if (data.status !== "pending") return;

    const startTime = data.startTime as admin.firestore.Timestamp;
    const now = Timestamp.now();

    if (startTime.toDate().getTime() > now.toDate().getTime()) return;

    txn.update(auctionRef, {
      status: "active",
      updatedAt: FieldValue.serverTimestamp(),
    });

    console.log(`Auction ${snap.id} activated (pending → active)`);
  });

  const auctionData = auctionDoc.data()!;
  const sellerId = auctionData.sellerId as string;
  const title = (auctionData.title ?? "") as string;
  const auctionId = auctionDoc.id;

  const participantsSnap = await db
    .collection(PARTICIPANTS)
    .where("auctionId", "==", auctionId)
    .get();

  const notifyIds: string[] = [];

  if (sellerId) notifyIds.push(sellerId);

  for (const doc of participantsSnap.docs) {
    const uid = doc.data().userId as string;
    if (uid && uid !== sellerId) notifyIds.push(uid);
  }

  if (notifyIds.length === 0) return;

  const notifications: Promise<void>[] = [];

  for (const userId of notifyIds) {
    const notifRef = db.collection(NOTIFICATIONS).doc();
    notifications.push(
      notifRef.set({
        userId,
        title: "Auction Started",
        body: `"${title}" is now live! Place your bids.`,
        type: "auction_started",
        referenceId: auctionId,
        isRead: false,
        createdAt: FieldValue.serverTimestamp(),
      })
    );

    notifications.push(
      sendPushNotification(
        userId,
        "Auction Started",
        `"${title}" is now live! Place your bids.`,
        { type: "auction_started", referenceId: auctionId }
      )
    );
  }

  await Promise.all(notifications);
  console.log(
    `Auction ${auctionId}: notified ${notifyIds.length} user(s) on activation`
  );
}

// ─────────────────────────────────────────────────────────────────
// TRIGGER: On winner confirmed → mark auction as completed
// ─────────────────────────────────────────────────────────────────

export const onWinnerStatusChanged = onDocumentUpdated(
  {
    document: "winners/{winnerId}",
    memory: "256MiB",
  },
  async (event) => {
    const before = event.data?.before.data();
    const after = event.data?.after.data();
    if (!before || !after) return;

    if (before.status === after.status) return;

    const winnerId = event.params.winnerId;
    const auctionId = after.auctionId as string;
    const winnerUserId = after.winnerId as string;
    const sellerId = after.sellerId as string;
    const title = (after.auctionTitle ?? "") as string;

    if (after.status === "confirmed") {
      const auctionRef = db.collection(AUCTIONS).doc(auctionId);

      await db.runTransaction(async (txn) => {
        const auctionSnap = await txn.get(auctionRef);
        if (!auctionSnap.exists) return;

        const auctionData = auctionSnap.data()!;
        if (auctionData.status !== "ended") return;

        txn.update(auctionRef, {
          status: "completed",
          updatedAt: FieldValue.serverTimestamp(),
        });
      });

      const notifications: Promise<void>[] = [];

      const winnerNotifRef = db.collection(NOTIFICATIONS).doc();
      notifications.push(
        winnerNotifRef.set({
          userId: winnerUserId,
          title: "Auction Confirmed",
          body: `The seller confirmed your win on "${title}". Thank you!`,
          type: "auction_confirmed",
          referenceId: auctionId,
          isRead: false,
          createdAt: FieldValue.serverTimestamp(),
        })
      );

      notifications.push(
        sendPushNotification(
          winnerUserId,
          "Auction Confirmed",
          `The seller confirmed your win on "${title}".`,
          { type: "auction_confirmed", referenceId: auctionId }
        )
      );

      await Promise.all(notifications);
      console.log(
        `Auction ${auctionId}: winner confirmed → status changed to completed`
      );
    }

    if (after.status === "disputed") {
      const notifications: Promise<void>[] = [];

      const sellerNotifRef = db.collection(NOTIFICATIONS).doc();
      notifications.push(
        sellerNotifRef.set({
          userId: sellerId,
          title: "Winner Dispute",
          body: `The winner has disputed "${title}". Please review.`,
          type: "winner_disputed",
          referenceId: auctionId,
          isRead: false,
          createdAt: FieldValue.serverTimestamp(),
        })
      );

      notifications.push(
        sendPushNotification(
          sellerId,
          "Winner Dispute",
          `The winner has disputed "${title}". Please review.`,
          { type: "winner_disputed", referenceId: auctionId }
        )
      );

      await Promise.all(notifications);
      console.log(
        `Winner ${winnerId}: dispute filed on auction ${auctionId}`
      );
    }
  }
);
