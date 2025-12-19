# Use official Flutter stable image
FROM cirrusci/flutter:stable

# Set working directory
WORKDIR /app

# Copy pubspec and lock files
COPY pubspec.* ./

# Get dependencies
RUN flutter pub get

# Copy source code
COPY . .

# Build APK for Android
RUN flutter build apk --release

# Build IPA for iOS (requires MacOS environment - this will fail on Linux)
# Uncomment below line if building on MacOS CI agent
# RUN flutter build ios --release --no-codesign

# Expose port for devtools if needed
EXPOSE 9100

# Default command (show help)
CMD ["flutter", "help"]
