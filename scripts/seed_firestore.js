const admin = require("firebase-admin");
const path = require("path");

// Update this path to your service account JSON file
const serviceAccount = require("./service-account.json");

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
});

const db = admin.firestore();
db.settings({ ignoreUndefinedProperties: true });

const now = admin.firestore.FieldValue.serverTimestamp;

// ─── Helpers ────────────────────────────────────────────────
function ago(minutes) {
  return new Date(Date.now() - minutes * 60 * 1000);
}
function fromNow(minutes) {
  return new Date(Date.now() + minutes * 60 * 1000);
}

// ─── Dummy Users ────────────────────────────────────────────
const USERS = [
  {
    id: "user_001",
    email: "alice@example.com",
    displayName: "Alice Johnson",
    photoURL: "https://i.pravatar.cc/150?img=1",
    phoneNumber: "+1-555-0101",
    bio: "Art collector and tech enthusiast. Love finding unique pieces!",
    emailVerified: true,
    status: "active",
    rating: 4.8,
    totalAuctions: 5,
    totalBids: 23,
    totalWins: 3,
  },
  {
    id: "user_002",
    email: "bob@example.com",
    displayName: "Bob Williams",
    photoURL: "https://i.pravatar.cc/150?img=3",
    phoneNumber: "+1-555-0102",
    bio: "Vintage furniture dealer. 20 years in the business.",
    emailVerified: true,
    status: "active",
    rating: 4.5,
    totalAuctions: 12,
    totalBids: 8,
    totalWins: 6,
  },
  {
    id: "user_003",
    email: "carol@example.com",
    displayName: "Carol Martinez",
    photoURL: "https://i.pravatar.cc/150?img=5",
    phoneNumber: "+1-555-0103",
    bio: "Sneakerhead and streetwear collector.",
    emailVerified: true,
    status: "active",
    rating: 4.2,
    totalAuctions: 3,
    totalBids: 45,
    totalWins: 8,
  },
  {
    id: "user_004",
    email: "dave@example.com",
    displayName: "Dave Chen",
    photoURL: "https://i.pravatar.cc/150?img=7",
    phoneNumber: "+1-555-0104",
    bio: "Watch enthusiast and weekend photographer.",
    emailVerified: true,
    status: "active",
    rating: 4.9,
    totalAuctions: 7,
    totalBids: 15,
    totalWins: 4,
  },
  {
    id: "user_005",
    email: "eve@example.com",
    displayName: "Eve Thompson",
    photoURL: "https://i.pravatar.cc/150?img=9",
    phoneNumber: "+1-555-0105",
    bio: "Interior designer looking for one-of-a-kind decor.",
    emailVerified: true,
    status: "active",
    rating: 4.6,
    totalAuctions: 2,
    totalBids: 30,
    totalWins: 5,
  },
];

