const { defineConfig } = require('@meteorjs/capacitor');

module.exports = defineConfig(() => {
  const brand = process.env.APP_BRAND || 'classic';
  if (!['classic', 'orbit'].includes(brand)) {
    throw new Error(`Unknown APP_BRAND "${brand}". Choose classic or orbit.`);
  }
  const orbit = brand === 'orbit';

  return {
    appId: orbit ? 'com.idq61wlm3rjzi.weftp5pcclxr.orbit' : 'com.idq61wlm3rjzi.weftp5pcclxr',
    appName: orbit ? 'Welcome Orbit' : 'welcome-meteor-cordova',
    android: { flavor: brand },
    ios: { scheme: orbit ? 'Orbit' : 'App', contentInset: 'always' },
    plugins: {
      CapacitorMeteorWebApp: {
        startupTimeout: 60000,
      },
    },
  };
});
