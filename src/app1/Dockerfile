# Use a slim Python image for efficiency
FROM python:3.9-slim
WORKDIR /app
COPY app.py .
# Install dependency
RUN pip install Flask
# Expose the internal port for the container environment
EXPOSE 8081
CMD ["python", "app.py"]