// ─── Dummy Auctions ─────────────────────────────────────────
const AUCTIONS = [
  // ── ACTIVE auctions ──
  {
    id: "auction_001",
    title: "Vintage Rolex Submariner 1968",
    description:
      "Authentic vintage Rolex Submariner from 1968. Fully serviced, keeps excellent time. Comes with original box and papers. A true collector's dream piece.",
    images: [
      "https://images.unsplash.com/photo-1587836374828-4dbafa94cf0e?w=800",
      "https://images.unsplash.com/photo-1548171915-e79a380a2a4b?w=800",
    ],
    category: "Jewelry",
    startingPrice: 8500,
    currentPrice: 12750,
    minimumIncrement: 250,
    sellerId: "user_004",
    sellerName: "Dave Chen",
    sellerPhotoURL: "https://i.pravatar.cc/150?img=7",
    status: "active",
    startTime: ago(120),
    endTime: fromNow(180),
    highestBidId: "bid_001c",
    participantsCount: 8,
    bidsCount: 12,
  },
  {
    id: "auction_002",
    title: "MacBook Pro M3 Max - 16\" - 96GB RAM",
    description:
      "Brand new, sealed MacBook Pro 16-inch with M3 Max chip, 96GB unified memory, 2TB SSD. Space Black. AppleCare+ eligible.",
    images: [
      "https://images.unsplash.com/photo-1517336714731-489689fd1ca8?w=800",
    ],
    category: "Electronics",
    startingPrice: 2800,
    currentPrice: 3450,
    minimumIncrement: 50,
    sellerId: "user_001",
    sellerName: "Alice Johnson",
    sellerPhotoURL: "https://i.pravatar.cc/150?img=1",
    status: "active",
    startTime: ago(60),
    endTime: fromNow(360),
    highestBidId: "bid_002b",
    participantsCount: 5,
    bidsCount: 9,
  },
  {
    id: "auction_003",
    title: "Original Banksy Print - Girl with Balloon",
    description:
      "Authenticated Banksy 'Girl with Balloon' screen print, edition 187/600. Professionally framed. Certificate of authenticity included.",
    images: [
      "https://images.unsplash.com/photo-1579783902614-a3fb3927b6a5?w=800",
    ],
    category: "Art",
    startingPrice: 25000,
    currentPrice: 42000,
    minimumIncrement: 1000,
    sellerId: "user_002",
    sellerName: "Bob Williams",
    sellerPhotoURL: "https://i.pravatar.cc/150?img=3",
    status: "active",
    startTime: ago(300),
    endTime: fromNow(120),
    highestBidId: "bid_003d",
    participantsCount: 12,
    bidsCount: 18,
  },
  {
    id: "auction_004",
    title: "Nike Air Jordan 1 Retro High OG 'Chicago' 2015",
    description:
      "Deadstock Nike Air Jordan 1 'Chicago' from 2015. Size 10 US. Never worn, stored in climate-controlled room.",
    images: [
      "https://images.unsplash.com/photo-1600185365926-3a2ce3cdb9eb?w=800",
    ],
    category: "Fashion",
    startingPrice: 1800,
    currentPrice: 2900,
    minimumIncrement: 100,
    sellerId: "user_003",
    sellerName: "Carol Martinez",
    sellerPhotoURL: "https://i.pravatar.cc/150?img=5",
    status: "active",
    startTime: ago(90),
    endTime: fromNow(240),
    highestBidId: "bid_004a",
    participantsCount: 15,
    bidsCount: 22,
  },
  {
    id: "auction_005",
    title: "Mid-Century Modern Teak Dining Table",
    description:
      "Beautiful Danish mid-century modern teak dining table, circa 1960s. Extends to seat 8. Minor wear consistent with age. A stunning centerpiece for any dining room.",
    images: [
      "https://images.unsplash.com/photo-1617806118233-18e1de247200?w=800",
    ],
    category: "Home & Garden",
    startingPrice: 1200,
    currentPrice: 1850,
    minimumIncrement: 50,
    sellerId: "user_002",
    sellerName: "Bob Williams",
    sellerPhotoURL: "https://i.pravatar.cc/150?img=3",
    status: "active",
    startTime: ago(180),
    endTime: fromNow(60),
    highestBidId: "bid_005b",
    participantsCount: 6,
    bidsCount: 11,
  },
  {
    id: "auction_006",
    title: "Signed Tom Brady Game-Worn Jersey",
    description:
      "Authentic game-worn Tom Brady jersey from the 2020 season. Professionally authenticated by PSA/DNA. Displayed in UV-protected shadow box.",
    images: [
      "https://images.unsplash.com/photo-1580087256394-dc596e1c8f4f?w=800",
    ],
    category: "Sports",
    startingPrice: 5000,
    currentPrice: 8200,
    minimumIncrement: 200,
    sellerId: "user_001",
    sellerName: "Alice Johnson",
    sellerPhotoURL: "https://i.pravatar.cc/150?img=1",
    status: "active",
    startTime: ago(240),
    endTime: fromNow(480),
    highestBidId: "bid_006a",
    participantsCount: 20,
    bidsCount: 25,
  },
  // ── PENDING auctions ──
  {
    id: "auction_007",
    title: "Tesla Model 3 Performance 2023",
    description:
      "Low mileage Tesla Model 3 Performance. Pearl White Multi-Coat. Full Self-Driving capability. 12,000 miles. Pristine condition.",
    images: [
      "https://images.unsplash.com/photo-1560958089-b8a1929cea89?w=800",
    ],
    category: "Vehicles",
    startingPrice: 35000,
    currentPrice: 35000,
    minimumIncrement: 500,
    sellerId: "user_004",
    sellerName: "Dave Chen",
    sellerPhotoURL: "https://i.pravatar.cc/150?img=7",
    status: "pending",
    startTime: fromNow(1440),
    endTime: fromNow(2880),
    highestBidId: null,
    participantsCount: 0,
    bidsCount: 0,
  },
  {
    id: "auction_008",
    title: "PlayStation 5 Pro Bundle",
    description:
      "Brand new PS5 Pro with extra DualSense controller, charging dock, and 5 games including Spider-Man 2 and Gran Turismo 7.",
    images: [
      "https://images.unsplash.com/photo-1606144042614-b2417e99c4e3?w=800",
    ],
    category: "Electronics",
    startingPrice: 600,
    currentPrice: 600,
    minimumIncrement: 25,
    sellerId: "user_003",
    sellerName: "Carol Martinez",
    sellerPhotoURL: "https://i.pravatar.cc/150?img=5",
    status: "pending",
    startTime: fromNow(4320),
    endTime: fromNow(5760),
    highestBidId: null,
    participantsCount: 0,
    bidsCount: 0,
  },
  {
    id: "auction_009",
    title: "Antique Persian Rug - Isfahan 9x12",
    description:
      "Hand-knotted Persian Isfahan rug, approximately 150 years old. Silk highlights with vegetable dyes. Museum quality piece.",
    images: [
      "https://images.unsplash.com/photo-1600166898405-da9535204843?w=800",
    ],
    category: "Home & Garden",
    startingPrice: 4500,
    currentPrice: 4500,
    minimumIncrement: 100,
    sellerId: "user_005",
    sellerName: "Eve Thompson",
    sellerPhotoURL: "https://i.pravatar.cc/150?img=9",
    status: "pending",
    startTime: fromNow(2880),
    endTime: fromNow(4320),
    highestBidId: null,
    participantsCount: 0,
    bidsCount: 0,
  },
  // ── ENDED auctions ──
  {
    id: "auction_010",
    title: "Vintage Leica M3 Camera with 50mm Summicron",
    description:
      "Beautiful Leica M3 rangefinder camera, serial number indicates 1956 production. Fully functional with recent CLA. Paired with a Summicron 50mm f/2 lens.",
    images: [
      "https://images.unsplash.com/photo-1526170375885-4d8ecf77b99f?w=800",
    ],
    category: "Electronics",
    startingPrice: 2000,
    currentPrice: 3200,
    minimumIncrement: 100,
    sellerId: "user_001",
    sellerName: "Alice Johnson",
    sellerPhotoURL: "https://i.pravatar.cc/150?img=1",
    status: "ended",
    startTime: ago(2880),
    endTime: ago(120),
    winnerId: "user_005",
    winnerBidId: "bid_010c",
    highestBidId: "bid_010c",
    participantsCount: 9,
    bidsCount: 14,
  },
  {
    id: "auction_011",
    title: "Fender Stratocaster 1962 Reissue",
    description:
      "Fender American Vintage '62 Stratocaster in Sunburst. Rosewood fretboard. Plays and sounds incredible. With original hardshell case.",
    images: [
      "https://images.unsplash.com/photo-1510915361894-db8b60106cb1?w=800",
    ],
    category: "Collectibles",
    startingPrice: 1500,
    currentPrice: 2100,
    minimumIncrement: 50,
    sellerId: "user_002",
    sellerName: "Bob Williams",
    sellerPhotoURL: "https://i.pravatar.cc/150?img=3",
    status: "ended",
    startTime: ago(4320),
    endTime: ago(240),
    winnerId: "user_003",
    winnerBidId: "bid_011a",
    highestBidId: "bid_011a",
    participantsCount: 7,
    bidsCount: 10,
  },
  {
    id: "auction_012",
    title: "LEGO Star Wars Millennium Falcon 75192",
    description:
      "Complete and sealed LEGO Star Wars UCS Millennium Falcon set #75192. 7,541 pieces. Never opened. Includes all minifigures.",
    images: [
      "https://images.unsplash.com/photo-1587654780291-39c9404d7dd0?w=800",
    ],
    category: "Toys",
    startingPrice: 700,
    currentPrice: 1050,
    minimumIncrement: 25,
    sellerId: "user_005",
    sellerName: "Eve Thompson",
    sellerPhotoURL: "https://i.pravatar.cc/150?img=9",
    status: "ended",
    startTime: ago(3600),
    endTime: ago(360),
    winnerId: "user_004",
    winnerBidId: "bid_012b",
    highestBidId: "bid_012b",
    participantsCount: 11,
    bidsCount: 16,
  },
  // ── COMPLETED auctions ──
  {
    id: "auction_013",
    title: "Hermes Birkin 30 Togo Leather Bag",
    description:
      "Authentic Hermes Birkin 30 in Gold Togo leather with palladium hardware. Excellent pre-owned condition. Comes with dust bag, box, and receipt.",
    images: [
      "https://images.unsplash.com/photo-1584917865442-de89df76afd3?w=800",
    ],
    category: "Fashion",
    startingPrice: 12000,
    currentPrice: 18500,
    minimumIncrement: 500,
    sellerId: "user_001",
    sellerName: "Alice Johnson",
    sellerPhotoURL: "https://i.pravatar.cc/150?img=1",
    status: "completed",
    startTime: ago(10080),
    endTime: ago(4320),
    winnerId: "user_003",
    winnerBidId: "bid_013a",
    highestBidId: "bid_013a",
    participantsCount: 14,
    bidsCount: 20,
  },
  {
    id: "auction_014",
    title: "First Edition Harry Potter and the Philosopher's Stone",
    description:
      "True first edition, first printing of Harry Potter and the Philosopher's Stone by J.K. Rowling. Bloomsbury, 1997. Hardcover with dust jacket. One of approximately 500 copies from the original print run.",
    images: [
      "https://images.unsplash.com/photo-1544947950-fa07a98d237f?w=800",
    ],
    category: "Collectibles",
    startingPrice: 30000,
    currentPrice: 52000,
    minimumIncrement: 2000,
    sellerId: "user_002",
    sellerName: "Bob Williams",
    sellerPhotoURL: "https://i.pravatar.cc/150?img=3",
    status: "completed",
    startTime: ago(20160),
    endTime: ago(10080),
    winnerId: "user_004",
    winnerBidId: "bid_014c",
    highestBidId: "bid_014c",
    participantsCount: 18,
    bidsCount: 28,
  },
  // ── CANCELLED auction ──
  {
    id: "auction_015",
    title: "Damaged Vintage Gramophone - Parts Only",
    description:
      "Vintage gramophone from the 1920s. Mechanism is seized, horn has dents. For parts or restoration projects only.",
    images: [
      "https://images.unsplash.com/photo-1558618666-fcd25c85f82e?w=800",
    ],
    category: "Collectibles",
    startingPrice: 100,
    currentPrice: 100,
    minimumIncrement: 10,
    sellerId: "user_005",
    sellerName: "Eve Thompson",
    sellerPhotoURL: "https://i.pravatar.cc/150?img=9",
    status: "cancelled",
    startTime: ago(2016),
    endTime: fromNow(2016),
    highestBidId: null,
    participantsCount: 0,
    bidsCount: 0,
  },
];

