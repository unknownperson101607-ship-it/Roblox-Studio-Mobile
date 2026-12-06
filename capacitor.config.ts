import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'com.ace.robloxstudiomobile',
  appName: 'Roblox Studio Mobile',
  webDir: 'www',
  // The Studio Mobile web app (built separately as a Muse artifact) is
  // exported and copied into www/ before `npx cap sync android`.
  server: {
    // Keep everything local/offline-first. No live URL fallback:
    // the app must work without a server.
    androidScheme: 'https',
  },
  android: {
    // Allow mixed content only if the web app ever loads http assets.
    // Keep false by default.
    allowMixedContent: false,
  },
  plugins: {
    SplashScreen: {
      launchShowDuration: 1500,
      backgroundColor: '#0f1115',
      showSpinner: false,
    },
  },
};

export default config;
