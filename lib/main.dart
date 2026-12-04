import 'package:flutter/foundation.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shaders/meta/meta_tag_manager.dart';
import 'package:shaders/widgets/shader_card.dart';
import 'package:shaders/widgets/widgets.dart';

import 'branded_ai_assistant_shader_builder.dart';
import 'common_shader_builder.dart';
import 'crt_shader_builder.dart';
import 'distorted_motion_shader_builder.dart';
import 'halftone_cmyk_shader_builder.dart';
import 'mesh_particles_shader_builder.dart';
import 'noise_overlay_shader_builder.dart';
import 'noise_shader_builder.dart';
import 'ntsc_shader_builder.dart';
import 'paper_image_filter_shader_builder.dart';
import 'paper_texture_shader_builder.dart';
import 'rings_shader_builder.dart';
import 'shader_builder.dart';
import 'shader_params.dart';
import 'shader_screen.dart';
import 'theme/studio_theme.dart';
import 'wrap_shader_builder.dart';

void main() {
  usePathUrlStrategy();

  runApp(const RgbGlitchDemo());
}

class ShaderInfo {
  static const String _githubRepoBase =
      'https://github.com/orestesgaolin/shaders_gallery/tree/main';

  final String name;
  final String assetKey;
  final String description;
  final String sourceUrl;
  final String githubSourcePath;
  final String author;
  final DateTime dateAdded;
  final CustomShaderBuilder builder;
  final String path;
  final ShaderCategory category;
  final String? interactiveHint;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final double? aspectRatio;

  const ShaderInfo({
    required this.name,
    required this.assetKey,
    required this.description,
    required this.sourceUrl,
    required this.githubSourcePath,
    required this.author,
    required this.dateAdded,
    required this.builder,
    required this.path,
    this.category = ShaderCategory.generative,
    this.interactiveHint,
    this.padding,
    this.backgroundColor,
    this.aspectRatio,
  });

  ShaderMetadata get metadata => ShaderMetadata(
    assetKey: assetKey,
    name: name,
    url: sourceUrl,
    author: author,
    dateAdded: dateAdded,
  );

  String get githubSourceUrl => '$_githubRepoBase/$githubSourcePath';
}

