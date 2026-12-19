# TODO (Step 1): Complete this Dockerfile for app/main.py:
# 1. FROM python:3.12-slim
# 2. WORKDIR /app
# 3. COPY app/requirements.txt .
# 4. RUN pip install --no-cache-dir -r requirements.txt
# 5. COPY app/main.py .
# 6. EXPOSE 8000
# 7. CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]

FROM python:3.12-slim
WORKDIR /app
# Replace with complete instructions above
