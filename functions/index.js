/**
 * Import essential Firebase and Google Cloud modules
 */
const { onDocumentCreated } = require("firebase-functions/v2/firestore"); // Triggers
const { initializeApp } = require("firebase-admin/app"); // Core Admin SDK
const { getFirestore, FieldValue } = require("firebase-admin/firestore"); // DB access
const { GoogleGenerativeAI } = require("@google-cloud/generative-ai"); // Gemini AI

// Initialize the Firebase Admin SDK to access Firestore
initializeApp();
const db = getFirestore(); // Firestore client instance

// Initialize Gemini with your API Key
const genAI = new GoogleGenerativeAI("YOUR_GEMINI_API_KEY");

// Helper: Converts text summary to a 768-dimension vector
async function getVector(text) {
  const model = genAI.getGenerativeModel({ model: "text-embedding-004" });
  const result = await model.embedContent(text);
  return result.embedding.values; // Returns array of 768 numbers
}

// FLOW 1: Automatically vectorize Found Items
exports.vectorizeFoundItem = onDocumentCreated("found_items/{itemId}", async (event) => {
  const data = event.data.data();
  const vector = await getVector(data.description);
  return event.data.ref.update({ 
    embedding: FieldValue.vector(vector) 
  });
});

// FLOW 2: Match Lost Items against Found Items
exports.matchLostItem = onDocumentCreated("lost_items/{itemId}", async (event) => {
  const data = event.data.data();
  const queryVector = await getVector(data.description);

  // High-accuracy Vector Search
  const foundColl = db.collection("found_items");
  const nearest = await foundColl.findNearest("embedding", FieldValue.vector(queryVector), {
    limit: 5,
    distanceMeasure: "COSINE", // Recommended for text meaning
  }).get();

  // Store matches in a subcollection for the Flutter app to display
  const batch = db.batch();
  nearest.docs.forEach((doc) => {
    const score = doc.data().distance || 0;
    // Only include high-confidence matches (score near 0 for Cosine distance)
    if (score < 0.2) { 
      const matchRef = event.data.ref.collection("matches").doc(doc.id);
      batch.set(matchRef, { 
        ...doc.data(), 
        matchScore: (1 - score) * 100 
      });
    }
  });
  return batch.commit();
});