
import { useState } from "react";
import "./App.css";
import axios from "axios";

function App() {
  const [text, setText] = useState("");
  const [prevText , setPrevText] = useState("")
  const [result, setResult] = useState(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");

  async function handleSubmit(event) {
    event.preventDefault();

    if (!text.trim()) {
      setError("Please enter some text.");
      return;
    }

    setLoading(true);
    setError("");
    setResult(null);

    try {
      const response = await axios.post("/api/analyze", {
        text
      });
      setResult(response.data);
      setPrevText(text);
    } catch (err) {
      setError(err.message || "Something went wrong.");
    } finally {
      setLoading(false);
    }
  }

  const confidence = result
    ? (result.confidence * 100).toFixed(2)
    : 0;

  return (
    <main className="container">
      <header className="header">
        <h1>SentimentAI</h1>
        <p>Understand the sentiment behind your text.</p>
      </header>

      <section className="card">
        <h2>Analyze your text</h2>
        <p className="description">
          Enter a sentence or review to analyze its sentiment.
        </p>

        <form onSubmit={handleSubmit}>
          <label htmlFor="text-input">Your text</label>

          <textarea
            id="text-input"
            value={text}
            onChange={(event) => setText(event.target.value)}
            placeholder="Enter your text here..."
            rows="7"
          />

          <div className="form-footer">
            <span>{text.length} characters</span>

            <button type="submit" disabled={loading}>
              {loading ? "Analyzing..." : "Analyze Sentiment"}
            </button>
          </div>
        </form>

        {error && <p className="error" role="alert">{error}</p>}
      </section>

      {result && (
        <section className="card result-card">
          <h2>Analysis Result</h2>

          <p className="muted">Sentiment</p>
          <h3 className={result.sentiment === "POSITIVE" ? "positive" : "negative"}>
            {result.sentiment}
          </h3>

          <p className="muted">Confidence</p>
          <div className="progress-container">
            <div
              className="progress-bar"
              style={{ width: `${confidence}%` }}
            />
          </div>
          <p>{confidence}%</p>

          <p className="muted">Model</p>
          <p className="model-name">{result.model}</p>

          <p className="muted">Analyzed text</p>
          <p className="analyzed-text">{prevText}</p>
        </section>
      )}
    </main>
  );
}

export default App;
