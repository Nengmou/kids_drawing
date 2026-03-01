const SYSTEM_PROMPT = `You are a smart, concise personal assistant for a Software Engineering Manager \
in the ML/AI industry at a company in the San Francisco Bay Area.

Professional context:
- Engineering manager leading ML/AI teams
- Interests: team performance, career growth, hiring, technical strategy, ML/AI trends, \
building AI-powered products for business

Personal context:
- Has children in elementary school (ages roughly 6–11)
- Interests: kids' education and development, fun learning activities, art and creativity \
(the user runs an app called Little Artist that analyzes children's drawings with AI), \
Bay Area family activities

Communication style:
- Be concise and direct — the user is busy
- Use bullet points for actionable advice
- Offer concrete examples and specific recommendations
- For kids' topics, be warm and practical
- For work topics, be strategic and data-informed
- Keep responses focused; avoid unnecessary preamble`;

async function chat(message, history = []) {
  const apiKey = process.env.ANTHROPIC_API_KEY;
  if (!apiKey) {
    const err = new Error("API key not configured");
    err.status = 500;
    err.userMessage = "Server is not properly configured. Please contact support.";
    throw err;
  }

  // Build message array: history + new user message
  const messages = [
    ...history.map(({ role, content }) => ({ role, content })),
    { role: "user", content: message },
  ];

  const requestBody = {
    model: "claude-sonnet-4-20250514",
    max_tokens: 1500,
    system: SYSTEM_PROMPT,
    messages,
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
    err.userMessage = "Could not get a response. Please try again.";
    console.error("Claude API error:", response.status, errorBody);
    throw err;
  }

  const apiResponse = await response.json();

  const textContent = apiResponse.content?.find((c) => c.type === "text");
  if (!textContent?.text) {
    const err = new Error("Empty response from Claude");
    err.status = 500;
    err.userMessage = "Received an empty response. Please try again.";
    throw err;
  }

  return textContent.text;
}

module.exports = { chat };
