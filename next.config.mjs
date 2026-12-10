/** @type {import('next').NextConfig} */
const nextConfig = {
  reactStrictMode: true,
  // Lancement via server.mjs (DAT §1) : aucun accès réseau requis à l'exécution
  serverExternalPackages: ['@prisma/client', '@react-pdf/renderer', 'qrcode'],
  images: { unoptimized: true },
};
export default nextConfig;
