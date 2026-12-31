class AppStrings {
  AppStrings(this.locale);
  final String locale;
  bool get isBn => locale == 'bn';

  String get appName => isBn ? 'আপন বাজার' : 'AponBazar';
  String get home => isBn ? 'হোম' : 'Home';
  String get search => isBn ? 'খুঁজুন' : 'Search';
  String get postAd => isBn ? 'বিজ্ঞাপন দিন' : 'Post Ad';
  String get saved => isBn ? 'পছন্দ' : 'Saved';
  String get profile => isBn ? 'প্রোফাইল' : 'Profile';

  String get searchHint => isBn
      ? 'মোবাইল, ল্যাপটপ, গাড়ি অথবা যেকোনো পণ্য খুঁজুন...'
      : 'Search phones, laptops, cars or anything...';
  String get hybridAi => isBn ? 'হাইব্রিড AI' : 'Hybrid AI';
  String get semantic => isBn ? 'সিমান্টিক' : 'Semantic';
  String get keyword => isBn ? 'কীওয়ার্ড' : 'Keyword';
  String get searchByImage => isBn ? 'ছবি দিয়ে খুঁজুন' : 'Search by image';
  String get camera => isBn ? 'ক্যামেরা' : 'Camera';
  String get gallery => isBn ? 'গ্যালারি' : 'Gallery';
  String get clearImageSearch => isBn ? 'ছবি সার্চ ক্লিয়ার' : 'Clear image search';
  String get imageSearchFailed => isBn
      ? 'ছবি দিয়ে সার্চ করা যায়নি। JPEG, PNG বা WebP ছবি দিন।'
      : 'Image search failed. Please choose a valid image.';
  String get similarAds => isBn ? 'অনুরূপ বিজ্ঞাপন' : 'Similar Ads';
  String get recommended => isBn ? 'আপনার জন্য রেকমেন্ডেড' : 'Recommended for you';
  String get stores => isBn ? 'বিজনেস স্টোর' : 'Business Stores';
  String get verifiedOnly => isBn ? 'ভেরিফায়েড' : 'Verified';
  String get follow => isBn ? 'ফলো করুন' : 'Follow';
  String get following => isBn ? 'ফলো করছেন' : 'Following';
  String get sendInquiry => isBn ? 'ইনকোয়ারি পাঠান' : 'Send Inquiry';
  String get catalog => isBn ? 'পণ্যসমূহ' : 'Catalog';
  String get branches => isBn ? 'শাখা' : 'Branches';
  String get reviews => isBn ? 'রিভিউ' : 'Reviews';
  String get noStores => isBn ? 'কোনো স্টোর পাওয়া যায়নি' : 'No stores found';
  String get categories => isBn ? 'ক্যাটাগরি' : 'Categories';
  String get latestAds => isBn ? 'সর্বশেষ বিজ্ঞাপন' : 'Latest Ads';
  String get allAds => isBn ? 'সব বিজ্ঞাপন' : 'All Ads';
  String get noAds => isBn ? 'কোনো বিজ্ঞাপন পাওয়া যায়নি' : 'No advertisements found';
  String get retry => isBn ? 'আবার চেষ্টা করুন' : 'Retry';
  String get loading => isBn ? 'লোড হচ্ছে...' : 'Loading...';

  String get login => isBn ? 'লগইন' : 'Log in';
  String get register => isBn ? 'নিবন্ধন' : 'Register';
  String get logout => isBn ? 'লগআউট' : 'Log out';
  String get emailOrPhone => isBn ? 'ইমেইল বা মোবাইল নম্বর' : 'Email or Mobile Number';
  String get fullName => isBn ? 'পুরো নাম' : 'Full Name';
  String get email => isBn ? 'ইমেইল (ঐচ্ছিক)' : 'Email (optional)';
  String get phone => isBn ? 'মোবাইল নম্বর (বাংলাদেশ)' : 'Mobile Number (BD)';
  String get password => isBn ? 'পাসওয়ার্ড' : 'Password';
  String get sendOtp => isBn ? 'OTP পাঠান' : 'Send OTP';
  String get verifyOtp => isBn ? 'যাচাই ও লগইন' : 'Verify & Log in';
  String get passwordTab => isBn ? 'পাসওয়ার্ড' : 'Password';
  String get otpTab => isBn ? 'ফোন OTP' : 'Phone OTP';

  String get contactForPrice => isBn ? 'দাম জানতে যোগাযোগ' : 'Contact for price';
  String get negotiable => isBn ? 'আলোচনা সাপেক্ষে' : 'Negotiable';
  String get callSeller => isBn ? 'ফোন নম্বর দেখুন' : 'Show Phone Number';
  String get phoneHidden => isBn ? 'নম্বর গোপন রাখা হয়েছে' : 'Phone hidden by seller';
  String get reportAd => isBn ? 'রিপোর্ট করুন' : 'Report Ad';
  String get description => isBn ? 'বিস্তারিত বিবরণ' : 'Description';
  String get specs => isBn ? 'বৈশিষ্ট্য' : 'Specifications';
  String get safetyTip => isBn
      ? 'পণ্য সরাসরি দেখে যাচাই না করে অগ্রিম টাকা পাঠাবেন না।'
      : 'Never send advance payment before inspecting the item in person.';

  String get myAds => isBn ? 'আমার বিজ্ঞাপন' : 'My Ads';
  String get favorites => isBn ? 'পছন্দের তালিকা' : 'Saved Ads';
  String get settings => isBn ? 'সেটিংস' : 'Settings';
  String get language => isBn ? 'ভাষা' : 'Language';
  String get darkMode => isBn ? 'ডার্ক মোড' : 'Dark Mode';
  String get saveDraft => isBn ? 'খসড়া সংরক্ষণ' : 'Save Draft';
  String get publishNow => isBn ? 'প্রকাশ করুন' : 'Publish Now';
  String get addPhoto => isBn ? 'ছবি যোগ করুন' : 'Add Photo';
  String get loginRequired => isBn ? 'এই কাজের জন্য লগইন করুন' : 'Please log in to continue';
  String get deleteAccount => isBn ? 'অ্যাকাউন্ট মুছে ফেলুন' : 'Delete Account';
  String get logoutAll => isBn ? 'সব ডিভাইস থেকে লগআউট' : 'Log out all devices';
}
