# world-today-blog — Build Notes

- **Repo:** https://github.com/UncleD0886475978/world-today-blog
- **Public status:** Public (contents listed and raw files fetched via the GitHub connector without restriction).
- **Stack actually found:** Jekyll (Ruby) — confirmed, despite the repo's "Python" language tag. Proof: `Gemfile` (`gem "github-pages"`, `jekyll-feed`, `jekyll-seo-tag`), `_config.yml` (title "The World Today", `theme: minima`, `baseurl: "/world-today-blog"`, plugins jekyll-feed + jekyll-seo-tag), plus `_posts/`, `_layouts/`, `_pages/`, `about.md`. The Python presence is a separate automation side: the root `Dockerfile` is a UBI9 Python 3.11 image that references `requirements.txt`, `generate_posts.py`, `scheduler.py`, and `entrypoint.sh` for generating posts — it is not how the site itself is built or served.
- **What setup.sh does:** Finds or clones the repo, checks Ruby (with the official download URL if missing) and Bundler (installs it with `gem install bundler` if missing), runs `bundle install`, then `bundle exec jekyll build`, and prints the serve command plus the correct local URL including the baseurl: http://localhost:4000/world-today-blog/.
- **Issue it prevents:** Chasing the misleading Python language tag (or the Python Dockerfile) when the site only builds with Ruby/Jekyll — and landing on a 404 at localhost:4000 because the baseurl path was left off.
