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
ENV NODE_ENV=production
ENV NEXT_PUBLIC_STORAGE_ORIGIN=""
COPY --from=deps /app ./
COPY . .
RUN pnpm turbo run build --filter=@printloop/backoffice


FROM node:22-bookworm-slim AS runner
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

COPY --from=build --chown=nextjs:nextjs /app/apps/backoffice/.next/standalone ./
COPY --from=build --chown=nextjs:nextjs /app/apps/backoffice/.next/static ./apps/backoffice/.next/static
COPY --from=build --chown=nextjs:nextjs /app/apps/backoffice/public ./apps/backoffice/public

USER nextjs
EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
  CMD node -e "fetch('http://127.0.0.1:'+ (process.env.PORT||3000)).then(r=>process.exit(r.status<500?0:1)).catch(()=>process.exit(1))"

ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["node", "apps/backoffice/server.js"]