// ─── Dummy Bids ─────────────────────────────────────────────
function generateBids() {
  const bids = [];
  let bidId = 1;

  AUCTIONS.forEach((auction) => {
    if (auction.bidsCount === 0) return;

    const numBids = auction.bidsCount;
    const priceRange = auction.currentPrice - auction.startingPrice;
    const bidders = USERS.filter((u) => u.id !== auction.sellerId);

    for (let i = 0; i < numBids; i++) {
      const bidder = bidders[i % bidders.length];
      const progress = (i + 1) / numBids;
      const amount =
        auction.startingPrice +
        priceRange * progress +
        (Math.random() * auction.minimumIncrement * 0.5);
      const isWinning =
        i === numBids - 1 && auction.status !== "cancelled";

      bids.push({
        id: `bid_${String(bidId++).padStart(3, "0")}`,
        auctionId: auction.id,
        bidderId: bidder.id,
        bidderName: bidder.displayName,
        bidderPhotoURL: bidder.photoURL,
        amount: Math.round(amount * 100) / 100,
        isWinning: isWinning,
        createdAt: ago(
          (auction.endTime
            ? (new Date(auction.endTime).getTime() - Date.now()) / 60000
            : 60) *
            (1 - progress) * -1
        ),
      });
    }
  });

  return bids;
}

