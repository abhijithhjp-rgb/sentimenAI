from pydantic import BaseModel ,field_validator

class AnalyzeRequest(BaseModel):
    text: str

    @field_validator("text")
    @classmethod
    def validate_text(cls, value: str) -> str:
        if not value.strip():
            raise ValueError("Text cannot be empty")
        return value


class AnalyzeResponse(BaseModel):
    sentiment:str 
    confidence:float
    model:str