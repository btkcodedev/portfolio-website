FROM node:26.15.0-trixie-slim@sha256:d1bc497dd8ceb2b022365a924f667bca16d1cfe64079911ede70f426a8346818 AS node-base
FROM node-base AS build
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm install --global npm@12.2.2 && npm ci

COPY . .
RUN npm run build && npm prune --omit=dev

FROM node-base
WORKDIR /app

ENV NODE_ENV=production
COPY --from=build /app/out ./out
COPY --from=build /app/node_modules ./node_modules

USER node
EXPOSE 3000
CMD ["./node_modules/.bin/serve", "out"]
