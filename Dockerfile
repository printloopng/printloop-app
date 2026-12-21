ARG APP=customer

FROM node:22-bookworm-slim AS base
WORKDIR /app
RUN corepack enable
ENV NEXT_TELEMETRY_DISABLED=1


FROM base AS deps
COPY pnpm-lock.yaml pnpm-workspace.yaml package.json ./
COPY apps/landing/package.json apps/landing/package.json
COPY apps/customer/package.json apps/customer/package.json
COPY apps/shop/package.json apps/shop/package.json
COPY apps/backoffice/package.json apps/backoffice/package.json
COPY packages/ui/package.json packages/ui/package.json
COPY packages/api-client/package.json packages/api-client/package.json
COPY packages/auth/package.json packages/auth/package.json
COPY packages/config/package.json packages/config/package.json
COPY e2e/package.json e2e/package.json
RUN pnpm install --frozen-lockfile --ignore-scripts


FROM base AS build
ARG APP
ENV NODE_ENV=production
ENV NEXT_PUBLIC_STORAGE_ORIGIN=""
COPY --from=deps /app/node_modules ./node_modules
COPY --from=deps /app/apps/landing/node_modules apps/landing/node_modules
COPY --from=deps /app/apps/customer/node_modules apps/customer/node_modules
COPY --from=deps /app/apps/shop/node_modules apps/shop/node_modules
COPY --from=deps /app/apps/backoffice/node_modules apps/backoffice/node_modules
COPY --from=deps /app/packages/ui/node_modules packages/ui/node_modules
COPY --from=deps /app/packages/api-client/node_modules packages/api-client/node_modules
COPY --from=deps /app/packages/auth/node_modules packages/auth/node_modules
COPY --from=deps /app/packages/config/node_modules packages/config/node_modules
COPY . .
RUN pnpm turbo run build --filter=@printloop/${APP}


FROM node:22-bookworm-slim AS runner
ARG APP
WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    tini \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd -r nextjs && useradd -r -g nextjs -u 10001 nextjs

ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1
ENV PORT=3000
ENV HOSTNAME=0.0.0.0
ENV APP_NAME=${APP}

COPY --from=build --chown=nextjs:nextjs /app/apps/${APP}/.next/standalone ./
COPY --from=build --chown=nextjs:nextjs /app/apps/${APP}/.next/static ./apps/${APP}/.next/static
COPY --from=build --chown=nextjs:nextjs /app/apps/${APP}/public ./apps/${APP}/public

USER nextjs
EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:'+ (process.env.PORT||3000)).then(r=>process.exit(r.status<500?0:1)).catch(()=>process.exit(1))"

ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["sh", "-c", "node apps/${APP_NAME}/server.js"]