final shaders = [
  ShaderInfo(
    name: 'Wrap',
    assetKey: 'shaders/wrap.frag',
    description:
        'Spotify Wrapped-inspired thermal false-colour shader: concentric rings, soft diagonal streaks '
        'and rainbow bands drifting through moving film grain. Ported from ittybitty.dev (MIT).',
    sourceUrl: 'https://ittybitty.dev/shaders/wrap',
    githubSourcePath: 'lib/wrap_shader_builder.dart',
    author: 'Blake Cyze (ittybitty.dev)',
    dateAdded: DateTime(2026, 12, 4),
    builder: const WrapShaderBuilder(),
    path: 'wrap',
    category: ShaderCategory.generative,
    backgroundColor: const Color(0xFF1C1C1C),
  ),
  ShaderInfo(
    name: 'Image Dithering',
    assetKey: 'shaders/image_dithering.frag',
    description:
        'Dithering image filter cycling through random, 2x2, 4x4 and 8x8 Bayer modes '
        'over a rotating set of public-domain artworks. Ported from paper.design shaders.',
    sourceUrl: 'https://shaders.paper.design/?shader=image-dithering',
    githubSourcePath: 'lib/paper_image_filter_shader_builder.dart',
    author: 'paper.design',
    dateAdded: DateTime(2026, 7, 3),
    builder: const ImageDitheringShaderBuilder(),
    path: 'image-dithering',
    category: ShaderCategory.imageFilters,
  ),
  ShaderInfo(
    name: 'Water',
    assetKey: 'shaders/water.frag',
    description:
        'Water-like surface distortion with caustic highlights, rippling over a rotating '
        'set of public-domain artworks. Ported from paper.design shaders.',
    sourceUrl: 'https://shaders.paper.design/?shader=water',
    githubSourcePath: 'lib/paper_image_filter_shader_builder.dart',
    author: 'paper.design',
    dateAdded: DateTime(2026, 7, 3),
    builder: const WaterShaderBuilder(),
    path: 'water',
    category: ShaderCategory.imageFilters,
  ),
  ShaderInfo(
    name: 'Paper Texture',
    assetKey: 'shaders/paper_texture.frag',
    description:
        'Realistic paper surface built from fiber, crumple, fold and speckle noise layers. '
        'Ported from paper.design shaders.',
    sourceUrl: 'https://shaders.paper.design/?shader=paper-texture',
    githubSourcePath: 'lib/paper_texture_shader_builder.dart',
    author: 'paper.design',
    dateAdded: DateTime(2026, 7, 2),
    builder: const PaperTextureShaderBuilder(),
    path: 'paper-texture',
    category: ShaderCategory.textures,
  ),
  ShaderInfo(
    name: 'Halftone CMYK',
    assetKey: 'shaders/halftone_cmyk.frag',
    description:
        'CMYK halftone printing effect with rotated screen angles per ink channel, '
        'applied to live Flutter content. Ported from paper.design shaders.',
    sourceUrl: 'https://shaders.paper.design/?shader=halftone-cmyk',
    githubSourcePath: 'lib/halftone_cmyk_shader_builder.dart',
    author: 'paper.design',
    dateAdded: DateTime(2026, 7, 2),
    builder: const HalftoneCmykShaderBuilder(),
    path: 'halftone-cmyk',
    category: ShaderCategory.imageFilters,
  ),
  ShaderInfo(
    name: 'NTSC filter',
    assetKey: 'shaders/ntsc_shader.frag',
    description: 'An effect that emulates an old NTSC television signal.',
    sourceUrl: 'https://www.shadertoy.com/view/3tVBWR',
    githubSourcePath: 'lib/ntsc_shader_builder.dart',
    author: 'BitOfGold',
    dateAdded: DateTime(2025, 7, 28),
    builder: const NtscShaderBuilder(),
    path: 'ntsc-shader',
    category: ShaderCategory.retroGlitch,
  ),
  ShaderInfo(
    name: 'Interlaced Glitch CRT',
    assetKey: 'shaders/crt_shader.frag',
    description: 'A glitching screen effect',
    sourceUrl: 'https://www.shadertoy.com/view/lt3yz7',
    githubSourcePath: 'lib/crt_shader_builder.dart',
    author: '@tommclaughlan',
    dateAdded: DateTime(2025, 7, 28),
    builder: const CrtShaderBuilder(),
    path: 'crt-shader',
    category: ShaderCategory.retroGlitch,
  ),
  ShaderInfo(
    name: 'Lava Lamp Gradient',
    assetKey: 'shaders/noise_shader.frag',
    description: 'Animated gradient noise with film grain effect',
    sourceUrl: 'https://www.shadertoy.com/view/DdcfzH',
    githubSourcePath: 'lib/noise_shader_builder.dart',
    author: 'welches',
    dateAdded: DateTime(2025, 7, 28),
    builder: const NoiseShaderBuilder(),
    path: 'noise-shader',
    category: ShaderCategory.generative,
  ),
  ShaderInfo(
    name: 'Noise Overlay',
    assetKey: 'shaders/noise_overlay_shader.frag',
    description: 'Applies animated noise effect as an overlay on content',
    sourceUrl: 'https://www.shadertoy.com/view/DdcfzH',
    githubSourcePath: 'lib/noise_overlay_shader_builder.dart',
    path: 'noise-overlay-shader',
    author: 'welches',
    dateAdded: DateTime(2025, 7, 28),
    builder: const NoiseOverlayShaderBuilder(),
    category: ShaderCategory.textures,
  ),
  ShaderInfo(
    name: 'Interactive Rings',
    assetKey: 'shaders/rings_shader.frag',
    description: 'Animated rings that respond to touch and mouse interaction. Tap and move around quickly.',
    sourceUrl: 'https://www.shadertoy.com/view/Xtj3DW',
    githubSourcePath: 'lib/rings_shader_builder.dart',
    author: 'Pol Jeremias',
    dateAdded: DateTime(2025, 7, 29),
    builder: const RingsShaderBuilder(),
    path: 'rings-shader',
    category: ShaderCategory.interactive,
    interactiveHint: 'Click and drag across the stage to warp rings',
    aspectRatio: 1,
  ),
  ShaderInfo(
    name: 'Clearly a Bug',
    assetKey: 'shaders/clearly_bug_shader.frag',
    description: 'A "Happy Accident" raymarching shader with fractal patterns and beautiful lighting.',
    sourceUrl: 'https://www.shadertoy.com/view/33cGDj',
    githubSourcePath: 'lib/common_shader_builder.dart',
    author: 'mrange',
    dateAdded: DateTime(2025, 7, 29),
    builder: const CommonShaderBuilder(),
    path: 'clearly-bug-shader',
    category: ShaderCategory.generative,
    backgroundColor: Colors.black,
  ),
  ShaderInfo(
    name: 'AI Assistant',
    assetKey: 'shaders/ai_assistant.frag',
    description: 'A rotating effect resembling an AI assistant.',
    sourceUrl: 'https://www.shadertoy.com/view/MXsyzl',
    githubSourcePath: 'lib/common_shader_builder.dart',
    author: 'Saphirah',
    dateAdded: DateTime(2025, 8, 21),
    builder: const CommonShaderBuilder(),
    path: 'ai-assistant',
    category: ShaderCategory.generative,
    padding: const EdgeInsets.all(32),
    backgroundColor: Colors.black,
    aspectRatio: 1,
  ),
  ShaderInfo(
    assetKey: 'shaders/branded_ai_assistant.frag',
    name: 'Branded AI Assistant',
    description: 'Simple scifi ai assistant orb. Use mouse hover to interact.',
    sourceUrl: 'https://www.shadertoy.com/view/tfcGD8',
    githubSourcePath: 'lib/branded_ai_assistant_shader_builder.dart',
    author: 'Wickone',
    dateAdded: DateTime(2025, 8, 21),
    builder: const BrandedAiAssistantShaderBuilder(),
    path: 'branded-ai-assistant',
    category: ShaderCategory.interactive,
    interactiveHint: 'Hover pointer over the orb to interact',
    backgroundColor: Colors.black,
    aspectRatio: 1,
  ),
  ShaderInfo(
    assetKey: 'shaders/breathing_point.frag',
    name: 'Breathing Point',
    description: 'A calming shader that simulates breathing.',
    sourceUrl: 'https://www.shadertoy.com/view/4dXyWN',
    githubSourcePath: 'lib/common_shader_builder.dart',
    author: 'User5518',
    dateAdded: DateTime(2025, 8, 21),
    builder: const CommonShaderBuilder(),
    path: 'breathing-point',
    category: ShaderCategory.generative,
    backgroundColor: Colors.black,
    aspectRatio: 1,
  ),
  ShaderInfo(
    assetKey: 'shaders/distorted_motion.frag',
    name: 'Distorted Motion',
    description: 'Distorts the UI with a blur while scrolling',
    sourceUrl: 'https://fluttershaders.com/shaders/distorted-motion-blur/',
    githubSourcePath: 'lib/distorted_motion_shader_builder.dart',
    author: '@raoufrahiche',
    dateAdded: DateTime(2025, 8, 21),
    builder: const DistortedMotionShaderBuilder(),
    path: 'distorted-motion',
    category: ShaderCategory.interactive,
    interactiveHint: 'Scroll the list to distort with motion blur',
  ),
  ShaderInfo(
    assetKey: 'shaders/plasma_xor.frag',
    name: 'Plasma',
    description: 'A ball of plasma?',
    sourceUrl: 'https://www.shadertoy.com/view/WfS3Dd',
    githubSourcePath: 'lib/common_shader_builder.dart',
    author: 'xor',
    dateAdded: DateTime(2025, 8, 22),
    builder: const CommonShaderBuilder(),
    path: 'plasma-xor',
    category: ShaderCategory.generative,
    backgroundColor: Colors.black,
    aspectRatio: 1,
  ),
  ShaderInfo(
    assetKey: 'shaders/sea.frag',
    name: 'Seascape',
    description:
        'fully-procedural sea surface computing. without textures. Try clicking and moving around with your mouse. Adapted to Flutter by @reNotANumber',
    sourceUrl: 'https://www.shadertoy.com/view/Ms2SD1',
    githubSourcePath: 'lib/common_shader_builder.dart',
    author: 'TDM, reNotANumber',
    dateAdded: DateTime(2025, 9, 2),
    builder: const CommonShaderBuilder(enableMouse: true),
    path: 'sea',
    category: ShaderCategory.interactive,
    interactiveHint: 'Drag across the ocean to pan camera',
    backgroundColor: Colors.white,
    aspectRatio: 1,
  ),
  ShaderInfo(
    assetKey: 'shaders/flutter_xor.frag',
    name: 'Flutter by XOR',
    description: 'Procedural neon Flutter emblem in compact GLSL by XorDev.',
    sourceUrl: 'https://x.com/XorDev/status/1963365613415621101',
    githubSourcePath: 'lib/common_shader_builder.dart',
    author: 'xor',
    dateAdded: DateTime(2025, 9, 4),
    builder: const CommonShaderBuilder(),
    path: 'flutter-xor',
    category: ShaderCategory.generative,
    backgroundColor: Colors.black,
    aspectRatio: 16 / 9,
  ),
  ShaderInfo(
    assetKey: 'shaders/mesh_particles.frag',
    name: 'Mesh Particles',
    description: '4096 orbiting particles rendered via drawVertices. Ported from SkiaSharp SKMesh.',
    sourceUrl:
        'https://github.com/wieslawsoltes/SkiaNative.Avalonia/blob/main/samples/MeshParticles.SkiaSharp.Uno/MeshParticles.SkiaSharp.Uno/Controls/MeshParticlesSurface.cs',
    githubSourcePath: 'lib/mesh_particles_shader_builder.dart',
    author: 'wieslawsoltes',
    dateAdded: DateTime(2026, 4, 29),
    builder: const MeshParticlesShaderBuilder(),
    path: 'mesh-particles',
    category: ShaderCategory.generative,
    backgroundColor: const Color(0xFF080E18),
  ),
];

