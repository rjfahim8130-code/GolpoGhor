# CI Fix – শুধু প্রয়োজনীয় ফাইল

## সমস্যা
```
The current Dart SDK version is 3.14.0.
Because golpoghor requires SDK version >=3.19.0 <4.0.0, version solving failed.
```

## সমাধান
`pubspec.yaml` → SDK constraint: `>=3.5.0 <4.0.0`
এবং অব্যবহৃত `crypto` dependency সরানো হয়েছে।

## কিভাবে apply করবে
1. এই ZIP এক্সট্র্যাক্ট করো
2. রিপো রুটে ওভাররাইট করো:
   - `pubspec.yaml`
   - `.github/workflows/flutter-ci.yml`
3. Commit + push
4. CI আবার চলবে

## রিপো থেকে মুছে ফেলো (যদি এখনো থাকে)
এগুলো শুধু ডেলিভারি নোট ছিল — অ্যাপের দরকার নেই:
- BATCH1_CHANGES.md
- BATCH2_CHANGES.md
- BATCH3_CHANGES.md
- BATCH4_CHANGES.md
- BATCH5_CHANGES.md
- BATCH6_CHANGES.md
- BATCH7_CHANGES.md
- BATCH8_CHANGES.md
- BATCH9_CHANGES.md
- BATCH10_FINAL_CHANGES.md
- ALL_FIXES_README.md (যদি থাকে)

## রাখতে হবে
- lib/, assets/, supabase/, test/
- analysis_options.yaml, .gitignore, README.md
- pubspec.yaml (নতুন ভার্সন)
