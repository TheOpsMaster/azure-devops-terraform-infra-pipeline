# Build Stage: Use the full Go environment to compile the application
FROM golang:1.22-alpine AS builder

WORKDIR /app
COPY app.go .

# Compile the Go application, statically linked for portability
RUN go build -ldflags="-s -w" -o /app/app .

# Final Stage: Use a minimal scratch image for the final deployment
FROM alpine/git:latest AS alpine-base

# Use the alpine base for a minimal footprint
FROM alpine:latest
WORKDIR /app

# Copy the compiled executable from the builder stage
COPY --from=builder /app/app .

# Expose the port
EXPOSE 8082

# Run the compiled executable
CMD ["./app"]