List<ShaderInfo> sortedShaders = List.from(shaders)..sort((a, b) => b.dateAdded.compareTo(a.dateAdded));

ShaderInfo? findShaderByPath(String path) {
  try {
    return shaders.firstWhere((shader) => shader.path == path);
  } catch (e) {
    return null;
  }
}

final GoRouter _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      name: 'home',
      builder: (context, state) {
        if (kIsWeb) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            MetaTagManager.updateForHomePage();
          });
        }
        return const HomeScreen();
      },
    ),
    GoRoute(
      path: '/shader/:shaderName',
      name: 'shader',
      builder: (context, state) {
        final shaderName = state.pathParameters['shaderName']!;
        final shaderInfo = findShaderByPath(shaderName);

        if (shaderInfo == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            context.go('/');
          });
          return const HomeScreen();
        }

        if (kIsWeb) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            MetaTagManager.updateForShader(
              shaderName: shaderInfo.path,
              shaderTitle: shaderInfo.name,
              description: shaderInfo.description,
              author: shaderInfo.author,
              imageUrl: MetaTagManager.getShaderImageUrl(shaderInfo.path),
              sourceUrl: shaderInfo.sourceUrl,
            );
          });
        }

        return ShaderScreen(
          shaderInfo: shaderInfo,
          initialQueryParameters: state.uri.queryParameters,
        );
      },
    ),
  ],
  errorBuilder: (context, state) {
    if (kIsWeb) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        MetaTagManager.updateForHomePage();
      });
    }
    return const HomeScreen();
  },
);

