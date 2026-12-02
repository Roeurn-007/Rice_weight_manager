const TRANSLATIONS = {
  km: {
    page_title: 'កម្មវិធីគ្រប់គ្រងទម្ងន់ស្រូវ - Web App (PWA) និងទាញយក Android APK',
    brand_name: 'គ្រប់គ្រងទម្ងន់ស្រូវ',
    nav_download_btn: '⬇️ ទាញយក APK',
    sw_update_text: 'មានកំណែទម្រង់ថ្មីសម្រាប់ Web App។',
    sw_update_btn: 'ផ្ទុកឡើងវិញ',
    nav_webapp: 'កម្មវិធី Web',
    nav_apk: 'ទាញយក APK',
    nav_features: 'មុខងារ',
    nav_storage: 'ការរក្សាទុកទិន្នន័យ',
    nav_about: 'អំពីយើង',
    hero_badge: 'ប្រើ Offline ១០០% · SQLite (Android) និង IndexedDB (Web)',
    version_badge: 'កំណែទម្រង់ v1.1.0',
    hero_title: 'កម្មវិធីគ្រប់គ្រងទម្ងន់ស្រូវ (Rice Weight Manager)',
    hero_desc:
      'កម្មវិធីសម្រាប់កត់ត្រាទម្ងន់បាវស្រូវ និងគណនាតម្លៃលក់ សម្រាប់កសិករ អ្នកម៉ៅការច្រូតកាត់ និងរោងម៉ាស៊ីនកិនស្រូវ។ អ្នកអាចជ្រើសរើសប្រើជា Web App (ដំឡើង PWA លើ Android / iPhone) ឬទាញយកឯកសារ Android APK។',
    opt1_tag: 'ជម្រើសទី ១',
    opt1_title: 'ប្រើ Web App (PWA)',
    opt1_desc:
      'បើកកម្មវិធីគ្រប់គ្រងទម្ងន់ស្រូវផ្ទាល់លើ Browser ឬដំឡើងជា App លើអេក្រង់ទូរស័ព្ទ Android និង iPhone។',
    open_webapp_btn: 'បើក Web App ឥឡូវនេះ',
    install_app_btn: 'ដំឡើង App (Install PWA)',
    install_app_done: '✓ បានដំឡើងរួចរាល់',
    opt2_tag: 'ជម្រើសទី ២',
    opt2_title: 'ទាញយក Android APK',
    opt2_desc:
      'សម្រាប់ទូរស័ព្ទ Android៖ ទាញយកឯកសារដំឡើង APK ផ្លូវការ ដើម្បីប្រើជាកម្មវិធី Android ដើមជាមួយ SQLite។',
    download_apk_btn: '⬇️ ទាញយក Android APK',
    all_releases_btn: 'មើលកំណែទម្រង់ទាំងអស់ (GitHub)',
    apk_meta_line: 'កម្មវិធីគ្រប់គ្រងទម្ងន់ស្រូវ · កំណែ v1.1.0 · Android APK',
    qr_label: 'ស្កេនដើម្បីទាញយក APK',
    tab_home: 'អេក្រង់ដើម',
    tab_entry: 'បញ្ចូលទម្ងន់',
    tab_price: 'គណនាតម្លៃ',
    tab_receipt: 'វិក្កយបត្រ',
    tab_settings: 'ការកំណត់',
    features_title: 'មុខងារសំខាន់ៗរបស់កម្មវិធី',
    features_sub: 'រចនាឡើងដើម្បីភាពរហ័ស ងាយស្រួលប្រើនៅវាលស្រែ និងរក្សាទុកទិន្នន័យលើឧបករណ៍ផ្ទាល់។',
    f1_title: 'បញ្ចូលទម្ងន់លឿនឥតទាក់',
    f1_desc: 'មានប៊ូតុង Quick Chips ទម្ងន់ដែលធ្លាប់ប្រើញឹកញាប់ និងគ្មានផ្ទាំងលោតបាំងអេក្រង់។',
    f2_title: 'រៀបចំក្រុម ៥ បាវស្វ័យប្រវត្តិ',
    f2_desc: 'គណនាសរុបរងតាមក្រុម និងសរុបរួមជាគីឡូក្រាម (Kg) និងតោន (T)។',
    f3_title: 'គណនាតម្លៃ រៀល ឬ ដុល្លារ',
    f3_desc: 'កំណត់តម្លៃតាម ១ គីឡូក្រាម ឬ ១ តោន បំប្លែងតម្លៃដោយស្វ័យប្រវត្តិ។',
    f4_title: 'វិក្កយបត្រស្អាត ផ្ញើទៅ Telegram',
    f4_desc: 'ចម្លង ឬផ្ញើវិក្កយបត្រថ្លឹងស្រូវដែលមានបន្ទាត់ស្អាត មិនធ្លាក់បន្ទាត់។',
    f5_title: 'ប្រើ Offline បាន',
    f5_desc: 'Android ប្រើ SQLite ក្នុងម៉ាស៊ីន និង Web App ប្រើ IndexedDB + Service Worker សម្រាប់ប្រើ Offline បន្ទាប់ពី Cache រួច។',
    f6_title: 'ភាសាខ្មែរ-អង់គ្លេស និងពន្លឺ/ងងឹត',
    f6_desc: 'ប្តូរភាសា និងពន្លឺ/ងងឹតបានភ្លាមៗ សមស្របទាំងពេលថ្ងៃ និងពេលយប់។',
    pwa_section_title: 'ដំឡើង Web App (PWA) លើ Android និង iPhone',
    pwa_section_desc:
      'ការដំឡើង PWA នឹងបន្ថែមកម្មវិធីគ្រប់គ្រងទម្ងន់ស្រូវពិតប្រាកដ (មិនមែនទំព័រណែនាំនេះទេ) ទៅលើអេក្រង់ដើមរបស់អ្នក ក្នុងទម្រង់ Standalone ដូច App ដើម។',
    pwa_android_step:
      'Android (Chrome / Edge): ចុចប៊ូតុង "ដំឡើង App (Install PWA)" ខាងលើ ឬបើក Web App រួចចុច Install app។',
    pwa_ios_step:
      'iPhone / iPad (Safari): ចុច "បើក Web App ឥឡូវនេះ" ក្នុង Safari -> ចុចប៊ូតុង Share -> ជ្រើស "Add to Home Screen"។',
    pwa_other_step:
      'Browser ផ្សេងទៀត: អ្នកនៅតែអាចចុច "បើក Web App ឥឡូវនេះ" ដើម្បីប្រើកម្មវិធីផ្ទាល់ក្នុង Browser បាន។',
    apk_section_title: 'ទាញយក Android APK (v1.1.0)',
    apk_section_desc:
      'កម្មវិធី Android APK ផ្លូវការសម្រាប់ Rice Weight Manager កំណែ v1.1.0 ដំណើរការ Offline ១០០% ជាមួយ SQLite។',
    apk_step1: 'ចុចទាញយកឯកសារ APK។',
    apk_step2: 'បើកឯកសារ APK ដែលបានទាញយក។',
    apk_step3: 'ធ្វើតាមការណែនាំដំឡើងរបស់ Android (បើកអនុញ្ញាតការដំឡើងប្រសិនបើសួរ)។',
    apk_step4: 'បើកកម្មវិធីគ្រប់គ្រងទម្ងន់ស្រូវ ដើម្បីចាប់ផ្តើមប្រើប្រាស់។',
    storage_title: 'ភាពខុសគ្នានៃការរក្សាទុកទិន្នន័យ (Android និង Web PWA)',
    storage_sub: 'ទិន្នន័យការច្រូតកាត់ទាំងអស់រក្សាទុកនៅលើឧបករណ៍នីមួយៗផ្ទាល់។',
    storage_android_title: 'Android APK (SQLite Database)',
    storage_android_desc:
      'ប្រើ SQLite ផ្ទាល់ក្នុងទូរស័ព្ទ Android។ ទិន្នន័យនៅគង់វង្សរហូត ទោះបីបិទបើកទូរស័ព្ទ ឬគ្មានអ៊ីនធឺណិតជារៀងរហូត។',
    storage_web_title: 'Web App / PWA (IndexedDB និង Service Worker)',
    storage_web_desc:
      'ប្រើ IndexedDB ក្នុង Browser ដើម្បីរក្សាទុកការច្រូតកាត់ និងទម្ងន់បាវ ទោះ Refresh Browser ក៏មិនបាត់បង់ដែរ។ ទិន្នន័យនៅលើឧបករណ៍ផ្សេងគ្នាមិន Sync ដោយស្វ័យប្រវត្តិទេ ហើយការលុប Browser site data នឹងលុបទិន្នន័យ Web ផងដែរ។',
    footer_github: 'កូដគម្រោង GitHub',
    developed_by: 'អភិវឌ្ឍដោយ',
    footer_about: 'អំពីយើង',
    footer_privacy: 'គោលការណ៍ឯកជនភាព',
    footer_terms: 'លក្ខខណ្ឌប្រើប្រាស់',
    footer_contact: 'ទំនាក់ទំនង',
    theme_dark_btn: '🌙 ងងឹត',
    theme_light_btn: '☀️ ភ្លឺ',
    pwa_status_ready: 'Browser នេះគាំទ្រការដំឡើង PWA។ ចុច "ដំឡើង App (Install PWA)" ដើម្បីដំឡើងកម្មវិធី។',
    pwa_status_installed: 'កម្មវិធីគ្រប់គ្រងទម្ងន់ស្រូវ ត្រូវបានដំឡើងរួចហើយលើឧបករណ៍នេះ។',
    pwa_status_dismissed: 'ការដំឡើងត្រូវបានបោះបង់។ អ្នកអាចចុច "ដំឡើង App" ម្តងទៀត ឬបើក Web App ផ្ទាល់។',
    pwa_status_ios:
      'សម្រាប់ iPhone / iPad៖ ១) ចុច "បើក Web App ឥឡូវនេះ" ក្នុង Safari ២) ចុចប៊ូតុង Share ៣) ជ្រើស "Add to Home Screen"។',
    pwa_status_unsupported:
      'Browser នេះមិនផ្តល់ Native Install Prompt ទេ។ សូមប្រើ Chrome/Edge លើ Android/Desktop ឬ Safari លើ iPhone ឬចុច "បើក Web App ឥឡូវនេះ"។',
    offline_ready_yes: '✓ ឯកសារ Offline Cache រួចរាល់សម្រាប់កម្មវិធី Web App។',
    offline_ready_no: 'សូមបើក Web App យ៉ាងតិច ១ ដងពេលមានអ៊ីនធឺណិត ដើម្បី Cache សម្រាប់ប្រើ Offline។',
  },
  en: {
    page_title: 'Rice Weight Manager - Web App (PWA) & Android APK Download',
    brand_name: 'Rice Weight Manager',
    nav_download_btn: '⬇️ Download APK',
    sw_update_text: 'A new version of the Web App is ready.',
    sw_update_btn: 'Reload',
    nav_webapp: 'Web App (PWA)',
    nav_apk: 'Android APK',
    nav_features: 'Features',
    nav_storage: 'Offline Storage',
    nav_about: 'About',
    hero_badge: 'Offline Capable · SQLite (Android) & IndexedDB (Web)',
    version_badge: 'Version v1.1.0',
    hero_title: 'Rice Weight Manager',
    hero_desc:
      'An application for recording and managing rice harvest weights. Choose between using the Rice Weight Manager Web App (installable PWA on Android & iPhone) or downloading the official Android APK.',
    opt1_tag: 'Option 1 · Web App',
    opt1_title: 'Use Web App (PWA)',
    opt1_desc:
      'Launch the real Rice Weight Manager web application directly in your browser or install it to your home screen on Android & iPhone.',
    open_webapp_btn: 'Open Web App',
    install_app_btn: 'Install App',
    install_app_done: '✓ App Installed',
    opt2_tag: 'Option 2 · Native Android',
    opt2_title: 'Download Android APK',
    opt2_desc:
      'For Android phones: download the official Rice Weight Manager APK (v1.1.0) with native SQLite offline storage.',
    download_apk_btn: '⬇️ Download Android APK',
    all_releases_btn: 'View All Versions (GitHub Releases)',
    apk_meta_line: 'Rice Weight Manager · v1.1.0 · Android APK',
    qr_label: 'Scan to download APK',
    tab_home: 'Dashboard',
    tab_entry: 'Weight Entry',
    tab_price: 'Pricing',
    tab_receipt: 'Receipt',
    tab_settings: 'Settings',
    features_title: 'Main Features',
    features_sub: 'Built for fast field weighing and reliable local record keeping.',
    f1_title: 'High-Speed Sack Entry',
    f1_desc: 'Quick-weight chips remember frequent sack weights with zero blocking popups.',
    f2_title: 'Standard 5-Sack Grouping',
    f2_desc: 'Automatically groups every 5 sacks with instant group subtotals in kg and metric tons.',
    f3_title: 'KHR & USD Price Calculator',
    f3_desc: 'Enter selling prices per kg or per 1,000 kg metric ton with instant conversion.',
    f4_title: 'Telegram-Ready Receipts',
    f4_desc: 'Copy or share clean, aligned weighing receipts to Telegram, WhatsApp, or SMS.',
    f5_title: 'Offline Capable Storage',
    f5_desc: 'Uses local SQLite on Android and browser IndexedDB + Service Worker caching on the Web App.',
    f6_title: 'Khmer & English + Dark Mode',
    f6_desc: 'One-tap language switch and Light/Dark themes for day or night weighing.',
    pwa_section_title: 'Install Rice Weight Manager as a Web App (PWA)',
    pwa_section_desc:
      'Installing the PWA adds the actual Rice Weight Manager web application (at /app/, not this landing page) to your home screen in standalone mode.',
    pwa_android_step:
      'Android (Chrome / Edge): Click "Install App" above, or open the Web App and choose Install app.',
    pwa_ios_step:
      'iPhone / iPad (Safari): Tap "Open Web App" in Safari -> tap Share -> select "Add to Home Screen".',
    pwa_other_step:
      'Other Browsers: You can still click "Open Web App" to use the full application directly in your browser.',
    apk_section_title: 'Download Android APK (v1.1.0)',
    apk_section_desc:
      'Official Android APK release for Rice Weight Manager v1.1.0 with 100% offline SQLite storage.',
    apk_step1: 'Download the APK.',
    apk_step2: 'Open the downloaded file.',
    apk_step3: "Follow Android's installation instructions.",
    apk_step4: 'Open Rice Weight Manager.',
    storage_title: 'Android Storage vs. Web Storage',
    storage_sub: 'Records stay private on each device and do not automatically synchronize across devices.',
    storage_android_title: 'Android APK (SQLite)',
    storage_android_desc:
      'Uses native SQLite (sqflite) inside the Android app. Harvests and sack weights remain stored offline on your phone.',
    storage_web_title: 'Web App / PWA (IndexedDB + Service Worker)',
    storage_web_desc:
      'Uses browser IndexedDB so harvests, 5-sack groups, prices, and settings survive page refreshes and work offline once cached. Records stored on one browser/device will not sync automatically to another device, and clearing browser site data removes local web records.',
    footer_github: 'GitHub Repository',
    developed_by: 'Developed by',
    footer_about: 'About',
    footer_privacy: 'Privacy Policy',
    footer_terms: 'Terms of Use',
    footer_contact: 'Contact',
    theme_dark_btn: '🌙 Dark',
    theme_light_btn: '☀️ Light',
    pwa_status_ready: 'Install prompt is ready. Click "Install App" to install Rice Weight Manager.',
    pwa_status_installed: 'Rice Weight Manager is already installed on this device.',
    pwa_status_dismissed: 'Install prompt dismissed. You can click "Install App" again or tap "Open Web App".',
    pwa_status_ios:
      'On iPhone / iPad: 1) Tap "Open Web App" in Safari 2) Tap the Share icon 3) Select "Add to Home Screen".',
    pwa_status_unsupported:
      'This browser does not expose a native install prompt right now. Use Chrome or Edge on Android/Desktop, Safari on iPhone/iPad, or click "Open Web App" directly.',
    offline_ready_yes: '✓ Offline app shell verified in CacheStorage for Rice Weight Manager.',
    offline_ready_no: 'Open the Web App once while online to cache all runtime files for offline use.',
  },
};

