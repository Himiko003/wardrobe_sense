FROM node:24-slim

WORKDIR /app

# Copy package manifests first for Docker layer caching
COPY package*.json ./
COPY prisma ./prisma
COPY prisma7.config.ts ./

RUN npm ci

# Copy source and build NestJS + Prisma client
COPY . .

# prisma generate only needs schema structure; pass a placeholder URL for build time
RUN DATABASE_URL="postgresql://placeholder:placeholder@localhost:5432/placeholder" npx prisma generate \
  && npm run build

RUN mkdir -p /app/uploads

ENV NODE_ENV=production
ENV PORT=3000

EXPOSE 3000

CMD ["sh", "-c", "npx prisma migrate deploy && node dist/main"]
