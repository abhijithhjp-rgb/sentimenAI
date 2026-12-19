import pytest
from app.model import analyze
from app.config import MODEL_NAME


def test_positive_sentiment():
    result = analyze("i absolutely love this product ")
    assert result ["sentiment"] == "POSITIVE"

def test_negative_sentiment():
    result = analyze("i absolutely hate this product ")
    assert result ["sentiment"] == "NEGATIVE"

def test_result_structure():
    result = analyze("the product is nice")
    assert result["sentiment"] in ["NEGATIVE" , "POSITIVE"]
    assert isinstance(result["confidence"], float)
    assert 0 <= result["confidence"] <= 1
    assert result["model"] == MODEL_NAME


def test_empty_text():
    with pytest.raises(ValueError):
        analyze("   ")
