FROM oven/bun:1.5.0 AS base
WORKDIR /app
COPY package.json bun.lock ./
COPY patches ./patches

FROM base AS build
RUN bun install --frozen-lockfile
COPY tsconfig.json ./
COPY src src
RUN bun build --compile --aot src/index.ts --outfile /app/blacklist-butler

FROM base AS deps
RUN bun install --frozen-lockfile --production

FROM oven/bun:1.5.0 AS runtime
WORKDIR /app
ENV NODE_ENV=production \
    PORT=3000

# The shared image also runs the Bun migration scripts.
COPY --from=deps /app/node_modules node_modules
COPY src src
COPY package.json bun.lock tsconfig.json ./
COPY --from=build --chmod=0755 /app/blacklist-butler /app/blacklist-butler

USER bun
EXPOSE 3000
ENTRYPOINT ["/app/blacklist-butler"]
