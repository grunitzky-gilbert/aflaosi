{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  // 1. We omit serviceWorkerSettings to stop Safari's cache from freezing
  onEntrypointLoaded: async function(engineInitializer) {
    const config = {
      // 2. We use 'canvaskit' but ensure it initializes properly
      renderer: "canvaskit", 
      useColorEmoji: true,
    };
    const appRunner = await engineInitializer.initializeEngine(config);
    await appRunner.runApp();
  }
});