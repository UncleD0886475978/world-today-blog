#!/usr/bin/env bash
# setup.sh — world-today-blog
# Verified from the repo: this IS a Jekyll site — Gemfile (github-pages,
# jekyll-feed, jekyll-seo-tag) and _config.yml (theme: minima,
# baseurl: /world-today-blog) are both present, with _posts/ and _layouts/.
# (The root Dockerfile is a separate Python automation image for
# generating posts; the site itself builds with Jekyll. This script does
# NOT build that side Dockerfile, so Docker is not bootstrapped here.)
# VM bootstrap: on a fresh Ubuntu/Debian VM this script INSTALLS its own
# prerequisites (git/curl base tools, then Ruby + Bundler) and builds
# end-to-end. On non-apt platforms it falls back to check-and-guide.
set -e

REPO_NAME="world-today-blog"
OWNER="UncleD0886475978"
REPO_URL="https://github.com/${OWNER}/${REPO_NAME}.git"
RUN_ONELINE="curl -fsSL https://raw.githubusercontent.com/${OWNER}/${REPO_NAME}/main/setup.sh | bash"

if [ -f "$0" ]; then
  SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
else
  SCRIPT_DIR="$PWD"
fi
# SCRIPT_DIR is only informational here (locate-or-clone below uses $PWD /
# ~/repos); it keeps the curl|bash case ($0 = "bash") from misbehaving.
echo "    Script dir: ${SCRIPT_DIR}"

echo "==> Step 1/5: Platform check + base bootstrap (git, curl)"
SUDO=""
if [ "$(id -u)" -ne 0 ]; then
  if command -v sudo >/dev/null 2>&1; then
    SUDO="sudo"
  else
    echo "ERROR: this script needs root or sudo to install packages."
    exit 1
  fi
fi
APT=0
if [ "$(uname -s)" = "Linux" ] && command -v apt-get >/dev/null 2>&1; then APT=1; fi
INSTALLED=""
APT_UPDATED=""
note_installed() { INSTALLED="${INSTALLED} $1"; }
apt_update_once() {
  if [ -z "${APT_UPDATED}" ]; then $SUDO apt-get update -y; APT_UPDATED=1; fi
}
apt_install() {
  apt_update_once
  DEBIAN_FRONTEND=noninteractive $SUDO apt-get install -y "$@"
}
if [ "${APT}" -eq 1 ]; then
  BASE_PKGS=""
  command -v git >/dev/null 2>&1 || BASE_PKGS="${BASE_PKGS} git"
  command -v curl >/dev/null 2>&1 || BASE_PKGS="${BASE_PKGS} curl"
  [ -f /etc/ssl/certs/ca-certificates.crt ] || BASE_PKGS="${BASE_PKGS} ca-certificates"
  command -v gpg >/dev/null 2>&1 || BASE_PKGS="${BASE_PKGS} gnupg"
  if [ -n "${BASE_PKGS}" ]; then
    echo "    Installing base tools:${BASE_PKGS}"
    # shellcheck disable=SC2086
    apt_install ${BASE_PKGS}
    note_installed "${BASE_PKGS}"
  else
    echo "    Base tools already present (git, curl, ca-certificates, gnupg)."
  fi
else
  echo "    Non-apt platform detected — bootstrap will only CHECK tools and print install guidance."
fi

install_ruby() {
  if command -v ruby >/dev/null 2>&1 && command -v bundle >/dev/null 2>&1; then echo "    ruby + bundler: already present ($(ruby --version | awk '{print $1, $2}'))"; return 0; fi
  [ "${APT}" -eq 1 ] || return 1
  echo "    Installing ruby-full + build tools, then bundler..."
  apt_install ruby-full build-essential zlib1g-dev
  $SUDO gem install bundler --no-document
  note_installed "ruby bundler"
}

echo "==> Step 2/5: Locate the repo"
if [ -f "Gemfile" ] && [ -f "_config.yml" ]; then
  REPO_DIR="$PWD"
  echo "    Already inside the repo checkout: $REPO_DIR"
else
  if ! command -v git >/dev/null 2>&1; then
    echo "    ERROR: git not found. Install it from: https://git-scm.com/downloads"
    exit 1
  fi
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

echo "==> Step 3/5: Bootstrap prerequisites (Ruby + Bundler)"
MISSING_LIST=""
if ! install_ruby; then
  if command -v ruby >/dev/null 2>&1 && ! command -v bundle >/dev/null 2>&1; then
    echo "    Bundler not found — installing it (gem install bundler)..."
    gem install bundler || MISSING_LIST="${MISSING_LIST} bundler(gem install bundler)"
  else
    MISSING_LIST="${MISSING_LIST} ruby(https://www.ruby-lang.org/en/downloads/ — on Debian/Ubuntu: sudo apt install ruby-full build-essential zlib1g-dev)"
  fi
fi
if [ -n "${MISSING_LIST}" ]; then
  echo "ERROR: could not auto-install on this platform. Missing:${MISSING_LIST}"
  echo "Install the tool(s) manually, then re-run this script."
  exit 1
fi
echo "    ruby: $(ruby --version)"
echo "    bundler: $(bundle --version)"

echo "==> Step 4/5: Install dependencies (bundle install)"
bundle install

echo "==> Step 5/5: Build the site (bundle exec jekyll build)"
bundle exec jekyll build
echo "    Built site is in: $REPO_DIR/_site"

cat <<EOF

=================== BOOTSTRAP SUMMARY ===================
Installed during this run:${INSTALLED:- (nothing — all tools were already present)}
Working copy: ${REPO_DIR}
Next time, set up from scratch on any fresh Ubuntu VM with one line:
  ${RUN_ONELINE}
=========================================================
EOF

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
