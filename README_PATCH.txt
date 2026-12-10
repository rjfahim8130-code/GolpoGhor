GolpoGhor — GitHub Pages white screen fix
=========================================

Problem:
  Deployed site had <base href="/"> but lives at
  https://rjfahim8130-code.github.io/GolpoGhor/
  → JS/CSS load from wrong path → white screen.

Files to copy into repo root:

1. .github/workflows/web-deploy.yml
   - flutter build web --base-href /GolpoGhor/
   - sed base href in web/index.html before build
   - copies index.html → 404.html (SPA / go_router)

2. web/index.html
   - <base href="/GolpoGhor/">
   - dark loading background (less "white flash")

After push:
  Actions → "Deploy Flutter Web to GitHub Pages" → wait green
  Hard refresh: https://rjfahim8130-code.github.io/GolpoGhor/

Also set in Supabase → Authentication → URL Configuration:
  Site URL: https://rjfahim8130-code.github.io/GolpoGhor/
  Redirect URLs: same + /**