class _NoTransitionPageTransitionsBuilder extends PageTransitionsBuilder {
  const _NoTransitionPageTransitionsBuilder();

  @override
  Widget buildTransitions<T extends Object?>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}

class RgbGlitchDemo extends StatefulWidget {
  const RgbGlitchDemo({super.key});

  @override
  State<RgbGlitchDemo> createState() => _RgbGlitchDemoState();
}

class _RgbGlitchDemoState extends State<RgbGlitchDemo> {
  @override
  Widget build(BuildContext context) {
    final noTransitions = kIsWeb || defaultTargetPlatform.isDesktop
        ? const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: _NoTransitionPageTransitionsBuilder(),
              TargetPlatform.iOS: _NoTransitionPageTransitionsBuilder(),
              TargetPlatform.linux: _NoTransitionPageTransitionsBuilder(),
              TargetPlatform.macOS: _NoTransitionPageTransitionsBuilder(),
              TargetPlatform.windows: _NoTransitionPageTransitionsBuilder(),
            },
          )
        : null;

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: studioThemeMode,
      builder: (context, mode, _) {
        return ShadApp.custom(
          themeMode: mode,
          theme: buildShadTheme(Brightness.light),
          darkTheme: buildShadTheme(Brightness.dark),
          appBuilder: (context) {
            return MaterialApp.router(
              debugShowCheckedModeBanner: false,
              routerConfig: _router,
              themeMode: mode,
              theme: buildStudioMaterialTheme(
                ThemeData.light(useMaterial3: true),
                Brightness.light,
                pageTransitionsTheme: noTransitions,
              ),
              darkTheme: buildStudioMaterialTheme(
                ThemeData.dark(useMaterial3: true),
                Brightness.dark,
                pageTransitionsTheme: noTransitions,
              ),
              builder: (context, child) {
                return ShadAppBuilder(child: child!);
              },
            );
          },
        );
      },
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  ShaderCategory? _selectedCategory;
  bool _onlyCustomizable = false;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ShaderInfo> get _filteredShaders {
    final q = _searchQuery.trim().toLowerCase();
    return sortedShaders.where((s) {
      if (_selectedCategory != null && s.category != _selectedCategory) return false;
      if (_onlyCustomizable && s.builder.params.isEmpty) return false;
      if (q.isNotEmpty) {
        final hay = '${s.name} ${s.description} ${s.author} ${s.category.label}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  void _resetFilters() {
    setState(() {
      _selectedCategory = null;
      _onlyCustomizable = false;
      _searchQuery = '';
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    final filtered = _filteredShaders;
    final customizableCount = shaders.where((s) => s.builder.params.isNotEmpty).length;

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            TopMenu(
              searchController: _searchController,
              onSearchChanged: (val) => setState(() => _searchQuery = val),
              onOpenStudio: () => context.go('/shader/${sortedShaders.first.path}'),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isCompact = constraints.maxWidth < 700;
                  int crossAxisCount;
                  if (constraints.maxWidth > 1200) {
                    crossAxisCount = 4;
                  } else if (constraints.maxWidth > 860) {
                    crossAxisCount = 3;
                  } else if (constraints.maxWidth > 560) {
                    crossAxisCount = 2;
                  } else {
                    crossAxisCount = 1;
                  }

                  return CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1400),
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(isCompact ? 16 : 24, isCompact ? 20 : 32, isCompact ? 16 : 24, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _buildHero(colors, isCompact: isCompact, customizableCount: customizableCount),
                                  const SizedBox(height: 20),
                                  Divider(height: 1, color: colors.border),
                                  const SizedBox(height: 18),
                                  _buildFilterBar(colors),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (filtered.isEmpty)
                        SliverToBoxAdapter(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1400),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: isCompact ? 16 : 24),
                                child: _buildEmptyState(colors),
                              ),
                            ),
                          ),
                        )
                      else
                        SliverToBoxAdapter(
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 1400),
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(isCompact ? 16 : 24, 0, isCompact ? 16 : 24, 48),
                                child: GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    crossAxisSpacing: 18,
                                    mainAxisSpacing: 18,
                                    childAspectRatio: isCompact ? 1.05 : 0.96,
                                  ),
                                  itemCount: filtered.length,
                                  itemBuilder: (context, index) {
                                    final shaderInfo = filtered[index];
                                    return ShaderCard(
                                      shaderInfo: shaderInfo,
                                      onTap: () => context.go('/shader/${shaderInfo.path}'),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(StudioColors colors, {required bool isCompact, required int customizableCount}) {
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'INTERACTIVE GLSL WORKBENCH FOR FLUTTER',
          style: studioMonoStyle(colors, fontSize: 11, color: colors.accent, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Text(
          'Tune fragment shaders live. Export directly to Dart.',
          style: TextStyle(
            fontSize: isCompact ? 26 : 34,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.9,
            height: 1.12,
            color: colors.text,
          ),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Text(
            'Explore GPU shaders built for Flutter\'s FragmentProgram API. Adjust uniforms, switch presets, and copy a self-contained StatefulWidget with your exact settings baked in.',
            style: TextStyle(fontSize: 14, height: 1.5, color: colors.textSecondary),
          ),
        ),
      ],
    );

    final stats = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _HeroStat(value: '${shaders.length}', label: 'SHADERS'),
        const SizedBox(width: 24),
        _HeroStat(value: '$customizableCount', label: 'CUSTOMIZABLE'),
        const SizedBox(width: 24),
        const _HeroStat(value: 'Dart + GLSL', label: 'EXPORT'),
      ],
    );

    if (isCompact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          titleBlock,
          const SizedBox(height: 18),
          stats,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: titleBlock),
        const SizedBox(width: 24),
        stats,
      ],
    );
  }

  Widget _buildFilterBar(StudioColors colors) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 10,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _CategoryPill(
              label: 'All',
              count: shaders.length,
              selected: _selectedCategory == null,
              onTap: () => setState(() => _selectedCategory = null),
            ),
            for (final category in ShaderCategory.values)
              _CategoryPill(
                label: category.label,
                count: shaders.where((s) => s.category == category).length,
                selected: _selectedCategory == category,
                onTap: () => setState(() => _selectedCategory = category),
              ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: colors.elevated,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _FilterModeBtn(
                label: 'All',
                selected: !_onlyCustomizable,
                onTap: () => setState(() => _onlyCustomizable = false),
              ),
              _FilterModeBtn(
                label: 'Customizable',
                selected: _onlyCustomizable,
                onTap: () => setState(() => _onlyCustomizable = true),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(StudioColors colors) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.borderStrong),
      ),
      child: Column(
        children: [
          Text(
            'No shaders match your filters',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: colors.text),
          ),
          const SizedBox(height: 6),
          Text(
            'Try clearing the search query or switching back to all shader categories.',
            style: TextStyle(fontSize: 13.5, color: colors.textMuted),
          ),
          const SizedBox(height: 16),
          Material(
            color: colors.accent,
            borderRadius: BorderRadius.circular(7),
            child: InkWell(
              onTap: _resetFilters,
              borderRadius: BorderRadius.circular(7),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Text(
                  'Reset filters',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colors.accentFg),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: studioMonoStyle(colors, fontSize: 18, fontWeight: FontWeight.w700, color: colors.text),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 10.5, letterSpacing: 0.7, fontWeight: FontWeight.w600, color: colors.textMuted),
        ),
      ],
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    return Material(
      color: selected ? colors.accentSoft : colors.surface,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: selected ? colors.accent : colors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? colors.accent : colors.textSecondary,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$count',
                style: studioMonoStyle(
                  colors,
                  fontSize: 11,
                  color: selected ? colors.accent : colors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterModeBtn extends StatelessWidget {
  const _FilterModeBtn({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = StudioColors.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? colors.text : colors.textMuted,
          ),
        ),
      ),
    );
  }
}

extension on TargetPlatform {
  bool get isDesktop {
    return this == TargetPlatform.macOS || this == TargetPlatform.windows || this == TargetPlatform.linux;
  }
}
