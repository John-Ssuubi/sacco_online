/**
 * Import function triggers from their respective submodules:
 *
 * const {onCall} = require("firebase-functions/v2/https");
 * const {onDocumentWritten} = require("firebase-functions/v2/firestore");
 *
 * See a full list of supported triggers at https://firebase.google.com/docs/functions
 */

const {setGlobalOptions} = require("firebase-functions");
const {onRequest} = require("firebase-functions/https");
const logger = require("firebase-functions/logger");

// For cost control, you can set the maximum number of containers that can be
// running at the same time. This helps mitigate the impact of unexpected
// traffic spikes by instead downgrading performance. This limit is a
// per-function limit. You can override the limit for each function using the
// `maxInstances` option in the function's options, e.g.
// `onRequest({ maxInstances: 5 }, (req, res) => { ... })`.
// NOTE: setGlobalOptions does not apply to functions using the v1 API. V1
// functions should each use functions.runWith({ maxInstances: 10 }) instead.
// In the v1 API, each function can only serve one request per container, so
// this will be the maximum concurrent request count.
setGlobalOptions({ maxInstances: 10 });

// Create and deploy your first functions
// https://firebase.google.com/docs/functions/get-started

// exports.helloWorld = onRequest((request, response) => {
//   logger.info("Hello logs!", {structuredData: true});
//   response.send("Hello from Firebase!");
// });

const functions = require("firebase-functions");
const admin = require("firebase-admin");
const axios = require("axios");
const { v4: uuidv4 } = require("uuid");

admin.initializeApp();

// 🔑 Replace with your MoMo sandbox credentials
const API_USER = "4acdc43a-d127-4b6e-8aa3-2929cb231d8b"; // from generateKeys.js
const API_KEY = "173d88c8264748b5b1ff4d43fa301f3f";
const COLLECTION_KEY = "1a7dbf0f39194372895c8fe9735ab598";

exports.sendMoMoPayment = functions.https.onRequest(async (req, res) => {
  try {
    // ✅ Verify Firebase User
    const idToken = req.headers.authorization?.split("Bearer ")[1];
    if (!idToken) {
      return res.status(401).send({ error: "Missing Firebase ID token" });
    }
    const decodedToken = await admin.auth().verifyIdToken(idToken);
    console.log("Authenticated User UID:", decodedToken.uid);

    // ✅ Get Payment Details
    const { amount, memberId } = req.body;

    // ⚠️ TODO: Lookup the member’s real phone number from Firestore
    const memberPhone = "256772431767"; // must be MSISDN format

    // 1) Get MoMo Access Token
    const tokenResp = await axios.post(
      "https://sandbox.momodeveloper.mtn.com/collection/token/",
      {},
      {
        auth: { username: API_USER, password: API_KEY },
        headers: { "Ocp-Apim-Subscription-Key": COLLECTION_KEY },
      }
    );

    const token = tokenResp.data.access_token;

    // 2) Request To Pay
    const refId = uuidv4();
    await axios.post(
      "https://sandbox.momodeveloper.mtn.com/collection/v1_0/requesttopay",
      {
        amount: amount.toString(),
        currency: "UGX",
        externalId: refId,
        payer: { partyIdType: "MSISDN", partyId: memberPhone },
        payerMessage: "SACCO contribution",
        payeeNote: "Group savings",
      },
      {
        headers: {
          "X-Target-Environment": "sandbox",
          "X-Reference-Id": refId,
          Authorization: `Bearer ${token}`,
          "Ocp-Apim-Subscription-Key": COLLECTION_KEY,
          "Content-Type": "application/json",
        },
      }
    );

    res.send({ status: "Pending", referenceId: refId });
  } catch (error) {
    console.error("MoMo Error:", error.response?.data || error.message);
    res.status(500).send({
      error: "MoMo payment failed",
      details: error.response?.data || error.message,
    });
  }
});
