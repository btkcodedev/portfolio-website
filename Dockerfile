FROM node:26.15.1-trixie-slim@sha256:a74d637856659a6f5bb7e8e815a0c9c0be1901711ae0d0279c1e8a53e8d0c27e AS node-base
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
