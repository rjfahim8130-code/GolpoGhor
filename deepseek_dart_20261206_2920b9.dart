// File: lib/features/legal/presentation/screens/legal_screen.dart
// ─────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';

class LegalScreen extends StatelessWidget {
  final String type; // terms | privacy

  const LegalScreen({super.key, required this.type});

  bool get _isTerms => type == 'terms';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isBn = Localizations.localeOf(context).languageCode == 'bn';

    final title = _isTerms ? l10n.terms : l10n.privacy;
    final body = isBn
        ? (_isTerms ? _termsBn : _privacyBn)
        : (_isTerms ? _termsEn : _privacyEn);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            body,
            style: const TextStyle(height: 1.6, fontSize: 14),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  static const _termsBn = '''
ব্যবহারের শর্তাবলী
গল্পঘর (GolpoGhor)

গল্পঘরে স্বাগতম। গল্পঘর ব্যবহার করার মাধ্যমে আপনি এই ব্যবহারের শর্তাবলী মেনে চলতে সম্মত হচ্ছেন।

১. গল্পঘরের সেবা
গল্পঘর একটি বাংলা সাহিত্য ও ডিজিটাল কনটেন্ট প্ল্যাটফর্ম। ব্যবহারকারীরা গল্প, উপন্যাস, ভিডিও পড়তে, লিখতে ও দেখতে পারবেন।

২. অ্যাকাউন্ট ও ব্যবহারকারীর দায়িত্ব
• সঠিক তথ্য প্রদান করুন
• নিজের লগইন তথ্য সুরক্ষিত রাখুন
• অন্যের অ্যাকাউন্টে অননুমোদিত প্রবেশ করবেন না

৩. কনটেন্টের মালিকানা ও কপিরাইট
আপনার সৃষ্টির ওপর আপনার অধিকার বজায় থাকবে। তবে প্রকাশের মাধ্যমে গল্পঘরকে সীমিত লাইসেন্স প্রদান করছেন।

৪. কনটেন্ট প্রকাশ ও মডারেশন
বেআইনি, ঘৃণাত্মক, হয়রানিমূলক বা কপিরাইট লঙ্ঘনকারী কনটেন্ট নিষিদ্ধ।

৫. ভিডিও প্রকাশের নিয়ম
ভিডিও সর্বোচ্চ ১৫ মিনিট এবং ৫০ MB।

৬. মন্তব্য ও সামাজিক আচরণ
অন্য ব্যবহারকারীর প্রতি সম্মান বজায় রাখুন।

৭. ডাউনলোড ও অফলাইন ব্যবহার
ডাউনলোড শুধু ব্যক্তিগত ব্যবহারের জন্য।

৮. রিপোর্ট ও অভিযোগ
অ্যাপের রিপোর্ট ফিচার ব্যবহার করুন।

৯. বিজ্ঞাপন ও প্রিমিয়াম ফিচার
ভবিষ্যতে চালু হতে পারে।

১০. সেবার প্রাপ্যতা
সেবা নিরবচ্ছিন্ন রাখার চেষ্টা করা হবে।

১১. অ্যাকাউন্ট স্থগিত বা বন্ধ
শর্ত লঙ্ঘনে অ্যাকাউন্ট বন্ধ হতে পারে।

১২. শর্তাবলীর পরিবর্তন
শর্তাবলী হালনাগাদ হতে পারে।

১৩. প্রযোজ্য আইন
প্রযোজ্য আইন অনুসরণ করা হবে।

১৪. যোগাযোগ
ইমেইল: support@golpoghor.app
''';

  static const _privacyBn = '''
গোপনীয়তা নীতি
গল্পঘর (GolpoGhor)

আপনার ব্যক্তিগত তথ্যের গোপনীয়তা আমাদের কাছে গুরুত্বপূর্ণ।

১. আমরা কী তথ্য সংগ্রহ করি
• নাম, ইমেইল, ডাক নাম, প্রোফাইল ছবি
• আপনার লেখা কনটেন্ট
• মন্তব্য, রিঅ্যাকশন, ফলো

২. তথ্য কেন ব্যবহার করা হয়
• অ্যাকাউন্ট তৈরি ও লগইন
• সেবা প্রদান
• নিরাপত্তা

৩. তথ্য কোথায় সংরক্ষণ করা হয়
• Supabase (ডেটাবেস)
• Cloudflare R2 (মিডিয়া)
• ডিভাইসের স্থানীয় স্টোরেজ

৪. তথ্য শেয়ার
আপনার তথ্য বিক্রি করা হয় না।

৫. প্রকাশ্য প্রোফাইল
প্রকাশ্য কনটেন্ট অন্যরা দেখতে পারেন।

৬. আপনার অধিকার
• প্রোফাইল দেখতে ও সম্পাদনা করতে পারবেন
• অ্যাকাউন্ট মুছে ফেলার অনুরোধ করতে পারবেন

৭. কুকি ও স্থানীয় স্টোরেজ
অ্যাপের কার্যকারিতার জন্য প্রয়োজনীয়।

৮. তথ্যের নিরাপত্তা
যুক্তিসংগত ব্যবস্থা গ্রহণ করা হয়।

৯. শিশু ও কিশোর ব্যবহারকারী
প্রযোজ্য আইন অনুসরণ করা হবে।

১০. বিজ্ঞাপন ও ভবিষ্যৎ সেবা
প্রযোজ্য ক্ষেত্রে জানানো হবে।

১১. নীতিমালার পরিবর্তন
হালনাগাদ হতে পারে।

১২. যোগাযোগ
ইমেইল: support@golpoghor.app
''';

  static const _termsEn = '''
Terms of Use
GolpoGhor

Welcome to GolpoGhor. By using GolpoGhor, you agree to these Terms of Use.

1. GolpoGhor Service
GolpoGhor is a Bengali literature and digital content platform.

2. Account and User Responsibility
• Provide accurate information
• Protect your login credentials
• Do not access other accounts without authorization

3. Content Ownership and Copyright
You retain ownership of your creations. Publishing grants GolpoGhor a limited license.

4. Content Publishing and Moderation
Illegal, hateful, harassing or rights-infringing content is prohibited.

5. Video Publishing Rules
Maximum 15 minutes and 50 MB.

6. Comments and Social Conduct
Respect other users.

7. Downloads and Offline Use
For personal use only.

8. Reports and Complaints
Use the app's report feature.

9. Advertising and Premium Features
May be introduced in the future.

10. Service Availability
Reasonable efforts will be made.

11. Account Suspension or Termination
Violations may result in account closure.

12. Changes to the Terms
Terms may be updated.

13. Applicable Law
Applicable law will be followed.

14. Contact
Email: support@golpoghor.app
''';

  static const _privacyEn = '''
Privacy Policy
GolpoGhor

Your privacy is important to us.

1. What Information We Collect
• Name, email, nickname, profile picture
• Your content
• Comments, reactions, follows

2. Why Information Is Used
• Account creation and login
• Service provision
• Security

3. Where Information Is Stored
• Supabase (database)
• Cloudflare R2 (media)
• Local device storage

4. Information Sharing
We do not sell your information.

5. Public Profile
Public content may be seen by others.

6. Your Rights
• View and edit your profile
• Request account deletion

7. Cookies and Local Storage
Necessary for app functionality.

8. Information Security
Reasonable measures are taken.

9. Children and Adolescent Users
Applicable laws will be followed.

10. Advertising and Future Services
Will be communicated when applicable.

11. Changes to the Policy
May be updated.

12. Contact
Email: support@golpoghor.app
''';
}