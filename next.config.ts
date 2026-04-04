import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  reactStrictMode: true,
  outputFileTracingRoot: process.cwd(),
  experimental: {
    workerThreads: true,
    webpackBuildWorker: false,
  },
};

export default nextConfig;