// ─── Dummy Notifications ────────────────────────────────────
const NOTIFICATIONS = [
  {
    id: "notif_001",
    userId: "user_001",
    title: "New bid on your auction!",
    body: "Someone placed a $12,750 bid on 'Vintage Rolex Submariner 1968'",
    type: "bid_placed",
    referenceId: "auction_001",
    isRead: false,
    createdAt: ago(5),
  },
  {
    id: "notif_002",
    userId: "user_003",
    title: "You've been outbid!",
    body: "Your bid on 'Nike Air Jordan 1 Retro High OG' has been exceeded.",
    type: "outbid",
    referenceId: "auction_004",
    isRead: false,
    createdAt: ago(15),
  },
  {
    id: "notif_003",
    userId: "user_005",
    title: "Auction ending soon!",
    body: "'Mid-Century Modern Teak Dining Table' ends in less than 1 hour.",
    type: "auction_ending_soon",
    referenceId: "auction_005",
    isRead: false,
    createdAt: ago(10),
  },
  {
    id: "notif_004",
    userId: "user_004",
    title: "Congratulations! You won!",
    body: "You won the auction 'Vintage Leica M3 Camera' for $3,200!",
    type: "auction_won",
    referenceId: "auction_010",
    isRead: true,
    createdAt: ago(180),
  },
  {
    id: "notif_005",
    userId: "user_003",
    title: "Congratulations! You won!",
    body: "You won the auction 'Fender Stratocaster 1962 Reissue' for $2,100!",
    type: "auction_won",
    referenceId: "auction_011",
    isRead: true,
    createdAt: ago(300),
  },
  {
    id: "notif_006",
    userId: "user_001",
    title: "Auction completed",
    body: "Your auction 'Hermes Birkin 30 Togo Leather Bag' has been completed. Winner: Carol Martinez.",
    type: "auction_ended",
    referenceId: "auction_013",
    isRead: true,
    createdAt: ago(4320),
  },
  {
    id: "notif_007",
    userId: "user_002",
    title: "Auction ended",
    body: "'Fender Stratocaster 1962 Reissue' auction has ended.",
    type: "auction_ended",
    referenceId: "auction_011",
    isRead: true,
    createdAt: ago(240),
  },
  {
    id: "notif_008",
    userId: "user_005",
    title: "New auction started!",
    body: "Check out 'Vintage Rolex Submariner 1968' now live!",
    type: "auction_started",
    referenceId: "auction_001",
    isRead: false,
    createdAt: ago(120),
  },
  {
    id: "notif_009",
    userId: "user_001",
    title: "Bid placed successfully",
    body: "Your $3,450 bid on 'MacBook Pro M3 Max' is now the highest!",
    type: "bid_placed",
    referenceId: "auction_002",
    isRead: true,
    createdAt: ago(55),
  },
  {
    id: "notif_010",
    userId: "user_004",
    title: "Winner confirmation pending",
    body: "Please confirm the winner for 'Vintage Leica M3 Camera'.",
    type: "auction_confirmed",
    referenceId: "auction_010",
    isRead: false,
    createdAt: ago(60),
  },
];

