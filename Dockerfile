
# Stage 1: Build the React frontend
FROM node:24-bookworm-slim AS frontend-builder

WORKDIR /frontend

# Copy dependency definitions first.
COPY frontend/package.json frontend/package-lock.json ./

# Install frontend dependencies.
RUN npm ci

# Copy frontend source files.
COPY frontend/index.html ./index.html
COPY frontend/vite.config.js ./vite.config.js
COPY frontend/public ./public
COPY frontend/src ./src

# Generate the production build.
RUN npm run build


# Stage 2: Run the FastAPI application
FROM python:3.12-slim-bookworm AS runtime

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy

# Install the OpenMP runtime required by PyTorch.
RUN apt-get update && apt-get install -y --no-install-recommends libgomp1 \
    && rm -rf /var/lib/apt/lists/*

# Copy the uv executable.
COPY --from=ghcr.io/astral-sh/uv:0.13.15 /uv /uvx /bin/

WORKDIR /app

# Install Python dependencies using the lockfile.
COPY pyproject.toml uv.lock ./

RUN uv sync --frozen --no-dev --no-install-project --python 3.12

# Copy backend source code.
COPY app/ ./app/

# Copy the React production build from Stage 1.
COPY --from=frontend-builder /frontend/dist ./frontend/dist

# Expose the application port.
EXPOSE 7860

# Start FastAPI using Uvicorn.
CMD ["uv", "run", "--no-sync", "uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "7860"]
