
import express from "express";

const app = express();

app.use(express.json({ limit: "1mb" }));

app.post("/chat", async (req, res) => {
  try {
    const apiKey = process.env.OLLAMA_API_KEY;

    if (!apiKey) {
      return res.status(500).json({
        error: "Ollama API key missing"
      });
    }

    const messages = req.body.messages;

    if (!Array.isArray(messages)) {
      return res.status(400).json({
        error: "Invalid messages"
      });
    }

    const response = await fetch(
      "https://ollama.com/api/chat",
      {
        method: "POST",
        headers: {
          "Authorization": `Bearer ${apiKey}`,
          "Content-Type": "application/json"
        },
        body: JSON.stringify({
          model: "deepseek-v4.1-flash",
          messages,
          stream: false
        })
      }
    );

    if (!response.ok) {
      return res.status(response.status).json({
        error: await response.text()
      });
    }

    const data = await response.json();

    res.json({
      reply: data.message.content
    });

  } catch (error) {
    console.error(error);

    res.status(500).json({
      error: "AI connection failed"
    });
  }
});

app.listen(process.env.PORT || 3000);