const SCREENSHOTS = [
  'assets/screenshots/01_home_screen.png',
  'assets/screenshots/02_weight_entry.png',
  'assets/screenshots/03_harvest_detail_pricing.png',
  'assets/screenshots/04_receipt_preview.png',
  'assets/screenshots/05_settings_drawer.png',
];

const OFFICIAL_APK_URL =
  'https://github.com/Roeurn-007/Rice_weight_manager/releases/download/v1.1.0/rice-weight-manager.apk';

let currentLang = localStorage.getItem('rwm_lang') || 'km';
let currentTheme = localStorage.getItem('rwm_theme') || 'light';
let deferredInstallPrompt = null;
let waitingServiceWorker = null;
let isStandaloneInstalled = false;
let isOfflineCached = false;

function t(key) {
  const dict = TRANSLATIONS[currentLang] || TRANSLATIONS.km;
  return dict[key] || key;
}

function isIosDevice() {
  const ua = navigator.userAgent || '';
  const isClassicIos = /iPhone|iPad|iPod/i.test(ua);
  const isIpadOs = navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1;
  return isClassicIos || isIpadOs;
}

function checkStandaloneMode() {
  return (
    window.matchMedia('(display-mode: standalone)').matches ||
    window.navigator.standalone === true
  );
}

