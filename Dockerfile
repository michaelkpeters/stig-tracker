FROM python:3.12-slim

WORKDIR /app
COPY server.py .
COPY index.html .

EXPOSE 8765

ENV PYTHONUNBUFFERED=1
ENV PORT=8765
ENV HOST=0.0.0.0

CMD ["python3", "server.py"]