// ─── Dummy Winners ──────────────────────────────────────────
const WINNERS = [
  {
    id: "winner_001",
    auctionId: "auction_010",
    auctionTitle: "Vintage Leica M3 Camera with 50mm Summicron",
    winnerId: "user_005",
    winnerName: "Eve Thompson",
    winnerPhotoURL: "https://i.pravatar.cc/150?img=9",
    winningBidId: "bid_010c",
    winningAmount: 3200,
    sellerId: "user_001",
    status: "pending",
    createdAt: ago(120),
    updatedAt: ago(120),
  },
  {
    id: "winner_002",
    auctionId: "auction_011",
    auctionTitle: "Fender Stratocaster 1962 Reissue",
    winnerId: "user_003",
    winnerName: "Carol Martinez",
    winnerPhotoURL: "https://i.pravatar.cc/150?img=5",
    winningBidId: "bid_011a",
    winningAmount: 2100,
    sellerId: "user_002",
    status: "confirmed",
    createdAt: ago(240),
    updatedAt: ago(180),
  },
  {
    id: "winner_003",
    auctionId: "auction_012",
    auctionTitle: "LEGO Star Wars Millennium Falcon 75192",
    winnerId: "user_004",
    winnerName: "Dave Chen",
    winnerPhotoURL: "https://i.pravatar.cc/150?img=7",
    winningBidId: "bid_012b",
    winningAmount: 1050,
    sellerId: "user_005",
    status: "confirmed",
    createdAt: ago(360),
    updatedAt: ago(300),
  },
  {
    id: "winner_004",
    auctionId: "auction_013",
    auctionTitle: "Hermes Birkin 30 Togo Leather Bag",
    winnerId: "user_003",
    winnerName: "Carol Martinez",
    winnerPhotoURL: "https://i.pravatar.cc/150?img=5",
    winningBidId: "bid_013a",
    winningAmount: 18500,
    sellerId: "user_001",
    status: "confirmed",
    createdAt: ago(4320),
    updatedAt: ago(4000),
  },
  {
    id: "winner_005",
    auctionId: "auction_014",
    auctionTitle: "First Edition Harry Potter and the Philosopher's Stone",
    winnerId: "user_004",
    winnerName: "Dave Chen",
    winnerPhotoURL: "https://i.pravatar.cc/150?img=7",
    winningBidId: "bid_014c",
    winningAmount: 52000,
    sellerId: "user_002",
    status: "disputed",
    createdAt: ago(10080),
    updatedAt: ago(8000),
  },
];