function updatePwaUi(overrideStatusKey = null) {
  const installBtns = [
    document.getElementById('installAppBtn'),
    document.getElementById('installAppBtnSecondary'),
  ].filter(Boolean);
  const statusBox = document.getElementById('pwaStatusBox');
  const offlineEl = document.getElementById('offlineStatusText');

  isStandaloneInstalled = isStandaloneInstalled || checkStandaloneMode();

  if (isStandaloneInstalled) {
    installBtns.forEach((btn) => {
      btn.textContent = t('install_app_done');
      btn.disabled = true;
    });
    if (statusBox) {
      statusBox.textContent = t('pwa_status_installed');
      statusBox.className = 'status-box';
    }
  } else if (isIosDevice()) {
    installBtns.forEach((btn) => {
      btn.hidden = true;
    });
    if (statusBox) {
      statusBox.textContent = t('pwa_status_ios');
      statusBox.className = 'status-box info';
    }
  } else if (deferredInstallPrompt) {
    installBtns.forEach((btn) => {
      btn.hidden = false;
      btn.disabled = false;
      btn.textContent = t('install_app_btn');
    });
    if (statusBox) {
      statusBox.textContent = t(overrideStatusKey || 'pwa_status_ready');
      statusBox.className = 'status-box';
    }
  } else {
    installBtns.forEach((btn) => {
      btn.hidden = false;
      btn.disabled = false;
      btn.textContent = t('install_app_btn');
    });
    if (statusBox) {
      statusBox.textContent = t(overrideStatusKey || 'pwa_status_unsupported');
      statusBox.className = 'status-box';
    }
  }

  if (offlineEl) {
    offlineEl.textContent = isOfflineCached ? t('offline_ready_yes') : t('offline_ready_no');
  }
}

