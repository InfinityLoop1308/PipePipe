#!/bin/sh
set -e

# Force-sync a Codeberg mirror, asking first if that would drop changes.
mirror() {
    url=git@codeberg.org:NullPointerException/$1.git
    git fetch -q "$url" "$2"
    remote=$(git rev-parse FETCH_HEAD)
    # "+" marks commits whose patch is not in HEAD (rewritten copies are "-")
    lost=$(git cherry HEAD "$remote" | sed -n 's/^+ //p')
    if [ -n "$lost" ]; then
        echo "$1: these Codeberg commits will be lost:"
        git log --no-walk --format='  %h %an %ad %s' --date=short $lost
        printf 'Overwrite them? [y/N] '
        read -r answer || answer=
        case $answer in
            y|Y) ;;
            *) echo "Aborted."; exit 1 ;;
        esac
    fi
    git push --force-with-lease="$2:$remote" "$url" "HEAD:$2"
}

cd PipePipeClient
git pull --ff-only origin dev
mirror PipePipeClient dev
cd ../PipePipeExtractor
git pull --ff-only origin main
mirror PipePipeExtractor main
cd ..
if [ -n "$1" ]; then
    vim fastlane/metadata/android/en-US/changelogs/$1.txt
else
    echo "No version number provided. Skipping changelog edit."
fi
git add .
git commit -a
git push origin HEAD
mirror PipePipe main
