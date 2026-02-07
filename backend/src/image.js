const multer = require("multer");
const sharp = require("sharp");

// Accept image uploads up to 10MB, store in memory
const uploadMiddleware = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 10 * 1024 * 1024 },
  fileFilter: (req, file, cb) => {
    if (file.mimetype.startsWith("image/")) {
      cb(null, true);
    } else {
      cb(new Error("Only image files are allowed"));
    }
  },
}).single("image");

// Compress and resize image to reduce API costs and latency
async function processImage(buffer) {
  const processed = await sharp(buffer)
    .resize(1024, 1024, { fit: "inside", withoutEnlargement: true })
    .jpeg({ quality: 80 })
    .toBuffer();

  return processed.toString("base64");
}

module.exports = { uploadMiddleware, processImage };
