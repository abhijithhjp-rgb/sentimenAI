import torch
from transformers import AutoTokenizer, AutoModelForSequenceClassification
from app.config import MODEL_NAME ,MAX_LENGTH

tokenizer = AutoTokenizer.from_pretrained(MODEL_NAME)
model = AutoModelForSequenceClassification.from_pretrained(MODEL_NAME)

model.eval()

def analyze(text : str) :

    if not text.strip():
        raise ValueError("Text cannot be empty")
    inputs = tokenizer(text, return_tensors="pt",truncation = True , max_length = MAX_LENGTH)
    with torch.inference_mode() :
        outputs = model(**inputs)

    probabilities = torch.softmax(outputs.logits, dim=1)
    predicted_class = torch.argmax(probabilities, dim=1).item()
    sentiment = model.config.id2label[predicted_class]
    confidence = probabilities[0][predicted_class].item()
    return {"sentiment" : sentiment ,
            "confidence" : confidence ,
            "model" : MODEL_NAME}

if __name__ == "__main__":
    print(analyze("I love this movie"))
    print(analyze("I hate this product"))
