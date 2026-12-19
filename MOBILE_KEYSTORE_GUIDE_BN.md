# মোবাইল দিয়ে Release Keystore সাইনিং (বিস্তারিত)

স্টোরে **debug-সাইনড APK চলবে না**। লাগবে নিজের **upload keystore**।

> সতর্কতা: keystore + পাসওয়ার্ড হারালে একই অ্যাপ আইডি দিয়ে আপডেট পাবলিশ করা প্রায় অসম্ভব। সেফ জায়গায় ব্যাকআপ রাখুন। GitHub পাবলিক রিপোতে কমিট করবেন না।

---

## উপায় ক (সুপারিশ): Termux দিয়ে ফোনে keystore বানানো

### ১) Termux ইনস্টল
- F-Droid থেকে **Termux** ইনস্টল করুন (Play Store পুরনো হলে এড়াবেন)।

### ২) Java (keytool) ইনস্টল
Termux খুলে:
```bash
pkg update && pkg upgrade -y
pkg install openjdk-17 -y
keytool -help | head
```

### ৩) Keystore তৈরি
```bash
cd ~/storage/shared/Download 2>/dev/null || cd ~
# স্টোরেজ অ্যাক্সেস প্রথমবার:
# termux-setup-storage

keytool -genkey -v \
  -keystore upload-keystore.jks \
  -storetype JKS \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias upload
```

প্রশ্নগুলোতে:
- **password**: শক্ত পাসওয়ার্ড (store + key একই রাখলে মনে রাখা সহজ)
- **name / org**: আপনার নাম বা GolpoGhor
- বাকি Enter চাপলেও চলে

ফাইল: `upload-keystore.jks` (Download ফোল্ডারে রাখলে সহজে পাবেন)

### ৪) GitHub Secrets-এ তোলা (ফোন ব্রাউজার)

কম্পিউটার ছাড়াই:

**A. Base64 এনকোড (Termux)**
```bash
base64 -w0 upload-keystore.jks > keystore.b64.txt
# ফাইল খুলে পুরো এক লাইন কপি করুন (বড় টেক্সট)
```

**B. GitHub → আপনার রিপো → Settings → Secrets and variables → Actions → New repository secret**

| Secret name | মান |
|-------------|-----|
| `KEYSTORE_BASE64` | `keystore.b64.txt` এর পুরো টেক্সট |
| `KEYSTORE_PASSWORD` | store password |
| `KEY_PASSWORD` | key password |
| `KEY_ALIAS` | `upload` |

### ৫) CI দিয়ে সাইনড APK
- রিপোতে `android/app/build.gradle.kts` এ release signing (এই জিপের মতো) থাকতে হবে
- `flutter-ci.yml`-এ keystore decode স্টেপ যোগ করুন (জিপের example দেখুন)
- Actions → workflow চালান → Artifact থেকে **সাইনড** `app-release.apk` নামান

### ৬) ফোনে টেস্ট
- Artifact APK ডাউনলোড → ইনস্টল  
- Settings → About এ ভার্সন দেখুন  

---

## উপায় খ: শুধু GitHub Actions (keystore ছাড়া টেস্ট)

CI এখন অনেক সময় **debug key** দিয়ে সাইন করে — নিজের ফোনে চলে, কিন্তু **Galaxy/Play-এ আপলোড রিজেক্ট** হতে পারে। স্টোরের আগে উপায় ক লাগবেই।

---

## উপায় গ: PC / ল্যাপটপ থাকলে
```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
একই Secrets সেট করুন। অথবা লোকাল:
```bash
# android/key.properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=upload-keystore.jks

flutter build apk --release
```

---

## key.properties ফরম্যাট (`android/key.properties` — gitignore)
```
storePassword=আপনার_স্টোর_পাস
keyPassword=আপনার_কি_পাস
keyAlias=upload
storeFile=upload-keystore.jks
```
`storeFile` পাথ `android/` ফোল্ডার থেকে রিলেটিভ।

---

## যা করবেন না
- keystore ইমেইল/Messenger-এ পাঠাবেন না
- পাসওয়ার্ড README বা কোডে লিখবেন না
- প্রতি রিলিজে নতুন keystore বানাবেন না (আপডেট ভাঙবে)
