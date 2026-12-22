class AppStrings {
  final bool isArabic;

  const AppStrings(this.isArabic);

  String tr(String ar, String en) => isArabic ? ar : en;

  String get appName => tr('أثير', 'Atheer');
  String get appTagline => tr('راديو • تلفزيون • بودكاست', 'Radio • TV • Podcasts');

  // Navigation
  String get navHome => tr('الرئيسية', 'Home');
  String get navRadio => tr('الراديو', 'Radio');
  String get navTv => tr('التلفزيون', 'TV');
  String get navPodcasts => tr('البودكاست', 'Podcasts');
  String get navLibrary => tr('المكتبة', 'Library');

  // Common
  String get live => tr('مباشر', 'LIVE');
  String get add => tr('إضافة', 'Add');
  String get save => tr('حفظ', 'Save');
  String get cancel => tr('إلغاء', 'Cancel');
  String get delete => tr('حذف', 'Delete');
  String get retry => tr('إعادة المحاولة', 'Retry');
  String get search => tr('ابحث عن إذاعة، قناة، أو بودكاست...', 'Search radio, TV, or podcasts...');
  String get searchRadioHint => tr('ابحث في آلاف الإذاعات حول العالم...', 'Search thousands of stations worldwide...');
  String get searchPodcastHint => tr('ابحث عن بودكاست عربي أو عالمي...', 'Search Arabic or global podcasts...');
  String get all => tr('الكل', 'All');
  String get seeAll => tr('عرض الكل', 'See all');
  String get customBadge => tr('مضافة', 'Custom');
  String get buffering => tr('جاري التحميل...', 'Buffering...');
  String get playing => tr('يُعرض الآن', 'Now Playing');
  String get paused => tr('متوقف مؤقتاً', 'Paused');
  String get streamError => tr('تعذر تشغيل البث. تحقق من الرابط أو الإنترنت.', 'Could not play stream. Check the URL or connection.');
  String get loading => tr('جاري التحميل...', 'Loading...');
  String get noResults => tr('لا توجد نتائج مطابقة', 'No matching results');
  String get done => tr('تم', 'Done');
  String get importBtn => tr('استيراد', 'Import');
  String get close => tr('إغلاق', 'Close');

  // Home
  String get goodEvening => tr('أهلاً بك في أثير', 'Welcome to Atheer');
  String get heroSubtitle => tr('إذاعاتك وقنواتك وبودكاستاتك المفضلة في مكان واحد', 'Your favorite radio, TV & podcasts in one place');
  String get quickAdd => tr('إضافة بث', 'Add Stream');
  String get favorites => tr('المفضلة', 'Favorites');
  String get topRadio => tr('إذاعات مصرية وعربية مميزة', 'Top Egyptian & Arab Radio');
  String get liveTv => tr('قنوات تلفزيونية مباشرة', 'Live TV Channels');
  String get trendingPodcasts => tr('بودكاستات مقترحة', 'Featured Podcasts');
  String get recentlyPlayed => tr('استمعت إليها مؤخراً', 'Recently Played');

  // Radio
  String get featuredTab => tr('المميزة', 'Featured');
  String get discoverTab => tr('الدليل العالمي', 'Global Directory');
  String get radioApiError => tr('تعذر الاتصال بدليل الإذاعات العالمي. يتم عرض المحطات المحفوظة.', 'Could not reach Radio Browser directory. Showing saved stations.');
  String get loadMore => tr('تحميل المزيد', 'Load more');

  // Categories
  String categoryLabel(String key) {
    switch (key) {
      case 'all':
        return tr('الكل', 'All');
      case 'quran':
        return tr('قرآن كريم', 'Quran');
      case 'news':
        return tr('أخبار', 'News');
      case 'music':
        return tr('موسيقى', 'Music');
      case 'sports':
        return tr('رياضة', 'Sports');
      case 'talk':
        return tr('منوعات وحوار', 'Talk');
      case 'culture':
        return tr('ثقافة', 'Culture');
      case 'business':
        return tr('أعمال', 'Business');
      case 'tech':
        return tr('تقنية', 'Tech');
      case 'religion':
        return tr('ديني', 'Religion');
      case 'documentary':
        return tr('وثائقي', 'Documentary');
      case 'general':
        return tr('عام', 'General');
      default:
        return key;
    }
  }

  String countryLabel(String code) {
    switch (code.toUpperCase()) {
      case 'ALL':
        return tr('كل الدول', 'All Countries');
      case 'EG':
        return tr('مصر', 'Egypt');
      case 'SA':
        return tr('السعودية', 'Saudi Arabia');
      case 'AE':
        return tr('الإمارات', 'UAE');
      case 'JO':
        return tr('الأردن', 'Jordan');
      case 'MA':
        return tr('المغرب', 'Morocco');
      case 'LB':
        return tr('لبنان', 'Lebanon');
      case 'QA':
        return tr('قطر', 'Qatar');
      case 'GB':
        return tr('بريطانيا', 'UK');
      case 'FR':
        return tr('فرنسا', 'France');
      case 'DE':
        return tr('ألمانيا', 'Germany');
      case 'US':
        return tr('أمريكا', 'USA');
      case 'INT':
        return tr('عالمي', 'International');
      default:
        return code;
    }
  }

  // TV
  String get importM3u => tr('استيراد M3U', 'Import M3U');
  String get addChannel => tr('إضافة قناة', 'Add Channel');
  String get channelList => tr('قنوات أخرى', 'Other Channels');
  String get fullscreen => tr('ملء الشاشة', 'Fullscreen');
  String get exitFullscreen => tr('تصغير', 'Exit Fullscreen');

  // Podcasts
  String get followed => tr('متابَع', 'Following');
  String get follow => tr('متابعة', 'Follow');
  String get episodes => tr('الحلقات', 'Episodes');
  String get noEpisodes => tr('لا توجد حلقات متاحة حالياً', 'No episodes available');
  String get addRss => tr('إضافة RSS', 'Add RSS');
  String get completed => tr('مكتملة', 'Completed');
  String get playbackSpeed => tr('السرعة', 'Speed');
  String get podcastFeedError => tr('تعذر قراءة رابط البودكاست (RSS).', 'Could not load podcast RSS feed.');

  // Sleep timer
  String get sleepTimer => tr('مؤقت النوم', 'Sleep Timer');
  String get off => tr('إيقاف', 'Off');
  String minutes(int m) => tr('$m دقيقة', '$m min');

  // Library & Settings
  String get savedRadio => tr('إذاعات مفضلة', 'Favorite Radio');
  String get savedTv => tr('قنوات مفضلة', 'Favorite TV');
  String get savedPodcasts => tr('بودكاستات متابعة', 'Followed Podcasts');
  String get customItems => tr('المضاف يدوياً', 'Custom Added');
  String get settings => tr('الإعدادات', 'Settings');
  String get language => tr('اللغة', 'Language');
  String get appearance => tr('المظهر', 'Appearance');
  String get darkMode => tr('داكن', 'Dark');
  String get lightMode => tr('فاتح', 'Light');
  String get clearHistory => tr('مسح سجل الاستماع', 'Clear Recent History');
  String get emptyLibrary => tr('لم تضف عناصر هنا بعد', 'Nothing saved here yet');
  String get historyCleared => tr('تم مسح سجل الاستماع', 'History cleared');

  // Add media sheet
  String get addMediaTitle => tr('إضافة محتوى جديد', 'Add New Media');
  String get tabRadio => tr('إذاعة', 'Radio');
  String get tabTv => tr('قناة تلفزيون', 'TV Channel');
  String get tabM3u => tr('قائمة M3U', 'M3U List');
  String get tabPodcast => tr('بودكاست', 'Podcast');
  String get nameLabel => tr('الاسم', 'Name');
  String get streamUrlLabel => tr('رابط البث المباشر (HTTP/HTTPS/M3U8)', 'Stream URL (HTTP/HTTPS/M3U8)');
  String get logoUrlLabel => tr('رابط الشعار (اختياري)', 'Logo URL (optional)');
  String get categoryLabelField => tr('التصنيف', 'Category');
  String get countryLabelField => tr('الدولة', 'Country');
  String get m3uUrlLabel => tr('رابط ملف M3U / M3U8', 'M3U / M3U8 Playlist URL');
  String get m3uTextLabel => tr('أو الصق محتوى M3U هنا مباشرة', 'Or paste M3U text directly');
  String get rssUrlLabel => tr('رابط RSS للبودكاست', 'Podcast RSS Feed URL');
  String get invalidUrl => tr('يرجى إدخال رابط صحيح يبدأ بـ http:// أو https://', 'Please enter a valid URL starting with http:// or https://');
  String get requiredField => tr('هذا الحقل مطلوب', 'This field is required');
  String get addedSuccessfully => tr('تمت الإضافة بنجاح', 'Added successfully');
  String importedCount(int count) => tr('تم استيراد $count قناة بنجاح', 'Imported $count channels successfully');
  String get noM3uEntries => tr('لم يتم العثور على روابط قنوات داخل الملف', 'No channel entries found in playlist');
  String get deleteConfirm => tr('هل تريد حذف هذا العنصر؟', 'Delete this item?');

  // Offline Downloads
  String get downloads => tr('التنزيلات (أوفلاين)', 'Offline Downloads');
  String get download => tr('تحميل', 'Download');
  String get downloaded => tr('محمّلة', 'Downloaded');
  String get downloading => tr('جاري التحميل...', 'Downloading...');
  String get downloadFailed => tr('فشل تحميل الحلقة', 'Episode download failed');
  String get downloadDeleted => tr('تم حذف الحلقة المحمّلة', 'Downloaded episode deleted');
  String get offlineReady => tr('جاهزة للاستماع بدون إنترنت', 'Ready offline');

  // Global Search
  String get globalSearch => tr('بحث شامل', 'Global Search');
  String get searchAllHint => tr('ابحث في كل الإذاعات والقنوات والبودكاست...', 'Search all radio, TV & podcasts...');

  // Backup & Restore
  String get backupRestore => tr('النسخ الاحتياطي والاستعادة', 'Backup & Restore');
  String get exportBackup => tr('تصدير نسخة (نسخ JSON)', 'Export Backup (Copy JSON)');
  String get importBackup => tr('استعادة من نسخة JSON', 'Restore from JSON');
  String get backupCopied => tr('تم نسخ النسخة الاحتياطية إلى الحافظة', 'Backup copied to clipboard');
  String get backupRestored => tr('تمت استعادة البيانات بنجاح', 'Backup restored successfully');
  String get backupInvalid => tr('صيغة النسخة الاحتياطية غير صحيحة', 'Invalid backup JSON format');
  String get pasteBackupHint => tr('الصق نص النسخة الاحتياطية JSON هنا...', 'Paste your JSON backup here...');
}
