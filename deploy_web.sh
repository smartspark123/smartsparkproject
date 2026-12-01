#!/bin/bash
# SmartSpark Web Deployment Script
# Rebuild Flutter web app and sync to web_deploy directory

echo "Building Flutter web app..."
flutter build web --release

echo "Syncing to web_deploy..."
rm -rf web_deploy/*
cp -r build/web/* web_deploy/

echo "Build complete! Files are in web_deploy/"
echo ""
echo "To deploy to Vercel:"
echo "1. Commit and push the web_deploy directory"
echo "2. Vercel will auto-deploy from vercel.json config"
echo ""
echo "Teacher dashboard: /teacher-dashboard (after teacher login)"
