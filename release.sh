#!/bin/sh
set -e

cd PipePipeClient
git pull --ff-only origin dev
git push --force git@codeberg.org:NullPointerException/PipePipeClient.git
cd ../PipePipeExtractor
git pull --ff-only origin main
git push --force git@codeberg.org:NullPointerException/PipePipeExtractor.git
cd ..
if [ -n "$1" ]; then
    vim fastlane/metadata/android/en-US/changelogs/$1.txt
else
    echo "No version number provided. Skipping changelog edit."
fi
git add .
git commit -a
git push origin HEAD
git push --force git@codeberg.org:NullPointerException/PipePipe.git
