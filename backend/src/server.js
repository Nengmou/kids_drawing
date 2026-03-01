const express = require("express");
const helmet = require("helmet");
const cors = require("cors");
const rateLimit = require("express-rate-limit");
const { analyzeDrawing } = require("./analyze");
const { uploadMiddleware, processImage } = require("./image");
const { chat } = require("./assistant");

const app = express();
const PORT = process.env.PORT || 3000;

// Security headers
app.use(helmet());
app.use(cors());
app.use(express.json({ limit: "1mb" }));

// Rate limiting: 30 analyses per hour per IP
const analysisLimiter = rateLimit({
  windowMs: 60 * 60 * 1000,
  max: 30,
  message: {
    error: "Too many requests. Please try again later.",
    retryAfterMinutes: 60,
  },
  standardHeaders: true,
  legacyHeaders: false,
});

// Rate limiting: 60 assistant messages per hour per IP
const assistantLimiter = rateLimit({
  windowMs: 60 * 60 * 1000,
  max: 60,
  message: {
    error: "Too many messages. Please try again later.",
    retryAfterMinutes: 60,
  },
  standardHeaders: true,
  legacyHeaders: false,
});

// App secret validation middleware
function validateAppSecret(req, res, next) {
  const appSecret = process.env.APP_SECRET;
  if (!appSecret) {
    return next();
  }

  const provided = req.headers["x-app-secret"];
  if (provided !== appSecret) {
    return res.status(403).json({ error: "Unauthorized" });
  }
  next();
}

// Health check
app.get("/health", (req, res) => {
  res.json({ status: "ok", service: "little-artist-backend" });
});

// Main analysis endpoint
app.post(
  "/api/analyze",
  validateAppSecret,
  analysisLimiter,
  uploadMiddleware,
  async (req, res) => {
    try {
      const childAge = parseInt(req.body.age) || 5;

      if (!req.file) {
        return res.status(400).json({ error: "No image provided" });
      }

      // Compress and convert image to base64
      const base64Image = await processImage(req.file.buffer);

      // Call Claude API
      const analysis = await analyzeDrawing(base64Image, childAge);

      res.json({ success: true, analysis });
    } catch (err) {
      console.error("Analysis error:", err.message);

      if (err.status === 401) {
        return res
          .status(500)
          .json({ error: "Server configuration error. Please contact support." });
      }

      res.status(err.status || 500).json({
        error: err.userMessage || "Analysis failed. Please try again.",
      });
    }
  }
);

// Personal assistant chat endpoint
app.post("/api/assistant", validateAppSecret, assistantLimiter, async (req, res) => {
  try {
    const { message, history = [] } = req.body;

    if (!message?.trim()) {
      return res.status(400).json({ error: "No message provided" });
    }

    const reply = await chat(message, history);
    res.json({ success: true, reply });
  } catch (err) {
    console.error("Assistant error:", err.message);

    if (err.status === 401) {
      return res
        .status(500)
        .json({ error: "Server configuration error. Please contact support." });
    }

    res.status(err.status || 500).json({
      error: err.userMessage || "Assistant failed to respond. Please try again.",
    });
  }
});

app.listen(PORT, () => {
  console.log(`Little Artist backend running on port ${PORT}`);

  if (!process.env.ANTHROPIC_API_KEY) {
    console.warn(
      "WARNING: ANTHROPIC_API_KEY is not set. Analysis requests will fail."
    );
  }
});
