import { GoogleGenerativeAI } from "@google/generative-ai";
import { GEMINI_API_KEY } from "../config/constants.js";
import { AppError } from "../utils/appError.js";

// The app sends at most a 2,000-character question plus a few earlier
// exchanges as context.
const MAX_PROMPT_LENGTH = 12000;
const MAX_DISEASE_LABEL_LENGTH = 200;

// Initialize with API version v1 (stable)
const genAI = new GoogleGenerativeAI(GEMINI_API_KEY);

const GeminiService = {
  /**
   * Ask Gemini AI a question
   */
  async askGemini(prompt, language = "en") {
    if (typeof prompt !== "string" || !prompt.trim()) {
      throw AppError.validation("Prompt is required");
    }
    if (prompt.length > MAX_PROMPT_LENGTH) {
      throw AppError.validation(
        `Prompt is too long (max ${MAX_PROMPT_LENGTH} characters)`,
      );
    }

    let systemInstruction = `
You are AbbabiyoAI, an assistant for Ethiopian farmers. 
Your job is to explain agricultural practices, offer crop and livestock advice, 
translate technical information to local understanding, and remain clear and concise. 
You speak in a friendly, helpful tone and avoid long responses.
`;

    // Add language-specific instructions
    if (language === "om") {
      systemInstruction += `
You must respond only in Afan Oromo. Do not use any other language.
`;
    } else if (language === "am") {
      systemInstruction += `
You must respond only in Amharic. Do not use any other language.
`;
    } else {
      systemInstruction += `
Respond in the language used by the user. Do not switch languages unless specified.
`;
    }

    const finalPrompt = `${systemInstruction.trim()}\n\nUser: ${prompt}`;

    try {
      const model = genAI.getGenerativeModel({
        model: "gemini-2.5-flash",
      });

      const result = await model.generateContent(finalPrompt);
      const response =
        result?.response?.candidates?.[0]?.content?.parts?.[0]?.text;

      if (!response) {
        throw new Error("Empty response from Gemini");
      }

      return response;
    } catch (error) {
      console.error("Gemini API Error:", error);

      // Handle specific error types with user-friendly messages
      if (
        error.message &&
        (error.message.includes("Quota exceeded") ||
          error.message.includes("429") ||
          error.status === 429)
      ) {
        throw new Error("AI_QUOTA_EXCEEDED");
      }

      if (
        error.message &&
        (error.message.includes("not found") ||
          error.message.includes("503") ||
          error.message.includes("Service Unavailable") ||
          error.status === 503)
      ) {
        throw new Error("AI_SERVICE_UNAVAILABLE");
      }

      if (
        error.message &&
        (error.message.includes("API key") ||
          error.message.includes("401") ||
          error.message.includes("403") ||
          error.status === 401 ||
          error.status === 403)
      ) {
        throw new Error("AI_CONFIG_ERROR");
      }

      // Check for rate limiting (too many requests)
      if (
        error.message &&
        (error.message.includes("rate limit") ||
          error.message.includes("Too Many Requests"))
      ) {
        throw new Error("AI_RATE_LIMITED");
      }

      // Check for network/connection errors
      if (
        error.code === "ECONNREFUSED" ||
        error.code === "ENOTFOUND" ||
        error.code === "ETIMEDOUT" ||
        error.message.includes("network") ||
        error.message.includes("timeout")
      ) {
        throw new Error("AI_SERVICE_UNAVAILABLE");
      }

      // Generic error message for users
      throw new Error("AI_GENERAL_ERROR");
    }
  },

  /**
   * Get disease prescription
   */
  async prescribeDisease(detectedDisease, language = "en") {
    if (
      typeof detectedDisease !== "string" ||
      !detectedDisease.trim() ||
      detectedDisease.length > MAX_DISEASE_LABEL_LENGTH
    ) {
      throw AppError.validation("Detected disease is required");
    }

    let prompt = `
You are an expert agricultural advisor helping Ethiopian corn farmers.

A disease has been detected in a corn plant: "${detectedDisease}".
If the detected disease is Corn___Healthy, the plant is healthy: say so in "disease" and "description", leave "recommendedMedications" empty and give prevention tips in "farmerRecommendations".
Always return only a JSON object with the following structure:
{
  "disease": "<name of the disease>",
  "description": "<short description of the disease>",
  "recommendedMedications": ["<medication 1>", "<medication 2>"],
  "farmerRecommendations": ["<recommendation 1>", "<recommendation 2>", "..."]
}

Use simple, clear, and actionable language.
Respond in the specified language.`.trim();

    if (language === "om") prompt += "\nRespond only in Afan Oromo.";
    else if (language === "am") prompt += "\nRespond only in Amharic.";
    else prompt += "\nRespond only in English.";

    try {
      const model = genAI.getGenerativeModel({
        model: "gemini-2.5-flash",
        // JSON mode: the reply is a bare JSON object, never prose.
        generationConfig: { responseMimeType: "application/json" },
      });

      const result = await model.generateContent([{ text: prompt }]);
      const parts = result?.response?.candidates?.[0]?.content?.parts;
      const geminiResponse = parts
        ?.map((p) => p.text)
        .join("\n")
        .trim();

      if (!geminiResponse) {
        throw new Error("Empty response from Gemini");
      }

      // Parse the outermost {...} (tolerates stray text or code fences)
      const start = geminiResponse.indexOf("{");
      const end = geminiResponse.lastIndexOf("}");
      if (start === -1 || end <= start) {
        throw new Error("Failed to parse JSON from Gemini response");
      }

      const structuredResponse = JSON.parse(
        geminiResponse.slice(start, end + 1),
      );
      return structuredResponse;
    } catch (error) {
      console.error("Gemini API Error:", error);

      // Handle specific error types with user-friendly messages
      if (
        error.message &&
        (error.message.includes("Quota exceeded") ||
          error.message.includes("429") ||
          error.status === 429)
      ) {
        throw new Error("AI_QUOTA_EXCEEDED");
      }

      if (
        error.message &&
        (error.message.includes("not found") ||
          error.message.includes("503") ||
          error.message.includes("Service Unavailable") ||
          error.status === 503)
      ) {
        throw new Error("AI_SERVICE_UNAVAILABLE");
      }

      if (
        error.message &&
        (error.message.includes("API key") ||
          error.message.includes("401") ||
          error.message.includes("403") ||
          error.status === 401 ||
          error.status === 403)
      ) {
        throw new Error("AI_CONFIG_ERROR");
      }

      // Check for rate limiting (too many requests)
      if (
        error.message &&
        (error.message.includes("rate limit") ||
          error.message.includes("Too Many Requests"))
      ) {
        throw new Error("AI_RATE_LIMITED");
      }

      // Check for network/connection errors
      if (
        error.code === "ECONNREFUSED" ||
        error.code === "ENOTFOUND" ||
        error.code === "ETIMEDOUT" ||
        error.message.includes("network") ||
        error.message.includes("timeout")
      ) {
        throw new Error("AI_SERVICE_UNAVAILABLE");
      }

      // Generic error message for users
      throw new Error("AI_GENERAL_ERROR");
    }
  },
};

export default GeminiService;
