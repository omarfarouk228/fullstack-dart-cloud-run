import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_models/shared_models.dart';

import 'firebase_options.dart';
import 'src/auth_service.dart';
import 'src/category_style.dart';
import 'src/feedback_api.dart';
import 'src/sign_in_page.dart';
import 'src/widgets/feedback_card.dart';
import 'src/widgets/filter_bar.dart';
import 'src/widgets/stats_dashboard.dart';

const _seedColor = Color(0xFF22C55E);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const FeedbackBoardApp());
}

class FeedbackBoardApp extends StatelessWidget {
  const FeedbackBoardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Full-Stack Dart Feedback Board',
      themeMode: ThemeMode.system,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _seedColor),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seedColor,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authService.authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.data == null) {
          return SignInPage(authService: _authService);
        }
        return FeedbackBoardPage(authService: _authService, user: snapshot.data!);
      },
    );
  }
}

class FeedbackBoardPage extends StatefulWidget {
  const FeedbackBoardPage({super.key, required this.authService, required this.user});

  final AuthService authService;
  final User user;

  @override
  State<FeedbackBoardPage> createState() => _FeedbackBoardPageState();
}

class _FeedbackBoardPageState extends State<FeedbackBoardPage> {
  late final _api = FeedbackApi(idTokenProvider: widget.authService.currentIdToken);
  final _messageController = TextEditingController();
  final _searchController = TextEditingController();

  int _rating = 5;
  FeedbackCategory _createCategory = FeedbackCategory.featureRequest;
  FeedbackCategory? _filterCategory;
  String _search = '';

  Future<List<FeedbackItem>>? _itemsFuture;
  Future<FeedbackStats>? _statsFuture;
  String? _error;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() {
      _itemsFuture = _api.list(search: _search, category: _filterCategory);
      _statsFuture = _api.stats();
    });
  }

  Future<void> _submit() async {
    final message = _messageController.text.trim();
    if (message.isEmpty || _submitting) return;

    setState(() {
      _error = null;
      _submitting = true;
    });
    try {
      await _api.create(
        CreateFeedbackRequest(message: message, rating: _rating, category: _createCategory),
      );
      _messageController.clear();
      _reload();
    } catch (e) {
      setState(() => _error = 'Could not submit feedback: $e');
    } finally {
      setState(() => _submitting = false);
    }
  }

  Future<void> _delete(String id) async {
    setState(() => _error = null);
    try {
      await _api.delete(id);
      _reload();
    } catch (e) {
      setState(() => _error = 'Could not delete feedback: $e');
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.terminal_rounded),
            SizedBox(width: 10),
            Text('Full-Stack Dart Feedback Board'),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Center(
              child: Text(
                widget.user.isAnonymous ? 'Guest' : (widget.user.email ?? 'Signed in'),
                style: theme.textTheme.bodySmall,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: widget.authService.signOut,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 880),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: FutureBuilder<FeedbackStats>(
                    future: _statsFuture,
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const SizedBox(
                          height: 140,
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      return StatsDashboard(stats: snapshot.data!);
                    },
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                sliver: SliverToBoxAdapter(child: _buildSubmitForm(theme)),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: FilterBar(
                    searchController: _searchController,
                    selectedCategory: _filterCategory,
                    onSearchChanged: (value) {
                      _search = value;
                      _reload();
                    },
                    onCategorySelected: (category) {
                      setState(() => _filterCategory = category);
                      _reload();
                    },
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                sliver: FutureBuilder<List<FeedbackItem>>(
                  future: _itemsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      );
                    }
                    if (snapshot.hasError) {
                      return SliverToBoxAdapter(
                        child: Center(child: Text('Could not load feedback: ${snapshot.error}')),
                      );
                    }
                    final items = snapshot.data ?? [];
                    if (items.isEmpty) {
                      return SliverToBoxAdapter(child: _buildEmptyState(theme));
                    }
                    return SliverList.separated(
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) => FeedbackCard(
                        item: items[index],
                        onDelete: () => _delete(items[index].id),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitForm(ThemeData theme) {
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Share your feedback', style: theme.textTheme.titleMedium),
            const SizedBox(height: 14),
            TextField(
              controller: _messageController,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: 'Your feedback',
                filled: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 16,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 240,
                  child: DropdownButtonFormField<FeedbackCategory>(
                    initialValue: _createCategory,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Category',
                      filled: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: [
                      for (final category in FeedbackCategory.values)
                        DropdownMenuItem(
                          value: category,
                          child: Row(
                            children: [
                              Icon(styleFor(category).icon, size: 18, color: styleFor(category).color),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  styleFor(category).label,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _createCategory = value);
                    },
                  ),
                ),
                SizedBox(
                  width: 220,
                  child: Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Color(0xFFF59E0B)),
                      Expanded(
                        child: Slider(
                          value: _rating.toDouble(),
                          min: 1,
                          max: 5,
                          divisions: 4,
                          label: '$_rating',
                          onChanged: (value) => setState(() => _rating = value.round()),
                        ),
                      ),
                      Text('$_rating/5'),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: _submitting ? null : _submit,
                  icon: _submitting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded),
                  label: const Text('Submit'),
                ),
              ],
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          Icon(Icons.forum_outlined, size: 48, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text('No feedback yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Be the first to share your thoughts above.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
