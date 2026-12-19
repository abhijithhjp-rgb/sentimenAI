import logging

from fastapi import FastAPI , HTTPException
from app.model import analyze
from app.schemas import AnalyzeRequest , AnalyzeResponse

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(title="SentimentAI", version="1.0.0")



@app.post("/api/analyze" , response_model=AnalyzeResponse)
def analyze_text(body:AnalyzeRequest):
    try: 
        result = analyze(body.text)
        return result
    
    except ValueError as exc:
            raise HTTPException(status_code=422, detail=str(exc))
    except Exception:
        logger.exception("Sentiment analysis failed")
        raise HTTPException(
            status_code=500,
            detail="Unable to analyze text."
        )

@app.get("/api/health")
def health_check():
    return {"status": "ok"}