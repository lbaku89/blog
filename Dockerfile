# syntax=docker/dockerfile:1
# RUN --mount(캐시 마운트) 같은 최신 문법을 쓰기 위한 지시문입니다.

# 4단계로 이미지를 만듭니다. 1~3단계는 빌드 캐시로만 남고, 최종 이미지는 4단계(runner)입니다.
#   1. base         Node.js와 pnpm 준비
#   2. dependencies pnpm install
#   3. builder      pnpm build → .next/standalone 생성
#   4. runner       실행에 필요한 파일만 담은 최종 이미지
# COPY의 원본(앞쪽)만 내 Mac의 프로젝트 기준이고, 나머지 경로는 모두 이미지 안의 경로입니다.

# ── 1. base: Node.js와 pnpm 준비 ──────────────────────────
FROM node:22-bookworm-slim AS base
# 내 Mac의 pnpm과 상관없이 프로젝트와 같은 버전으로 빌드합니다.
RUN corepack enable && corepack prepare pnpm@10.26.2 --activate
WORKDIR /app

# ── 2. dependencies: 의존성 설치 ──────────────────────────
FROM base AS dependencies
# 의존성 목록만 먼저 복사합니다. 소스만 바뀌면 아래 pnpm install을 캐시로 건너뜁니다.
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
COPY apps/blog/package.json ./apps/blog/package.json
COPY packages/ui/package.json ./packages/ui/package.json
# --mount=type=cache  빌드 사이에 pnpm store를 유지해 이미 받은 패키지는 다시 내려받지 않습니다.
# --store-dir         pnpm에 같은 위치를 알려줍니다. target과 다르면 에러 없이 캐시만 비게 됩니다.
# --frozen-lockfile   lockfile에 기록된 버전 그대로 설치합니다.
# CI=true             lefthook이 Git 훅 설치를 건너뜁니다. (이미지 안에는 .git이 없음)
RUN --mount=type=cache,id=pnpm,target=/pnpm/store \
    CI=true pnpm install --frozen-lockfile --store-dir=/pnpm/store

# ── 3. builder: 블로그 빌드 ───────────────────────────────
FROM dependencies AS builder
# .dockerignore로 node_modules를 빼므로, 앞에서 설치한 Linux용 node_modules가 덮어써지지 않습니다.
COPY . .
# NEXT_PUBLIC_* 값은 빌드할 때 JS에 그대로 들어가므로 실행 시점(env_file)이 아니라 여기서 받습니다.
# 공개돼도 되는 값만 ARG로 넘깁니다. 비밀값은 빌드 기록에 남을 수 있습니다.
ARG NEXT_PUBLIC_GA_MEASUREMENT_ID=""
ENV NEXT_PUBLIC_GA_MEASUREMENT_ID=$NEXT_PUBLIC_GA_MEASUREMENT_ID
ENV NEXT_TELEMETRY_DISABLED=1
# output: 'standalone' 설정으로 server.js와 실행에 필요한 최소 node_modules가 .next/standalone에 생깁니다.
RUN pnpm build

# ── 4. runner: 실행용 최종 이미지 ─────────────────────────
# builder를 이어받지 않고 새로 시작해 필요한 결과물만 가져옵니다. (builder 그대로 1.67GB → 482MB)
FROM node:22-bookworm-slim AS runner
# 컨테이너의 시작 위치이자 process.cwd()입니다. 서버는 여기의 posts 폴더에서 글을 읽습니다.
WORKDIR /app/apps/blog
ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1
# 서버가 모든 주소에서 요청을 받게 합니다. Docker가 HOSTNAME에 컨테이너 ID를 넣기 때문에 덮어써야 합니다.
# 빠지면 서버가 컨테이너 IP(172.x)에서만 기다려서, 127.0.0.1로 요청하는 healthcheck가 항상 실패합니다.
ENV HOSTNAME=0.0.0.0
# compose.yaml ports의 컨테이너 포트(뒤쪽 숫자)와 같아야 합니다.
ENV PORT=3000

# 원본은 내 Mac이 아니라 builder 단계입니다.
# --chown: 아래 USER node가 .next/cache 등에 쓸 수 있게 합니다. 빠지면 이미지 최적화 캐시 저장이 EACCES로 실패합니다.
# standalone은 모노레포 구조 그대로라 /app에 풀면 server.js가 /app/apps/blog/server.js에 놓입니다.
COPY --from=builder --chown=node:node /app/apps/blog/.next/standalone /app
# static(CSS, JS)과 public은 standalone에 포함되지 않습니다. 빠지면 스타일과 이미지가 404가 됩니다.
COPY --from=builder --chown=node:node /app/apps/blog/.next/static ./.next/static
COPY --from=builder --chown=node:node /app/apps/blog/public ./public
# 게시글은 지금 standalone 추적으로도 포함되지만, 경로 코드가 바뀌면 빠질 수 있어 직접 복사합니다.
COPY --from=builder --chown=node:node /app/apps/blog/posts ./posts

# root가 아닌 일반 계정으로 실행합니다. node 계정은 Node.js 공식 이미지에 들어 있습니다.
USER node
# 표시용입니다. 실제 포트 연결은 compose.yaml의 ports가 합니다.
EXPOSE 3000
# 컨테이너가 시작될 때 실행할 명령입니다. 이미지에 있어서 Compose 없이 docker run으로도 바로 실행됩니다.
CMD ["node", "server.js"]
