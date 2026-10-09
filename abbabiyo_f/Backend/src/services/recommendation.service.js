import axios from "axios";
import { GoogleGenerativeAI } from "@google/generative-ai";
import { UserModel } from "../models/index.js";
import { GEMINI_API_KEY } from "../config/constants.js";
import { AppError, ERROR_CODES } from "../utils/appError.js";

const genAI = new GoogleGenerativeAI(GEMINI_API_KEY);

/**
 * GET with two retries (after 1 s and 2 s) on network errors and 5xx
 * answers: Open-Meteo occasionally answers 503 for a moment.
 */
const getWithRetries = async (url, options, attempts = 3) => {
  for (let attempt = 1; ; attempt++) {
    try {
      return await axios.get(url, options);
    } catch (error) {
      const status = error.response?.status;
      const transient = status === undefined || status >= 500;
      if (!transient || attempt >= attempts) throw error;
      await new Promise((resolve) => setTimeout(resolve, attempt * 1000));
    }
  }
};

const RecommendationService = {
  /**
   * Get farming recommendations based on weather and location
   */
  async getRecommendations(farmerId, farmId, language = "en") {
    if (!farmerId || !farmId) {
      throw AppError.validation("Farmer ID and Farm ID are required");
    }

    // Get farmer with farm locations
    const farmer = await UserModel.findByIdWithFarmLocations(farmerId);
    if (!farmer) {
      throw AppError.notFound("Farmer not found");
    }

    // Find the specific farm
    const farmIdInt = parseInt(farmId);
    const farm = farmer.farmLocations.find((f) => f.id === farmIdInt);

    if (!farm) {
      throw AppError.notFound(`Farm location with ID ${farmId} not found`);
    }

    if (farm.lat == null || farm.lon == null) {
      throw new AppError(
        "Farm location coordinates are missing. Please update the farm location with valid coordinates.",
        400,
        ERROR_CODES.FARM_COORDINATES_MISSING,
      );
    }

    // Get weather forecast
    const forecastRes = await getWithRetries(
      "https://api.open-meteo.com/v1/forecast",
      {
        params: {
          latitude: farm.lat,
          longitude: farm.lon,
          daily:
            "temperature_2m_max,temperature_2m_min,precipitation_sum,relative_humidity_2m_mean,weathercode",
          forecast_days: 16,
          timezone: "auto",
        },
        timeout: 15000,
      },
    );

    const forecast = forecastRes.data.daily;
    const season = this.getCurrentSeason();

    // Generate readable forecast summary for Gemini
    const weatherSummary = forecast.time
      .map((date, i) => {
        const weather = this.getWeatherDescription(forecast.weathercode[i]);
        const maxT = forecast.temperature_2m_max[i];
        const minT = forecast.temperature_2m_min[i];
        const rain = forecast.precipitation_sum[i];
        const humidity = forecast.relative_humidity_2m_mean[i];
        return `Day ${
          i + 1
        } (${date}): ${weather}, Max ${maxT}°C, Min ${minT}°C, Humidity ${humidity}%, Rain ${rain}mm`;
      })
      .join("\n");

    let prompt = `
You are an agricultural advisor for Ethiopian farmers.

Given:
- Location: Region: ${farmer.region}, Zone: ${farmer.zone}, Woreda: ${farmer.woreda}
- Season: ${season}
- Weather forecast (next 16 days): 
${weatherSummary}

Provide 5 short, clear farming recommendations based on season and forecast. Focus on planting, irrigation, harvesting, or pest control. One sentence each.
`;

    if (language === "om") prompt += "\nRespond only in Afan Oromo.";
    else if (language === "am") prompt += "\nRespond only in Amharic.";
    else prompt += "\nRespond in English.";

    const model = genAI.getGenerativeModel({
      model: "gemini-2.5-flash",
    });

    try {
      const result = await model.generateContent([{ text: prompt }]);
      const parts = result?.response?.candidates?.[0]?.content?.parts;
      const geminiResponse = parts
        ?.map((p) => p.text)
        .join("\n")
        .trim();

      if (!geminiResponse) {
        throw new Error("Empty response from Gemini");
      }

      return {
        season,
        location: {
          region: farmer.region,
          zone: farmer.zone,
          woreda: farmer.woreda,
        },
        forecast: {
          time: forecast.time,
          temperature_2m_max: forecast.temperature_2m_max,
          temperature_2m_min: forecast.temperature_2m_min,
          relative_humidity_2m_mean: forecast.relative_humidity_2m_mean,
          precipitation_sum: forecast.precipitation_sum,
          weathercode: forecast.weathercode,
        },
        recommendations: geminiResponse,
      };
    } catch (error) {
      console.error("Gemini API Error in recommendations:", error);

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
   * Get weather description from code
   */
  getWeatherDescription(code) {
    const weatherMap = {
      0: "Clear sky",
      1: "Mainly clear",
      2: "Partly cloudy",
      3: "Overcast",
      45: "Fog",
      48: "Depositing rime fog",
      51: "Light drizzle",
      53: "Moderate drizzle",
      55: "Dense drizzle",
      56: "Light freezing drizzle",
      57: "Dense freezing drizzle",
      61: "Slight rain",
      63: "Moderate rain",
      65: "Heavy rain",
      66: "Light freezing rain",
      67: "Heavy freezing rain",
      71: "Slight snow fall",
      73: "Moderate snow fall",
      75: "Heavy snow fall",
      77: "Snow grains",
      80: "Slight rain showers",
      81: "Moderate rain showers",
      82: "Violent rain showers",
      85: "Slight snow showers",
      86: "Heavy snow showers",
      95: "Thunderstorm",
      96: "Thunderstorm with slight hail",
      99: "Thunderstorm with heavy hail",
    };
    return weatherMap[code] || "Unknown weather";
  },

  /**
   * Get current Ethiopian season
   */
  getCurrentSeason() {
    const month = new Date().getMonth() + 1;
    if ([12, 1, 2].includes(month)) return "Bega (dry season)";
    if ([3, 4, 5].includes(month)) return "Belg (short rainy season)";
    if ([6, 7, 8, 9].includes(month)) return "Kiremt (main rainy season)";
    return "Meher (harvest/post-rainy season)";
  },
};

export default RecommendationService;