function applyLanguage(lang) {
  currentLang = lang;
  localStorage.setItem('rwm_lang', lang);
  document.documentElement.lang = lang;
  const dict = TRANSLATIONS[lang] || TRANSLATIONS.km;
  if (dict.page_title) document.title = dict.page_title;
  document.querySelectorAll('[data-i18n]').forEach((el) => {
    const key = el.getAttribute('data-i18n');
    if (dict[key]) el.textContent = dict[key];
  });
  const langBtn = document.getElementById('langToggle');
  if (langBtn) langBtn.textContent = lang === 'km' ? '🇰🇭 ខ្មែរ / EN' : '🇬🇧 EN / ខ្មែរ';
  applyTheme(currentTheme);
  updatePwaUi();
}

function applyTheme(theme) {
  currentTheme = theme;
  localStorage.setItem('rwm_theme', theme);
  document.documentElement.setAttribute('data-theme', theme);
  const themeBtn = document.getElementById('themeToggle');
  if (themeBtn) themeBtn.textContent = theme === 'dark' ? t('theme_light_btn') : t('theme_dark_btn');
}

async function handleInstallClick() {
  if (isIosDevice()) {
    updatePwaUi('pwa_status_ios');
    return;
  }
  if (!deferredInstallPrompt) {
    updatePwaUi('pwa_status_unsupported');
    return;
  }
  deferredInstallPrompt.prompt();
  const choice = await deferredInstallPrompt.userChoice;
  deferredInstallPrompt = null;
  if (choice && choice.outcome === 'accepted') {
    isStandaloneInstalled = true;
    updatePwaUi('pwa_status_installed');
  } else {
    updatePwaUi('pwa_status_dismissed');
  }
}

