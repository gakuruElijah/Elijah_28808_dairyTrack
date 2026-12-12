/** @type {import('next').NextConfig} */
const nextConfig = {
  experimental: {
    serverComponentsExternalPackages: ['oracledb'],
  },
  images: {
    remotePatterns: [],
  },
};

export default nextConfig;
