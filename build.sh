#!/bin/sh
# Builds the standalone offline app into ./app (the page source is index.html, also used for the claude.ai artifact).
set -e
cd "$(dirname "$0")"
mkdir -p app
{
  printf '<!doctype html>\n<html lang="de">\n<head>\n<meta charset="utf-8">\n'
  printf '<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">\n'
  printf '<meta name="theme-color" content="#1f5c4a">\n<meta name="apple-mobile-web-app-capable" content="yes">\n'
  printf '<meta name="mobile-web-app-capable" content="yes">\n<meta name="apple-mobile-web-app-title" content="Kasse">\n'
  printf '<link rel="manifest" href="manifest.webmanifest">\n<link rel="apple-touch-icon" href="apple-touch-icon.png">\n'
  printf '<style>:root{padding-top:env(safe-area-inset-top,0px);padding-bottom:env(safe-area-inset-bottom,0px);box-sizing:border-box;height:100%%}</style>\n'
  printf '</head>\n<body>\n'
  cat index.html
  printf '\n</body>\n</html>\n'
} > app/index.html
sed -i 's|https://cdn.jsdelivr.net/npm/qrcode-generator@1.4.4/qrcode.js|qrcode.js|' app/index.html
cp vendor/qrcode.js app/qrcode.js
cp anleitung.html app/
cp sw.js manifest.webmanifest icon-192.png icon-512.png apple-touch-icon.png app/
echo "built app/"
