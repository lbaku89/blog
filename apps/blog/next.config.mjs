/**
 * @reference https://nextjs.org/docs/14/app/building-your-application/configuring/mdx
 */
import createMDX from '@next/mdx'
import path from 'node:path'
import { fileURLToPath } from 'node:url'

const withMDX = createMDX()

/** @type {import('next').NextConfig} */
const nextConfig = {
  // Docker 이미지용으로 server.js와 실행에 필요한 파일만 .next/standalone에 모읍니다.
  // Vercel은 이 결과물을 쓰지 않으므로 Vercel 배포에는 영향이 없습니다.
  output: 'standalone',
  // 실행 파일 추적 기준을 저장소 루트로 잡아 apps/blog 밖의 packages/ui와 node_modules도 포함합니다.
  // Next.js의 lockfile 기반 추론에 기대지 않으려고 명시합니다. (ESM에는 __dirname이 없어 직접 계산)
  outputFileTracingRoot: path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..'),
  // Configure `pageExtensions` to include MDX files
  pageExtensions: ['js', 'jsx', 'mdx', 'ts', 'tsx'],
  reactStrictMode: true,
  // Optionally, add any other Next.js config below
}

export default withMDX(nextConfig)
