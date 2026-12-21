
import { useEffect, useRef, useState, useCallback } from "react";
import axios from "axios";
import "./App.css";

import {
  getHistoryPage,
  countHistory,
  saveAnalysis,
  deleteAnalysis,
  clearHistory
} from "./db/historyDb";

const EXAMPLES = [
  "I absolutely love this product. It exceeded all my expectations!",
  "The service was disappointing and the quality was terrible."
];

function App() {
  // History state
  const [history, setHistory] = useState([]);
  const [historyCount, setHistoryCount] = useState(0);

  const [showHistory, setShowHistory] = useState(false);
  const [historyLoading, setHistoryLoading] = useState(false);
  const [loadingMore, setLoadingMore] = useState(false);

  const [hasMore, setHasMore] = useState(false);
  const [lastId, setLastId] = useState(null);
  const [historyError, setHistoryError] = useState("");

  // Refs for infinite scrolling
  const historyListRef = useRef(null);
  const loadMoreRef = useRef(null);
  const loadingMoreRef = useRef(false);

  // Analysis state
  const [text, setText] = useState("");
  const [prevText, setPrevText] = useState("");
  const [result, setResult] = useState(null);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");
  const [animatedConfidence, setAnimatedConfidence] = useState(0);
  const [resultReload,setResultReload] = useState(0);

  // Animate the confidence score after receiving a result
  useEffect(() => {
    if (!result) {
      setAnimatedConfidence(0);
      return;
    }

    const target = Math.min(
      Math.max(Number(result.confidence) * 100, 0),
      100
    );

    let startTime;
    let animationFrame;

    const duration = 1100;

    function animate(timestamp) {
      if (!startTime) startTime = timestamp;

      const progress = Math.min(
        (timestamp - startTime) / duration,
        1
      );

      // Ease-out animation
      const easedProgress = 1 - Math.pow(1 - progress, 3);

      setAnimatedConfidence(target * easedProgress);

      if (progress < 1) {
        animationFrame = requestAnimationFrame(animate);
      }
    }

    animationFrame = requestAnimationFrame(animate);

    return () => cancelAnimationFrame(animationFrame);
  }, [result , resultReload]);

  // Get the history count when the application starts
  useEffect(() => {
    async function loadCount() {
      try {
        const count = await countHistory();
        setHistoryCount(count);
      } catch (err) {
        console.error("Failed to count history:", err);
      }
    }

    loadCount();
  }, []);

  // Close history using Escape and prevent background scrolling
  useEffect(() => {
    if (!showHistory) return;

    function handleEscape(event) {
      if (event.key === "Escape") {
        setShowHistory(false);
      }
    }

    const previousOverflow = document.body.style.overflow;

    document.body.style.overflow = "hidden";
    window.addEventListener("keydown", handleEscape);

    return () => {
      document.body.style.overflow = previousOverflow;
      window.removeEventListener("keydown", handleEscape);
    };
  }, [showHistory]);

  // Submit text for sentiment analysis
  async function handleSubmit(event) {
    event.preventDefault();

    const submittedText = text.trim();

    if (!submittedText) {
      setError("Please enter some text to analyze.");
      return;
    }

    setLoading(true);
    setError("");

    try {
      if (text != prevText){
          console.log("call api\n");
          const response = await axios.post("/api/analyze", {
            text: submittedText
          });
          setResult(response.data);
          setPrevText(submittedText);
          try {
          // Save the successful analysis in IndexedDB
              console.log("add to db\n");
              await saveAnalysis({
                text: submittedText,
                sentiment: response.data.sentiment,
                confidence: response.data.confidence,
                model: response.data.model
              });
              const count = await countHistory();
              setHistoryCount(count);

          } catch (storageError) {
            console.error("Failed to save analysis:", storageError);
          }

        }
      else {
        setResult(result)
        setResultReload((prev) => prev + 1);
      }

    } catch (err) {
      const detail = err.response?.data?.detail;

      const message = Array.isArray(detail)
        ? detail.map((item) => item.msg).join(", ")
        : detail || err.message || "Something went wrong.";

      setError(message);

    } finally {
      setLoading(false);
    }
  }

  // Use an example review
  function handleExample(example) {
    setText(example);
    setError("");
  }

  // Clear the input and current result
  function handleClear() {
    setText("");
    setResult(null);
    setError("");
    setPrevText("");
  }

  // Open history and fetch the first 10 records
  async function handleOpenHistory() {
    setShowHistory(true);
    setHistory([]);
    setHistoryLoading(true);
    setHistoryError("");
    setLastId(null);
    setHasMore(false);

    try {
      const [page, total] = await Promise.all([
        getHistoryPage(10, null),
        countHistory()
      ]);

      setHistory(page.records);
      setHistoryCount(total);
      setHasMore(page.hasMore);

      if (page.records.length > 0) {
        setLastId(page.records[page.records.length - 1].id);
      }

    } catch (err) {
      console.error("Failed to load history:", err);
      setHistoryError("Unable to load analysis history.");

    } finally {
      setHistoryLoading(false);
    }
  }

  // Load the next 10 records
  const loadMoreHistory = useCallback(async () => {
    if (
      loadingMoreRef.current ||
      !hasMore ||
      historyLoading ||
      lastId === null
    ) {
      return;
    }

    loadingMoreRef.current = true;
    setLoadingMore(true);

    try {
      const page = await getHistoryPage(10, lastId);

      setHistory(current => [...current, ...page.records]);

      setHasMore(page.hasMore);

      if (page.records.length > 0) {
        setLastId(page.records[page.records.length - 1].id);
      }

    } catch (err) {
      console.error("Failed to load more history:", err);
      setHistoryError("Unable to load more records.");
      setHasMore(false);

    } finally {
      loadingMoreRef.current = false;
      setLoadingMore(false);
    }
  }, [hasMore, historyLoading, lastId]);

  // Delete one history record
  async function handleDeleteHistory(id) {
    try {
      await deleteAnalysis(id);

      setHistory(current =>
        current.filter(record => record.id !== id)
      );

      setHistoryCount(current => Math.max(0, current - 1));

      setHistoryError("");

    } catch (err) {
      console.error("Failed to delete history:", err);
      setHistoryError("Unable to delete this analysis.");
    }
  }

  // Delete all history records
  async function handleClearHistory() {
    if (historyCount === 0) return;

    const confirmed = window.confirm(
      "Are you sure you want to delete all analysis history?"
    );

    if (!confirmed) return;

    try {
      await clearHistory();

      setHistory([]);
      setHistoryCount(0);
      setLastId(null);
      setHasMore(false);
      setHistoryError("");

    } catch (err) {
      console.error("Failed to clear history:", err);
      setHistoryError("Unable to clear history.");
    }
  }

  // Observe the bottom of the history list for pagination
  useEffect(() => {
    const root = historyListRef.current;
    const sentinel = loadMoreRef.current;

    if (
      !showHistory ||
      !hasMore ||
      historyLoading ||
      !root ||
      !sentinel
    ) {
      return;
    }

    const observer = new IntersectionObserver(
      (entries) => {
        if (entries.some(entry => entry.isIntersecting)) {
          loadMoreHistory();
        }
      },
      {
        root,
        rootMargin: "100px"
      }
    );

    observer.observe(sentinel);

    return () => observer.disconnect();

  }, [
    showHistory,
    hasMore,
    historyLoading,
    loadingMore,
    loadMoreHistory
  ]);

  // Format the saved analysis date
  function formatDate(dateString) {
    const date = new Date(dateString);

    if (Number.isNaN(date.getTime())) {
      return "Date unavailable";
    }

    return date.toLocaleString(undefined, {
      dateStyle: "medium",
      timeStyle: "short"
    });
  }

  const confidence = Number(result?.confidence);
  const isPositive = result?.sentiment === "POSITIVE";

  return (
    <main className="app-shell">

      {/* Original top navigation */}
      <nav className="topbar">

        <div className="brand">
          <div className="brand-mark">S</div>

          <div className="brand-info">
            <span className="brand-name">SentimentAI</span>
            <span className="brand-caption">
              INTELLIGENCE WORKSPACE
            </span>
          </div>
        </div>

        <div className="model-badge">
          <span className="status-dot"></span>
          DISTILBERT · SST-2
        </div>

      </nav>

      {/* Hero section */}
      <header className="hero">
        <span className="eyebrow">
          AI-POWERED SENTIMENT ANALYSIS
        </span>

        <h1>
          Understand the feeling
          <br />
          behind <span>the words.</span>
        </h1>

        <p>
          Transform text into meaningful insights.
          Discover whether the sentiment is positive or negative.
        </p>
      </header>

      {/* Workspace toolbar - Option 2 */}
      <div className="workspace-toolbar">

        <button
          type="button"
          className="history-toolbar-button"
          onClick={handleOpenHistory}
          aria-haspopup="dialog"
          aria-expanded={showHistory}
        >
          <span className="history-toolbar-icon" aria-hidden="true">
            ◷
          </span>

          <span className="history-toolbar-copy">
            <strong>View analysis history</strong>

            <small>
              {historyCount}{" "}
              {historyCount === 1
                ? "saved analysis"
                : "saved analyses"}
            </small>
          </span>

          <span className="history-toolbar-arrow" aria-hidden="true">
            ↗
          </span>
        </button>

      </div>

      {/* Main workspace */}
      <section className="workspace">

        {/* Input panel */}
        <div className="panel input-panel">

          <div className="panel-heading">
            <div>
              <span className="panel-kicker">01 / INPUT</span>
              <h2>Analyze your text</h2>
              <p>Enter a review, thought or feedback.</p>
            </div>

            <div className="input-icon">Aa</div>
          </div>

          <form onSubmit={handleSubmit}>

            <div className="textarea-wrapper">
              <label htmlFor="text-input" className="input-label">
                Your text
              </label>

              <textarea
                id="text-input"
                value={text}
                onChange={(event) => setText(event.target.value)}
                placeholder="Start typing or paste your review here..."
                rows={7}
                aria-label="Text to analyze"
              />
            </div>

            <div className="input-meta">
              <span>{text.length} characters</span>

              {text.length > 0 && (
                <button
                  type="button"
                  className="clear-button"
                  onClick={handleClear}
                >
                  Clear text
                </button>
              )}
            </div>

            {error && (
              <div className="error-message" role="alert">
                <span>!</span>
                {error}
              </div>
            )}

            <button
              type="submit"
              className="analyze-button"
              disabled={loading}
            >
              {loading ? (
                <>
                  <span className="button-spinner"></span>
                  Analyzing text...
                </>
              ) : (
                <>
                  Analyze sentiment
                  <span className="button-arrow">↗</span>
                </>
              )}
            </button>

          </form>

          <div className="examples">
            <span className="examples-label">TRY AN EXAMPLE</span>

            <div className="example-buttons">
              {EXAMPLES.map((example, index) => (
                <button
                  type="button"
                  key={index}
                  className="example-button"
                  onClick={() => handleExample(example)}
                >
                  {index === 0 ? "Positive review" : "Negative review"}
                  <span>↗</span>
                </button>
              ))}
            </div>
          </div>

        </div>

        {/* Result panel */}
        <div className="panel result-panel" aria-live="polite">

          <div className="panel-heading">
            <div>
              <span className="panel-kicker">02 / INSIGHTS</span>
              <h2>Analysis result</h2>
              <p>Your sentiment prediction will appear here.</p>
            </div>

            <div className="result-icon">◉</div>
          </div>

          {loading ? (

            /* Loading state */
            <div className="loading-state">
              <div className="loader-orbit">
                <div className="loader-inner"></div>
              </div>

              <h3>Analyzing your text</h3>

              <p>
                Our AI model is examining the sentiment
                behind your words.
              </p>

              <div className="loading-dots">
                <span></span>
                <span></span>
                <span></span>
              </div>
            </div>

          ) : result ? (

            /* Result state */
            <div
              key={`${prevText}-${result.sentiment}`}
              className="result-content"
            >

              <div className="result-status">
                <span className="status-dot"></span>
                ANALYSIS COMPLETE
              </div>

              <div
                className={`sentiment-display ${
                  isPositive
                    ? "sentiment-positive"
                    : "sentiment-negative"
                }`}
              >
                <span className="sentiment-symbol">
                  {isPositive ? "↗" : "↘"}
                </span>

                <div>
                  <span className="sentiment-label">
                    DETECTED SENTIMENT
                  </span>

                  <h3>{result.sentiment}</h3>
                </div>
              </div>

              <div className="confidence-section">

                <div className="confidence-heading">
                  <div>
                    <span className="sentiment-label">
                      MODEL CONFIDENCE
                    </span>

                    <p>Prediction score</p>
                  </div>

                  <strong className="confidence-number">
                    {animatedConfidence.toFixed(2)}%
                  </strong>
                </div>

                <div
                  className="confidence-track"
                  role="progressbar"
                  aria-label="Model confidence"
                  aria-valuemin="0"
                  aria-valuemax="100"
                  aria-valuenow={Math.round(animatedConfidence)}
                >
                  <div
                    className={`confidence-fill ${
                      isPositive ? "fill-positive" : "fill-negative"
                    }`}
                    style={{
                      width: `${animatedConfidence}%`
                    }}
                  />
                </div>

                <p className="confidence-note">
                  Confidence represents the model's output score,
                  not a guarantee of correctness.
                </p>

              </div>

              <div className="result-divider"></div>

              <div className="detail-section">
                <span className="sentiment-label">ANALYZED TEXT</span>
                <p className="analyzed-text">{prevText}</p>
              </div>

              <div className="model-information">
                <span className="sentiment-label">POWERED BY</span>
                <p>{result.model}</p>
              </div>

            </div>

          ) : (

            /* Initial empty state */
            <div className="empty-state">

              <div className="empty-illustration">
                <div className="empty-circle">
                  <span>✳</span>
                </div>

                <div className="orbit orbit-one"></div>
                <div className="orbit orbit-two"></div>
              </div>

              <h3>Insights start here.</h3>

              <p>
                Enter your text and run an analysis.
                Your AI-powered sentiment results will appear here.
              </p>

              <div className="empty-tags">
                <span>POSITIVE</span>
                <span>NEGATIVE</span>
              </div>

            </div>

          )}

        </div>
      </section>

      {/* Footer */}
      <footer className="footer">
        <span>SentimentAI © 2026</span>
        <span>Built with DistilBERT & PyTorch</span>
      </footer>

      {/* History drawer */}
      {showHistory && (
        <div
          className="history-backdrop"
          onClick={(event) => {
            if (event.target === event.currentTarget) {
              setShowHistory(false);
            }
          }}
        >
          <aside
            className="history-drawer"
            role="dialog"
            aria-modal="true"
            aria-labelledby="history-title"
          >

            {/* Drawer header */}
            <div className="history-header">
              <div>
                <span className="panel-kicker">YOUR ACTIVITY</span>
                <h2 id="history-title">Analysis History</h2>

                <p>
                  {historyCount} saved{" "}
                  {historyCount === 1 ? "analysis" : "analyses"}
                </p>
              </div>

              <button
                type="button"
                className="history-close"
                onClick={() => setShowHistory(false)}
                aria-label="Close history"
              >
                ×
              </button>
            </div>

            {/* History toolbar */}
            <div className="history-toolbar">
              <span>Previous analyses</span>

              <button
                type="button"
                className="clear-history-button"
                onClick={handleClearHistory}
                disabled={historyCount === 0 || historyLoading}
              >
                Clear all
              </button>
            </div>

            {/* Errors */}
            {historyError && (
              <p className="history-error" role="alert">
                {historyError}
              </p>
            )}

            {/* Scrollable history records */}
            <div
              className="history-list"
              ref={historyListRef}
              aria-busy={historyLoading || loadingMore}
            >

              {historyLoading ? (

                <div className="history-empty">
                  <span className="button-spinner"></span>
                  <p>Loading your history...</p>
                </div>

              ) : history.length === 0 ? (

                <div className="history-empty">
                  <div className="history-empty-icon">◷</div>

                  <h3>No analysis history yet</h3>

                  <p>
                    Your previous sentiment analyses will
                    appear here once you start analyzing text.
                  </p>
                </div>

              ) : (

                history.map((record) => {
                  const positive = record.sentiment === "POSITIVE";

                  const rawScore = Number(record.confidence);
                  const score = Math.min(
                    Math.max(
                      Number.isFinite(rawScore) ? rawScore * 100 : 0,
                      0
                    ),
                    100
                  );

                  return (
                    <article
                      className="history-card"
                      key={record.id}
                    >

                      <div className="history-card-top">

                        <span
                          className={`history-sentiment ${
                            positive ? "positive-tag" : "negative-tag"
                          }`}
                        >
                          <span className="sentiment-dot"></span>
                          {record.sentiment}
                        </span>

                        <time
                          className="history-date"
                          dateTime={record.createdAt}
                        >
                          {formatDate(record.createdAt)}
                        </time>

                      </div>

                      <p className="history-text">
                        {record.text}
                      </p>

                      <div className="history-card-bottom">

                        <div className="history-score">

                          <div className="history-score-heading">
                            <span>CONFIDENCE</span>
                            <strong>{score.toFixed(2)}%</strong>
                          </div>

                          <div className="history-progress">
                            <div
                              className={
                                positive
                                  ? "history-positive-fill"
                                  : "history-negative-fill"
                              }
                              style={{ width: `${score}%` }}
                            />
                          </div>

                        </div>

                        <button
                          type="button"
                          className="delete-history-button"
                          onClick={() => handleDeleteHistory(record.id)}
                          aria-label="Delete this analysis"
                          title="Delete analysis"
                        >
                          Delete
                        </button>

                      </div>

                    </article>
                  );
                })

              )}

              {/* Pagination loading indicator */}
              {loadingMore && (
                <p className="history-loading">
                  Loading more analyses...
                </p>
              )}

              {/* IntersectionObserver target */}
              {hasMore && !historyLoading && (
                <div
                  ref={loadMoreRef}
                  className="history-sentinel"
                />
              )}

              {!hasMore && history.length > 0 && !loadingMore && (
                <p className="history-end">
                  You've reached the end of your history.
                </p>
              )}

            </div>

            {/* Drawer footer */}
            <div className="history-footer">
              <span>SentimentAI</span>
              <span>Stored locally in your browser</span>
            </div>

          </aside>
        </div>
      )}

    </main>
  );
}

export default App;
