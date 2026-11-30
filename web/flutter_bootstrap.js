{{flutter_js}}
{{flutter_build_config}}

// NoisyClass makes no requests to third parties (plan.md, HU-11): if a glyph is
// missing from the bundled Roboto, the engine looks for fallback fonts on our
// own origin instead of fonts.gstatic.com (a harmless 404 at worst).
_flutter.loader.load({
  config: {
    fontFallbackBaseUrl: "/fonts/",
  },
});
