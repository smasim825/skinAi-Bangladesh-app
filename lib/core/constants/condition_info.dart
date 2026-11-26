/// Educational metadata for the 7 skin conditions + Normal supported by BD-SkinNet.
///
/// Used only for general health education and explaining backend class names.
/// Never used to generate predictions or override backend triage output.
class ConditionInfo {
  const ConditionInfo({
    required this.key,
    required this.nameEn,
    required this.nameBn,
    required this.summaryEn,
    required this.summaryBn,
    required this.careTipsEn,
    required this.careTipsBn,
    this.imageAsset,
  });

  final String key;
  final String nameEn;
  final String nameBn;
  final String summaryEn;
  final String summaryBn;
  final String careTipsEn;
  final String careTipsBn;
  final String? imageAsset;
}

class ConditionCatalog {
  const ConditionCatalog._();

  static const List<ConditionInfo> all = [
    ConditionInfo(
      key: 'Atopic_Dermatitis',
      nameEn: 'Atopic Dermatitis',
      nameBn: 'অ্যাটোপিক ডার্মাটাইটিস',
      imageAsset: 'assets/images/conditions/psoriasis.jpg',
      summaryEn:
          'A chronic inflammatory skin condition causing dry, itchy, and inflamed patches, often linked with allergies or asthma.',
      summaryBn:
          'একটি দীর্ঘমেয়াদী ত্বকের প্রদাহজনিত অবস্থা যা শুষ্ক, চুলকানিযুক্ত এবং লালচে দাগ সৃষ্টি করে।',
      careTipsEn:
          'Keep skin moisturized, avoid harsh soaps, and consult a healthcare provider for safe management.',
      careTipsBn:
          'ত্বক আর্দ্র রাখুন, কড়া সাবান এড়িয়ে চলুন এবং নিরাপদ চিকিৎসার জন্য চিকিৎসকের পরামর্শ নিন।',
    ),
    ConditionInfo(
      key: 'Contact_Dermatitis',
      nameEn: 'Contact Dermatitis',
      nameBn: 'কন্টাক্ট ডার্মাটাইটিস',
      imageAsset: 'assets/images/conditions/acne.jpg',
      summaryEn:
          'A localized skin reaction triggered by direct contact with an irritant or allergen such as chemicals, detergents, or metals.',
      summaryBn:
          'রাসায়নিক, ডিটারজেন্ট বা অ্যালার্জেনের সংস্পর্শে আসার ফলে ত্বকে হওয়া প্রদাহ বা র‍্যাশ।',
      careTipsEn:
          'Identify and avoid the suspected trigger, wash gently with mild water, and seek pharmacy or clinic guidance.',
      careTipsBn:
          'সন্দেহজনক উপাদান এড়িয়ে চলুন, পরিষ্কার পানি দিয়ে ধুয়ে নিন এবং প্রয়োজনে চিকিৎসকের পরামর্শ নিন।',
    ),
    ConditionInfo(
      key: 'Eczema',
      nameEn: 'Eczema',
      nameBn: 'একজিমা',
      imageAsset: 'assets/images/conditions/eczema.jpg',
      summaryEn:
          'A common condition causing itchy, red, dry, or scaly skin patches that can flare up in humid or dry weather.',
      summaryBn:
          'একটি সাধারণ চর্মরোগ যাতে ত্বক শুষ্ক, লালচে, খসখসে হয় এবং তীব্র চুলকানি দেখা দেয়।',
      careTipsEn:
          'Avoid scratching to prevent infection, use fragrance-free moisturizers, and visit a health complex if persistent.',
      careTipsBn:
          'সংক্রমণ এড়াতে চুলকাবেন না, মৃদু ময়েশ্চারাইজার ব্যবহার করুন এবং না কমলে স্বাস্থ্যকেন্দ্রে যান।',
    ),
    ConditionInfo(
      key: 'Scabies',
      nameEn: 'Scabies',
      nameBn: 'খোস-পাঁচড়া',
      imageAsset: 'assets/images/conditions/scabies.jpg',
      summaryEn:
          'A contagious skin infestation caused by microscopic mites, characterized by intense itching (often worse at night) and small bumps.',
      summaryBn:
          'অণুবীক্ষণিক পরজীবী দ্বারা সৃষ্ট ছোঁয়াচে চর্মরোগ, যাতে রাতে তীব্র চুলকানি ও ছোট ফুসকুড়ি হয়।',
      careTipsEn:
          'Requires proper medical treatment; household members may also need evaluation and bedding should be washed in hot water.',
      careTipsBn:
          'সঠিক চিকিৎসা প্রয়োজন; পরিবারের অন্যান্য সদস্যদেরও পরীক্ষা এবং গরম পানিতে বিছানাপত্র ধোয়া জরুরি।',
    ),
    ConditionInfo(
      key: 'Seborrheic_Dermatitis',
      nameEn: 'Seborrheic Dermatitis',
      nameBn: 'সেবোরিক ডার্মাটাইটিস',
      imageAsset: 'assets/images/conditions/seborrheic.jpg',
      summaryEn:
          'An inflammatory condition affecting oil-rich areas like the scalp, face, and chest, causing flaky scales and redness.',
      summaryBn:
          'মাথার ত্বক, মুখ বা বুকের তৈলাক্ত অংশে খুশকির মতো আঁশ ও লালচে ভাব সৃষ্টিকারী প্রদাহ।',
      careTipsEn:
          'Gentle cleansing helps control flares; a pharmacist or doctor can recommend appropriate medicated washes.',
      careTipsBn:
          'নিয়মিত মৃদু পরিষ্কার রাখা সহায়ক; ফার্মাসিস্ট বা চিকিৎসক উপযুক্ত শ্যাম্পু বা লোশন নির্দেশ করতে পারেন।',
    ),
    ConditionInfo(
      key: 'Tinea',
      nameEn: 'Tinea (Ringworm)',
      nameBn: 'দাদ (টিনিয়া)',
      imageAsset: 'assets/images/conditions/tinea.jpg',
      summaryEn:
          'A superficial fungal infection common in warm, humid climates, often appearing as ring-shaped scaly patches.',
      summaryBn:
          'গরম ও আর্দ্র আবহাওয়ায় সাধারণ ছত্রাকজনিত সংক্রমণ, যা প্রায়ই গোলাকার চাকার মতো দাগ তৈরি করে।',
      careTipsEn:
          'Keep the area clean and dry, avoid sharing towels, and avoid self-medicating with steroid creams.',
      careTipsBn:
          'আক্রান্ত স্থান পরিষ্কার ও শুষ্ক রাখুন, গামছা শেয়ার করবেন না এবং নিজে থেকে স্টেরয়েড মলম লাগাবেন না।',
    ),
    ConditionInfo(
      key: 'Vitiligo',
      nameEn: 'Vitiligo',
      nameBn: 'শ্বেতী রোগ',
      imageAsset: 'assets/images/conditions/vitiligo.jpg',
      summaryEn:
          'A non-contagious autoimmune condition where skin loses pigment cells, resulting in smooth white patches.',
      summaryBn:
          'একটি অ-ছোঁয়াচে অবস্থা যেখানে ত্বকের রঙ তৈরি করা কোষ কমে যাওয়ায় সাদা দাগ দেখা দেয়।',
      careTipsEn:
          'Protect depigmented skin from strong sun and consult a dermatologist or health complex for long-term options.',
      careTipsBn:
          'রোদ থেকে ত্বক সুরক্ষিত রাখুন এবং দীর্ঘমেয়াদী পরামর্শের জন্য চর্মরোগ বিশেষজ্ঞের কাছে যান।',
    ),
  ];

  static ConditionInfo? findByBackendName(String rawName) {
    final normalized = rawName.trim().toLowerCase().replaceAll(' ', '_');
    for (final item in all) {
      if (item.key.toLowerCase() == normalized ||
          item.nameEn.toLowerCase() == rawName.trim().toLowerCase()) {
        return item;
      }
    }
    return null;
  }
}
