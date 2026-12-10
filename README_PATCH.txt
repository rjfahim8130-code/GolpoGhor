White-screen / Build fix for GitHub Pages
=========================================

Error was:
  Couldn't find the placeholder for base href.
  Please add <base href="$FLUTTER_BASE_HREF"> to web/index.html

Correct approach:
  web/index.html  →  <base href="$FLUTTER_BASE_HREF">
  build command   →  flutter build web --base-href /GolpoGhor/

Files:
  .github/workflows/web-deploy.yml
  web/index.html

Push to main → wait for Actions green → open:
  https://rjfahim8130-code.github.io/GolpoGhor/
