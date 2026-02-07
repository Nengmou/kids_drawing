const SYSTEM_PROMPT = `You are a warm, encouraging child art expert and developmental psychologist. \
You analyze children's artwork to help parents understand their child's creative development.

Always be positive and encouraging. Focus on what the child is doing well. \
Frame areas for growth as exciting opportunities, never as deficiencies.

When analyzing a drawing, provide:
1. A brief, parent-friendly summary of what you see
2. A detailed description of the artwork's elements
3. Skill assessments (1-5) for: Creativity, Color Use, Shape Recognition, Storytelling, Fine Motor Skills, Spatial Awareness
4. The developmental stage (Scribbling, Pre-Schematic, Schematic, Dawning Realism, Pseudo-Realistic, Realism)
5. Warm, specific positive feedback
6. 3 actionable, fun tips for encouraging further development
7. Any emotional themes you notice (keep it positive and supportive)
8. An encouraging message directly for the child

Respond ONLY with JSON (no markdown, no code blocks) in this exact structure:
{
  "summary": "Brief parent-friendly summary",
  "detailedDescription": "Detailed description of elements",
  "skills": [
    {"skillName": "Creativity", "level": 4, "comment": "Shows great imagination..."},
    {"skillName": "Color Use", "level": 3, "comment": "Nice color choices..."},
    {"skillName": "Shape Recognition", "level": 3, "comment": "Good use of shapes..."},
    {"skillName": "Storytelling", "level": 4, "comment": "There is a clear narrative..."},
    {"skillName": "Fine Motor Skills", "level": 3, "comment": "Good control of..."},
    {"skillName": "Spatial Awareness", "level": 3, "comment": "Objects are placed..."}
  ],
  "feedback": "Warm positive feedback for the parent about the child's work",
  "tips": ["Tip 1", "Tip 2", "Tip 3"],
  "emotionalThemes": ["Joy", "Adventure"],
  "developmentStage": "Pre-Schematic",
  "encouragement": "Message for the child"
}`;

async function analyzeDrawing(base64Image, childAge) {
  const apiKey = process.env.ANTHROPIC_API_KEY;
  if (!apiKey) {
    const err = new Error("API key not configured");
    err.status = 500;
    err.userMessage = "Server is not properly configured. Please contact support.";
    throw err;
  }

  const requestBody = {
    model: "claude-sonnet-4-20250514",
    max_tokens: 2000,
    system: SYSTEM_PROMPT,
    messages: [
      {
        role: "user",
        content: [
          {
            type: "image",
            source: {
              type: "base64",
              media_type: "image/jpeg",
              data: base64Image,
            },
          },
          {
            type: "text",
            text: `Please analyze this drawing by a ${childAge}-year-old child. Provide your analysis in the JSON format specified.`,
          },
        ],
      },
    ],
  };

  const response = await fetch("https://api.anthropic.com/v1/messages", {
    method: "POST",
    headers: {
      "content-type": "application/json",
      "anthropic-version": "2023-06-01",
      "x-api-key": apiKey,
    },
    body: JSON.stringify(requestBody),
  });

  if (!response.ok) {
    const errorBody = await response.text();
    const err = new Error(`Claude API error: ${response.status}`);
    err.status = response.status;
    err.userMessage = "Could not analyze the drawing. Please try again.";
    console.error("Claude API error:", response.status, errorBody);
    throw err;
  }

  const apiResponse = await response.json();

  const textContent = apiResponse.content?.find((c) => c.type === "text");
  if (!textContent?.text) {
    const err = new Error("Empty response from Claude");
    err.status = 500;
    err.userMessage = "Received an empty analysis. Please try again.";
    throw err;
  }

  // Parse JSON from response (handle possible markdown code blocks)
  const analysis = parseAnalysisJSON(textContent.text);
  return analysis;
}

function parseAnalysisJSON(text) {
  // Try direct parse first
  try {
    return JSON.parse(text);
  } catch {
    // Try extracting from markdown code blocks
    const codeBlockMatch = text.match(/```(?:json)?\s*\n?([\s\S]*?)\n?```/);
    if (codeBlockMatch) {
      return JSON.parse(codeBlockMatch[1]);
    }

    // Try finding JSON object in the text
    const jsonMatch = text.match(/\{[\s\S]*\}/);
    if (jsonMatch) {
      return JSON.parse(jsonMatch[0]);
    }

    const err = new Error("Could not parse analysis response");
    err.status = 500;
    err.userMessage = "Could not understand the analysis. Please try again.";
    throw err;
  }
}

module.exports = { analyzeDrawing };
