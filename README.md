
# SentimentAI

An AI-powered sentiment analysis application that
classifies English text as positive or negative using
a pretrained Hugging Face Transformer model.

## Features

- Positive and negative sentiment classification.
- Confidence score for each prediction.
- REST API using FastAPI.
- Web interface using HTML, CSS and JavaScript.

## Technology Stack

- Python
- Hugging Face Transformers
- PyTorch
- FastAPI
- Pydantic
- HTML, CSS and JavaScript
- Docker

## Project Structure

sentimentAI/
├── app/
├── static/
├── tests/
├── data/
├── pyproject.toml
└── README.md

## Installation

Clone the repository:

    git clone <repository-url>

Navigate into the project:

    cd sentimentAI

Install dependencies:

    uv sync

## Running the Application

    uv run uvicorn app.main:app --reload

Open the application at:

    http://127.0.0.1:8000

API documentation:

    http://127.0.0.1:8000/docs

## Model

distilbert/distilbert-base-uncased-finetuned-sst-2-english

## Project Status

Under development.
