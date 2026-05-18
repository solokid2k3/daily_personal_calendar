# --- Build Stage ---
FROM dart:stable AS build

WORKDIR /app

# Copy pubspec and get dependencies first (cache layer)
COPY pubspec.* ./
RUN dart pub get

# Copy source code and compile
COPY . .
RUN dart pub get
RUN dart compile exe lib/server.dart -o /app/server

# --- Run Stage ---
FROM debian:bookworm-slim

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY --from=build /app/server /app/server

EXPOSE 8080

CMD ["/app/server"]
