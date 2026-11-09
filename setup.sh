#!/usr/bin/env bash
# setup.sh — world-today-blog
# Verified from the repo: this IS a Jekyll site — Gemfile (github-pages,
# jekyll-feed, jekyll-seo-tag) and _config.yml (theme: minima,
# baseurl: /world-today-blog) are both present, with _posts/ and _layouts/.
# (The root Dockerfile is a separate Python automation image for
# generating posts; the site itself builds with Jekyll.)
set -e

REPO_NAME="world-today-blog"
REPO_URL="https://github.com/UncleD0886475978/${REPO_NAME}.git"

echo "==> Step 1/4: Locate the repo"
if [ -f "Gemfile" ] && [ -f "_config.yml" ]; then
  REPO_DIR="$PWD"
  echo "    Already inside the repo checkout: $REPO_DIR"
else
  REPO_DIR="$HOME/repos/$REPO_NAME"
  if [ -d "$REPO_DIR/.git" ]; then
    echo "    Existing checkout found — pulling latest..."
    git -C "$REPO_DIR" pull --ff-only || true
  else
    echo "    Cloning $REPO_URL into $REPO_DIR ..."
    mkdir -p "$HOME/repos"
    git clone "$REPO_URL" "$REPO_DIR"
  fi
fi
cd "$REPO_DIR"

echo "==> Step 2/4: Check Ruby + Bundler"
if ! command -v ruby >/dev/null 2>&1; then
  echo "    ERROR: Ruby not found. Install it from: https://www.ruby-lang.org/en/downloads/"
  echo "           (On Debian/Ubuntu: sudo apt install ruby-full build-essential zlib1g-dev)"
  exit 1
fi
echo "    ruby: $(ruby --version)"
if ! command -v bundle >/dev/null 2>&1; then
  echo "    Bundler not found — installing it (gem install bundler)..."
  gem install bundler
fi
echo "    bundler: $(bundle --version)"

echo "==> Step 3/4: Install dependencies (bundle install)"
bundle install

echo "==> Step 4/4: Build the site (bundle exec jekyll build)"
bundle exec jekyll build
echo "    Built site is in: $REPO_DIR/_site"

echo ""
echo "============================================================"
echo "Done. The World Today blog built successfully."
echo "Local URL when serving: http://localhost:4000/world-today-blog/"
echo "  (the /world-today-blog part is the baseurl set in _config.yml)"
echo ""
echo "Next commands:"
echo "  Run:   bundle exec jekyll serve     # then open http://localhost:4000/world-today-blog/"
echo "  Stop:  Ctrl+C in the terminal running jekyll serve"
echo "  Logs:  Jekyll prints build/serve output in that same terminal;"
echo "         add --trace for a full error trace: bundle exec jekyll build --trace"
echo "============================================================"
