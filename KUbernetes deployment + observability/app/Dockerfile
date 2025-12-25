# Builder stage
FROM python:3.9-slim AS builder

WORKDIR /app

# Install build dependencies if needed (e.g., for some python packages)
# RUN apt-get update && apt-get install -y gcc

COPY requirements.txt .
RUN pip install --user --no-cache-dir -r requirements.txt

# Final stage
FROM python:3.9-slim

WORKDIR /app

# Create a non-root user
RUN groupadd -r appuser && useradd -r -g appuser appuser

# Copy installed packages from builder
COPY --from=builder /root/.local /home/appuser/.local

# Copy application code
COPY main.py .

# Set ownership
RUN chown -R appuser:appuser /app

# Switch to non-root user
USER appuser

# Add local bin to PATH
ENV PATH=/home/appuser/.local/bin:$PATH

# Expose the port
EXPOSE 5000

# Use Gunicorn to run the application
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "main:app", "--workers", "2", "--timeout", "120"]