// ─── Seed Function ──────────────────────────────────────────
async function seed() {
  console.log("🚀 Starting Firestore seed...\n");

  // 1) Users
  console.log("👥 Seeding users...");
  const userBatch1 = db.batch();
  for (const user of USERS) {
    const ref = db.collection("users").doc(user.id);
    userBatch1.set(ref, {
      ...user,
      createdAt: ago(10080),
      updatedAt: ago(10),
    });
  }
  await userBatch1.commit();
  console.log(`   ✅ ${USERS.length} users created\n`);

  // 2) Auctions
  console.log("🏷️  Seeding auctions...");
  const auctionBatches = [];
  for (let i = 0; i < AUCTIONS.length; i += 5) {
    const batch = db.batch();
    const chunk = AUCTIONS.slice(i, i + 5);
    for (const auction of chunk) {
      const ref = db.collection("auctions").doc(auction.id);
      batch.set(ref, {
        ...auction,
        createdAt: ago(10080),
        updatedAt: ago(5),
      });
    }
    auctionBatches.push(batch);
  }
  for (const batch of auctionBatches) {
    await batch.commit();
  }
  console.log(`   ✅ ${AUCTIONS.length} auctions created\n`);

  // 3) Bids
  console.log("💰 Seeding bids...");
  const bids = generateBids();
  const bidBatches = [];
  for (let i = 0; i < bids.length; i += 10) {
    const batch = db.batch();
    const chunk = bids.slice(i, i + 10);
    for (const bid of chunk) {
      const ref = db.collection("bids").doc(bid.id);
      batch.set(ref, bid);
    }
    bidBatches.push(batch);
  }
  for (const batch of bidBatches) {
    await batch.commit();
  }
  console.log(`   ✅ ${bids.length} bids created\n`);

  // 4) Notifications
  console.log("🔔 Seeding notifications...");
  const notifBatches = [];
  for (let i = 0; i < NOTIFICATIONS.length; i += 5) {
    const batch = db.batch();
    const chunk = NOTIFICATIONS.slice(i, i + 5);
    for (const notif of chunk) {
      const ref = db.collection("notifications").doc(notif.id);
      batch.set(ref, notif);
    }
    notifBatches.push(batch);
  }
  for (const batch of notifBatches) {
    await batch.commit();
  }
  console.log(`   ✅ ${NOTIFICATIONS.length} notifications created\n`);

  // 5) Winners
  console.log("🏆 Seeding winners...");
  const winnerBatch = db.batch();
  for (const winner of WINNERS) {
    const ref = db.collection("winners").doc(winner.id);
    winnerBatch.set(ref, winner);
  }
  await winnerBatch.commit();
  console.log(`   ✅ ${WINNERS.length} winners created\n`);

  // ─── Summary ──────────────────────────────────────────────
  console.log("═══════════════════════════════════════════");
  console.log("  📊 Seed Complete!");
  console.log("═══════════════════════════════════════════");
  console.log(`  👥 Users:          ${USERS.length}`);
  console.log(`  🏷️  Auctions:       ${AUCTIONS.length}`);
  console.log(`     ├─ Active:      ${AUCTIONS.filter((a) => a.status === "active").length}`);
  console.log(`     ├─ Pending:     ${AUCTIONS.filter((a) => a.status === "pending").length}`);
  console.log(`     ├─ Ended:       ${AUCTIONS.filter((a) => a.status === "ended").length}`);
  console.log(`     ├─ Completed:   ${AUCTIONS.filter((a) => a.status === "completed").length}`);
  console.log(`     └─ Cancelled:   ${AUCTIONS.filter((a) => a.status === "cancelled").length}`);
  console.log(`  💰 Bids:           ${bids.length}`);
  console.log(`  🔔 Notifications:  ${NOTIFICATIONS.length}`);
  console.log(`  🏆 Winners:        ${WINNERS.length}`);
  console.log("═══════════════════════════════════════════\n");
  console.log("✨ All data seeded to Firestore successfully!");

  process.exit(0);
}

seed().catch((err) => {
  console.error("❌ Seed failed:", err);
  process.exit(1);
});
