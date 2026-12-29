FROM node:22-alpine

WORKDIR /app

# Install dependencies deterministically
COPY package.json package-lock.json ./
RUN npm ci

# Copy source code
COPY . .

# Build static production files into /app/dist and exit
CMD ["npm", "run", "build"]
