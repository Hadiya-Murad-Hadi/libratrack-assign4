FROM node:20-alpine
WORKDIR /app
ENV NODE_ENV=production

# Dependencies first, so Docker reuses this layer when only the code changes
COPY package*.json ./
RUN npm ci --omit=dev

COPY server.js schema.sql ./
COPY public ./public

# Last, so a new delay only rebuilds this small layer
COPY RESPONSE_DELAY ./

USER node
EXPOSE 8080
CMD ["node", "server.js"]
