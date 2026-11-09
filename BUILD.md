# world-today-blog — Build Notes

## One-line install (fresh Ubuntu/Debian VM)

```bash
curl -fsSL https://raw.githubusercontent.com/UncleD0886475978/world-today-blog/main/setup.sh | bash
```

The script installs its own prerequisites — git and curl (base tools), plus Ruby via `ruby-full` with build tools (`build-essential`, `zlib1g-dev`) and Bundler via `gem install bundler` — through apt/official sources, then clones the repo (into `~/repos/world-today-blog` when run outside a checkout), runs `bundle install`, and builds the site with `bundle exec jekyll build`. On non-apt platforms it falls back to checking for the tools and printing install guidance.

Alternative (clone and run):

```bash
git clone https://github.com/UncleD0886475978/world-today-blog.git
cd world-today-blog
./setup.sh
```

- **Repo:** https://github.com/UncleD0886475978/world-today-blog
- **Public status:** Public (contents listed and raw files fetched via the GitHub connector without restriction).
- **Stack actually found:** Jekyll (Ruby) — confirmed, despite the repo's "Python" language tag. Proof: `Gemfile` (`gem "github-pages"`, `jekyll-feed`, `jekyll-seo-tag`), `_config.yml` (title "The World Today", `theme: minima`, `baseurl: "/world-today-blog"`, plugins jekyll-feed + jekyll-seo-tag), plus `_posts/`, `_layouts/`, `_pages/`, `about.md`. The Python presence is a separate automation side: the root `Dockerfile` is a UBI9 Python 3.11 image that references `requirements.txt`, `generate_posts.py`, `scheduler.py`, and `entrypoint.sh` for generating posts — it is not how the site itself is built or served, and setup.sh does not build it (so Docker is not installed by this script).
- **What setup.sh does:** Bootstraps base tools (git, curl) and Ruby + Bundler on Ubuntu/Debian, finds or clones the repo, runs `bundle install`, then `bundle exec jekyll build`, and prints the serve command plus the correct local URL including the baseurl: http://localhost:4000/world-today-blog/.
- **Issue it prevents:** Chasing the misleading Python language tag (or the Python Dockerfile) when the site only builds with Ruby/Jekyll — and landing on a 404 at localhost:4000 because the baseurl path was left off.
