# scoria.cc: the site and the manual for Scoria (https://github.com/RAGTUX-COM/Scoria).

# The Scoria checkout `media`, `marks` and `releases` copy from: beside this repository unless SCORIA_REPO says otherwise
scoria := env_var_or_default("SCORIA_REPO", "../scoria")

default:
    @just --list

# Build scoria.cc into dist/scoria (exits 1 on a dead link)
build:
    npm install --silent && npm run build

# Build scoria.cc and serve it on http://localhost:4321/
serve:
    npm install --silent && npm run serve

# Serve scoria.cc and rebuild on change
watch:
    npm install --silent && npm run watch

# Re-cut the site's copy of Scoria's README recordings from its docs/img/app
media:
    cp -f {{scoria}}/docs/img/app/*.gif {{scoria}}/docs/img/app/*.png sites/scoria/assets/img/app/
    @echo "sites/scoria/assets/img/app refreshed from {{scoria}}/docs/img/app"

# Re-cut the logo, the small logo and the favicon from Scoria's docs/img/marks
marks:
    cp -f {{scoria}}/docs/img/marks/clast-orange.svg sites/scoria/assets/logo.svg
    cp -f {{scoria}}/docs/img/marks/clast-small-orange.svg sites/scoria/assets/logo-small.svg
    cp -f {{scoria}}/docs/img/marks/favicon.svg sites/scoria/assets/favicon.svg
    @echo "sites/scoria/assets logo.svg, logo-small.svg and favicon.svg refreshed from {{scoria}}/docs/img/marks"

# Re-cut the releases page from Scoria's docs/releases.html, the copy the app compiles in
releases:
    cp -f {{scoria}}/docs/releases.html sites/scoria/content/releases.html
    @echo "sites/scoria/content/releases.html refreshed from {{scoria}}/docs/releases.html"

# Every copy at once
sync: media marks releases