function setupServiceWorker() {
  if (!('serviceWorker' in navigator)) return;

  navigator.serviceWorker.addEventListener('message', (event) => {
    const data = event.data || {};
    if (data.type === 'OFFLINE_STATUS') {
      isOfflineCached = Boolean(data.landingCached && data.appShellCached && data.canvasKitCached);
      updatePwaUi();
    } else if (data.type === 'SW_ACTIVATED') {
      navigator.serviceWorker.controller?.postMessage({ type: 'CHECK_OFFLINE_READY' });
    }
  });

  navigator.serviceWorker.addEventListener('controllerchange', () => {
    navigator.serviceWorker.controller?.postMessage({ type: 'CHECK_OFFLINE_READY' });
  });

  navigator.serviceWorker
    .register('./sw.js', { scope: './' })
    .then((reg) => {
      if (reg.waiting) {
        waitingServiceWorker = reg.waiting;
        document.getElementById('swUpdateBar')?.classList.add('visible');
      }

      reg.addEventListener('updatefound', () => {
        const newWorker = reg.installing;
        if (!newWorker) return;
        newWorker.addEventListener('statechange', () => {
          if (newWorker.state === 'installed' && navigator.serviceWorker.controller) {
            waitingServiceWorker = newWorker;
            document.getElementById('swUpdateBar')?.classList.add('visible');
          }
        });
      });

      if (navigator.serviceWorker.controller) {
        navigator.serviceWorker.controller.postMessage({ type: 'CHECK_OFFLINE_READY' });
      }
    })
    .catch(() => {
      // Service worker unavailable (e.g. insecure origin or blocked).
    });

  const swUpdateBtn = document.getElementById('swUpdateBtn');
  if (swUpdateBtn) {
    swUpdateBtn.addEventListener('click', () => {
      if (waitingServiceWorker) {
        waitingServiceWorker.postMessage({ type: 'SKIP_WAITING' });
        window.location.reload();
      }
    });
  }
}

