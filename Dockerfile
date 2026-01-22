FROM node:20-alpine

WORKDIR /app

# Install build tools
RUN apk add --no-cache python3 make g++ git

# Copy package files
COPY package*.json ./

# Install dependencies
RUN npm install --legacy-peer-deps

# Copy contracts, scripts, and tests
COPY contracts ./contracts
COPY scripts ./scripts
COPY test ./test
COPY hardhat.config.js .
COPY .env.example .env

# Expose ports for hardhat node
EXPOSE 8545

# Default command
CMD ["npm", "run", "node"]
