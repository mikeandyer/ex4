import type { NextConfig } from "next";
import path from "path";

const nextConfig: NextConfig = {
  turbopack: {
    root: path.resolve(__dirname),
  },
  experimental: {
    // Disable Turbopack disk cache to prevent SST file corruption
    // when multiple next dev instances run concurrently in CI/test environments.
    turbopackFileSystemCacheForDev: false,
  },
};

export default nextConfig;