function setupControls() {
  applyLanguage(currentLang);
  applyTheme(currentTheme);

  document.getElementById('langToggle')?.addEventListener('click', () => {
    applyLanguage(currentLang === 'km' ? 'en' : 'km');
  });

  document.getElementById('themeToggle')?.addEventListener('click', () => {
    applyTheme(currentTheme === 'dark' ? 'light' : 'dark');
  });

  document.getElementById('installAppBtn')?.addEventListener('click', handleInstallClick);
  document.getElementById('installAppBtnSecondary')?.addEventListener('click', handleInstallClick);

  const previewImg = document.getElementById('phoneScreenshot');
  const tabs = document.querySelectorAll('.screen-tab');
  tabs.forEach((tab) => {
    tab.addEventListener('click', () => {
      const idx = Number(tab.getAttribute('data-screen')) || 0;
      tabs.forEach((t) => t.classList.remove('active'));
      tab.classList.add('active');
      if (previewImg && SCREENSHOTS[idx]) {
        previewImg.src = SCREENSHOTS[idx];
      }
    });
  });

  const qrImg = document.getElementById('qrImage');
  if (qrImg) {
    qrImg.src = `https://api.qrserver.com/v1/create-qr-code/?size=160x160&data=${encodeURIComponent(
      OFFICIAL_APK_URL
    )}`;
  }

  window.addEventListener('beforeinstallprompt', (e) => {
    e.preventDefault();
    deferredInstallPrompt = e;
    updatePwaUi('pwa_status_ready');
  });

  window.addEventListener('appinstalled', () => {
    deferredInstallPrompt = null;
    isStandaloneInstalled = true;
    updatePwaUi('pwa_status_installed');
  });

  updatePwaUi();
}

document.addEventListener('DOMContentLoaded', () => {
  setupControls();
  setupServiceWorker();
});
