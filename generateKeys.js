// generateKeys.js
const axios = require("axios");
const { v4: uuidv4 } = require("uuid");

// Replace with your Collection subscription key
const COLLECTION_KEY = "c79f54d3d6f449f9b06862e8b894333c";

async function generateUserAndKey() {
  try {
    const refId = uuidv4();

    console.log("Creating API User with ID:", refId);

    // 1) Create API User
    await axios.post(
      "https://sandbox.momodeveloper.mtn.com/v1_0/apiuser",  // ✅ no "collection"
      { providerCallbackHost: "https://webhook.site/anything" },
      {
        headers: {
          "X-Reference-Id": refId,
          "Ocp-Apim-Subscription-Key": COLLECTION_KEY,
          "Content-Type": "application/json",
        },
      }
    );
    console.log("API User created successfully ✅");

    // 2) Generate API Key
    const apiKeyResp = await axios.post(
      `https://sandbox.momodeveloper.mtn.com/v1_0/apiuser/${refId}/apikey`,
      {},
      {
        headers: {
          "Ocp-Apim-Subscription-Key": COLLECTION_KEY,
        },
      }
    );

    console.log("\n====== SAVE THESE CREDENTIALS ======");
    console.log("API_USER:", refId);
    console.log("API_KEY :", apiKeyResp.data.apiKey);
    console.log("====================================");

  } catch (err) {
    console.error("Error:", err.response?.data || err.message);
  }
}

generateUserAndKey();
