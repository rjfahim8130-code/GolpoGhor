# CI-তে Release সাইনিং

## GitHub Secrets (Settings → Secrets → Actions)
- `KEYSTORE_BASE64` — `base64 -w0 upload-keystore.jks` এর আউটপুট
- `KEYSTORE_PASSWORD` — store password
- `KEY_PASSWORD` — key password
- `KEY_ALIAS` — সাধারণত `upload`
- আগের মতো: `SUPABASE_URL`, `SUPABASE_ANON_KEY`, R2 secrets

## CI ধাপ (সংক্ষেপ)
```yaml
- name: Decode keystore
  run: |
    echo "${{ secrets.KEYSTORE_BASE64 }}" | base64 -d > android/upload-keystore.jks
    cat > android/key.properties << PROP
    storePassword=${{ secrets.KEYSTORE_PASSWORD }}
    keyPassword=${{ secrets.KEY_PASSWORD }}
    keyAlias=${{ secrets.KEY_ALIAS }}
    storeFile=upload-keystore.jks
    PROP

- name: Build signed APK
  run: flutter build apk --release --dart-define=...
```
