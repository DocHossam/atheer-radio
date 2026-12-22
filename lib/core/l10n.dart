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
  String get noResultsHint => tr('جرّب تغيير كلمات البحث أو إزالة الفلاتر', 'Try changing your search or clearing filters');
  String get clearFilters => tr('مسح الفلاتر', 'Clear filters');
  String get exploreByCategory => tr('تصفّح حسب التصنيف', 'Browse by Category');
  String stationsCount(int count) => tr('$count إذاعة', '$count stations');
  String channelsCount(int count) => tr('$count قناة', '$count channels');
  String showsCount(int count) => tr('$count بودكاست', '$count shows');
  String get liveNowBadge => tr('بث مباشر الآن', 'LIVE NOW');
  String get quickPlay => tr('استمع الآن', 'Listen Now');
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
      case 'drama':
        return tr('دراما ومسرح', 'Drama & Theatre');
      case 'films':
        return tr('أفلام وسينما', 'Classic Films');
      case 'audio_tv':
        return tr('تلفزيون مسموع', 'Audio TV');
      case 'tarab':
        return tr('طرب وزمن جميل', 'Tarab & Classics');
      case 'news':
        return tr('أخبار', 'News');
      case 'music':
        return tr('موسيقى', 'Music');
      case 'sports':
        return tr('رياضة', 'Sports');
      case 'kids':
        return tr('أطفال', 'Kids');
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

  String languageLabel(String code) {
    switch (code.toLowerCase()) {
      case 'ar':
      case 'arabic':
        return tr('عربي', 'AR');
      case 'en':
      case 'english':
        return tr('إنجليزي', 'EN');
      case 'fr':
      case 'french':
        return tr('فرنسي', 'FR');
      case 'de':
      case 'german':
        return tr('ألماني', 'DE');
      case 'es':
      case 'spanish':
        return tr('إسباني', 'ES');
      case 'tr':
      case 'turkish':
        return tr('تركي', 'TR');
      case 'it':
      case 'italian':
        return tr('إيطالي', 'IT');
      case 'ru':
      case 'russian':
        return tr('روسي', 'RU');
      default:
        return code.isEmpty ? '' : code.toUpperCase();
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
      case 'KW':
        return tr('الكويت', 'Kuwait');
      case 'BH':
        return tr('البحرين', 'Bahrain');
      case 'OM':
        return tr('عُمان', 'Oman');
      case 'TN':
        return tr('تونس', 'Tunisia');
      case 'DZ':
        return tr('الجزائر', 'Algeria');
      case 'IQ':
        return tr('العراق', 'Iraq');
      case 'PS':
        return tr('فلسطين', 'Palestine');
      case 'SY':
        return tr('سوريا', 'Syria');
      case 'SD':
        return tr('السودان', 'Sudan');
      case 'LY':
        return tr('ليبيا', 'Libya');
      case 'YE':
        return tr('اليمن', 'Yemen');
      case 'GB':
        return tr('بريطانيا', 'UK');
      case 'FR':
        return tr('فرنسا', 'France');
      case 'DE':
        return tr('ألمانيا', 'Germany');
      case 'US':
        return tr('أمريكا', 'USA');
      case 'CA':
        return tr('كندا', 'Canada');
      case 'ES':
        return tr('إسبانيا', 'Spain');
      case 'IT':
        return tr('إيطاليا', 'Italy');
      case 'TR':
        return tr('تركيا', 'Turkey');
      case 'NL':
        return tr('هولندا', 'Netherlands');
      case 'CH':
        return tr('سويسرا', 'Switzerland');
      case 'RU':
        return tr('روسيا', 'Russia');
      case 'AU':
        return tr('أستراليا', 'Australia');
      case 'BE':
        return tr('بلجيكا', 'Belgium');
      case 'HR':
        return tr('كرواتيا', 'Croatia');
      case 'NO':
        return tr('النرويج', 'Norway');
      case 'PL':
        return tr('بولندا', 'Poland');
      case 'SE':
        return tr('السويد', 'Sweden');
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
  String get exportBackup => tr('مشاركة نسخة احتياطية (JSON)', 'Share Backup (JSON)');
  String get copyBackupJson => tr('نسخ JSON إلى الحافظة', 'Copy JSON to Clipboard');
  String get backupShareSubject => tr('نسخة احتياطية - أثير راديو', 'Atheer Radio Backup');
  String get backupShareFailed => tr('تعذر مشاركة النسخة الاحتياطية', 'Could not share backup');
  String get importBackup => tr('استعادة من نسخة JSON', 'Restore from JSON');
  String get backupCopied => tr('تم نسخ النسخة الاحتياطية إلى الحافظة', 'Backup copied to clipboard');
  String get backupRestored => tr('تمت استعادة البيانات بنجاح', 'Backup restored successfully');
  String get backupInvalid => tr('صيغة النسخة الاحتياطية غير صحيحة', 'Invalid backup JSON format');
  String get pasteBackupHint => tr('الصق نص النسخة الاحتياطية JSON هنا...', 'Paste your JSON backup here...');

  // Alarm Clock
  String get alarmClock => tr('منبّه الراديو', 'Radio Alarm');
  String get alarmSubtitle => tr('شغّل إذاعتك المفضلة تلقائياً في وقت محدد', 'Auto-play a chosen station at a set time');
  String get addAlarm => tr('إضافة منبّه', 'Add Alarm');
  String get editAlarm => tr('تعديل المنبّه', 'Edit Alarm');
  String get noAlarms => tr('لا توجد منبّهات محفوظة بعد', 'No alarms set yet');
  String get noAlarmsHint => tr('أضف منبّهاً للاستيقاظ على إذاعتك المفضلة', 'Add an alarm to wake up to your favorite station');
  String get alarmTime => tr('وقت المنبّه', 'Alarm Time');
  String get selectStation => tr('اختر الإذاعة', 'Select Station');
  String get chooseStationHint => tr('اختر إذاعة من المفضلة أو المميزة', 'Pick a station from favorites or featured');
  String get repeatDaily => tr('تكرار يومياً', 'Repeat Daily');
  String get oneTime => tr('مرة واحدة', 'One time');
  String get daily => tr('يومياً', 'Daily');
  String get alarmEnabled => tr('المنبّه مفعّل', 'Alarm enabled');
  String get alarmDisabled => tr('المنبّه متوقف', 'Alarm disabled');
  String get alarmDeleted => tr('تم حذف المنبّه', 'Alarm deleted');
  String get alarmSaved => tr('تم حفظ المنبّه', 'Alarm saved');
  String get alarmNotifTitle => tr('منبّه أثير راديو', 'Atheer Radio Alarm');
  String alarmNotifBody(String stationName) =>
      tr('حان وقت الاستماع إلى $stationName', 'Time to listen to $stationName');
  String alarmNextIn(String remaining) => tr('التالي خلال $remaining', 'Next in $remaining');
  String get alarmExactPermissionNote => tr(
        'قد يلزم السماح بالإشعارات والتنبيهات الدقيقة من إعدادات أندرويد.',
        'Allow notifications & exact alarms in Android settings for best accuracy.',
      );
  String get alarmFavoriteStations => tr('من المفضلة', 'Favorites');
  String get alarmFeaturedStations => tr('إذاعات مميزة ومضافة', 'Featured & Custom');
  String get alarmStationRequired => tr('يرجى اختيار إذاعة للمنبّه', 'Please select a station for the alarm');
  String get alarmRinging => tr('تم تشغيل منبّه الراديو', 'Radio alarm started');

  // Live Radio Recording
  String get record => tr('تسجيل', 'Record');
  String get stopRecording => tr('إيقاف التسجيل', 'Stop Rec');
  String get recording => tr('جاري التسجيل...', 'Recording...');
  String get recordings => tr('التسجيلات المحفوظة', 'Saved Recordings');
  String get recordingsShort => tr('التسجيلات', 'Recordings');
  String get noRecordings => tr('لا توجد تسجيلات بعد', 'No recordings yet');
  String get recordingSaved => tr('تم حفظ التسجيل في المكتبة', 'Recording saved to Library');
  String get recordingFailed => tr('تعذر تسجيل البث المباشر', 'Could not record live stream');
  String get recordingDeleted => tr('تم حذف التسجيل', 'Recording deleted');
  String get recordingStopFirst => tr('أوقف التسجيل الحالي أولاً', 'Stop the active recording first');
  String recordingOf(String stationName) => tr('تسجيل: $stationName', 'Rec: $stationName');
  String get localRecording => tr('تسجيل محلي', 'Local Recording');

  // Live Data Usage Meter
  String get dataUsage => tr('استهلاك البيانات', 'Data Usage');
  String get dataUsageSession => tr('الجلسة', 'Session');
  String get dataUsageStation => tr('هذه المحطة', 'This stream');
  String get dataUsageBitrate => tr('الجودة', 'Bitrate');
  String get dataUsagePerHour => tr('متوقع/ساعة', 'Est./hour');
  String get dataUsageToday => tr('اليوم', 'Today');
  String get dataUsageTotal => tr('الإجمالي', 'Total');
  String get dataUsageEstimated => tr('تقديري', 'Est.');
  String get dataUsageEstimatedNote => tr(
        'الاستهلاك تقديري بناءً على معدل البت ووقت التشغيل الفعلي.',
        'Usage is estimated from bitrate and active playing time.',
      );
  String get dataUsageIcyNote => tr(
        'معدل البت مباشر من البث (ICY)، وحجم البيانات تقديري.',
        'Bitrate is live from stream (ICY); MB consumed is estimated.',
      );
  String get dataUsageOffline => tr('تشغيل محلي • 0 بيانات', 'Offline playback • 0 data');
  String get dataUsageResetStation => tr('تصفير المحطة', 'Reset stream');
  String get dataUsageResetAll => tr('تصفير الإحصائيات', 'Reset stats');
  String get dataUsageResetConfirm => tr(
        'هل تريد تصفير إحصائيات استهلاك البيانات اليومية والإجمالية؟',
        'Reset daily and total data-usage stats?',
      );
  String get dataUsageResetDone => tr('تم تصفير عداد البيانات', 'Data usage reset');
  String get reset => tr('تصفير', 'Reset');
  String get kbpsUnit => 'kbps';

  // Splash
  String get splashLoading => tr('جاري تجهيز البث...', 'Preparing your broadcast...');
}
