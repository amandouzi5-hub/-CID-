import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ====================================================================
// الصق هنا بيانات مشروع Supabase الخاص بك (Project URL و anon key)
// ====================================================================
const kSupabaseUrl = 'https://hozgkojyduigyzkuoidj.supabase.co';
const kSupabaseKey = 'sb_publishable_XJwP5EpcFXUao0wV3p8K0A_z_koHMIM';
// ====================================================================

const kBg = Color(0xFF0B0A12);
const kCard = Color(0xFF15131F);
const kPurple = Color(0xFF7C3AED);
const kPurpleDark = Color(0xFF3B1D80);
const kBorder = Color(0xFF2A2640);
const kMuted = Color(0xFF9A96B0);

const groups = ['Leadership', 'Operators', 'Support'];

SupabaseClient get sb => Supabase.instance.client;
final ValueNotifier<Map<String, dynamic>?> me = ValueNotifier(null);
bool get isAdmin => me.value?['is_admin'] == true;

Future<void> loadMe() async {
  final uid = sb.auth.currentUser?.id;
  if (uid == null) {
    me.value = null;
    return;
  }
  me.value = await sb.from('profiles').select().eq('id', uid).maybeSingle();
}

void toast(BuildContext c, String m) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(m)));

Future<bool> confirm(BuildContext c, String msg) async {
  final r = await showDialog<bool>(
    context: c,
    builder: (ctx) => AlertDialog(
      title: Text(msg),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes')),
      ],
    ),
  );
  return r == true;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final configured = !kSupabaseUrl.startsWith('PUT_');
  if (configured) {
    await Supabase.initialize(url: kSupabaseUrl, anonKey: kSupabaseKey);
  }
  runApp(CidApp(configured: configured));
}

class CidApp extends StatelessWidget {
  final bool configured;
  const CidApp({super.key, required this.configured});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CID',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: kBg,
        colorScheme: const ColorScheme.dark(primary: kPurple),
        appBarTheme: const AppBarTheme(
            backgroundColor: kBg, elevation: 0, centerTitle: false),
        useMaterial3: true,
      ),
      home: configured
          ? const SplashScreen()
          : const Scaffold(
              body: Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Supabase is not configured.\nEdit kSupabaseUrl and kSupabaseKey at the top of main.dart.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
    );
  }
}

// ---------------------------------------------------------------- Widgets
class CidLogo extends StatelessWidget {
  final double size;
  const CidLogo({super.key, this.size = 90});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.shield, size: size, color: Colors.white70),
        Text('CID',
            style: TextStyle(
                fontSize: size * 0.6,
                fontWeight: FontWeight.w900,
                fontStyle: FontStyle.italic,
                color: Colors.white)),
        Text('COUNTER INTELLIGENCE DIVISION',
            style: TextStyle(
                fontSize: size * 0.14,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
                color: Colors.white)),
      ],
    );
  }
}

class Avatar extends StatelessWidget {
  final String? url;
  final String name;
  final double r;
  const Avatar({super.key, this.url, required this.name, this.r = 22});

  @override
  Widget build(BuildContext context) {
    final has = url != null && url!.isNotEmpty;
    return CircleAvatar(
      radius: r,
      backgroundColor: kPurpleDark,
      backgroundImage: has ? NetworkImage(url!) : null,
      child: has
          ? null
          : Text(name.isEmpty ? '?' : name[0].toUpperCase(),
              style: TextStyle(fontSize: r * 0.8)),
    );
  }
}

// ---------------------------------------------------------------- Splash
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 2));

  @override
  void initState() {
    super.initState();
    _c.forward();
    _next();
  }

  Future<void> _next() async {
    await Future.delayed(const Duration(seconds: 2));
    Widget target = const LoginPage();
    if (sb.auth.currentSession != null) {
      try {
        await loadMe();
      } catch (_) {}
      if (me.value != null) {
        target = const MainShell();
      } else {
        try {
          await sb.auth.signOut();
        } catch (_) {}
      }
    }
    if (!mounted) return;
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => target));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1A1230), kBg]),
        ),
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const Spacer(),
            const CidLogo(size: 120),
            const Spacer(),
            AnimatedBuilder(
              animation: _c,
              builder: (_, __) => ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                    value: _c.value,
                    minHeight: 8,
                    backgroundColor: kBorder,
                    color: kPurple),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Initializing CID System...'),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Login
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _signup = false;
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    final email = _email.text.trim();
    if (email.isEmpty || _pass.text.length < 6) {
      setState(() => _error = 'Enter a valid email and a password (6+ chars).');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_signup) {
        final name = _name.text.trim().isEmpty ? 'Agent' : _name.text.trim();
        final r = await sb.auth
            .signUp(email: email, password: _pass.text, data: {'name': name});
        if (r.session == null) {
          setState(() {
            _signup = false;
            _error = 'Account created. Confirm your email, then log in.';
          });
          return;
        }
      } else {
        await sb.auth.signInWithPassword(email: email, password: _pass.text);
      }
      await loadMe();
      if (me.value == null) {
        setState(() => _error = 'Your profile was not found. Contact an admin.');
        return;
      }
      if (!mounted) return;
      Navigator.of(context)
          .pushReplacement(MaterialPageRoute(builder: (_) => const MainShell()));
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: kCard,
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const CidLogo(size: 100),
                const SizedBox(height: 32),
                if (_signup) ...[
                  TextField(
                      controller: _name,
                      decoration: _dec('Name', Icons.person)),
                  const SizedBox(height: 12),
                ],
                TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _dec('Email', Icons.email)),
                const SizedBox(height: 12),
                TextField(
                    controller: _pass,
                    obscureText: true,
                    decoration: _dec('Password', Icons.lock)),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.orangeAccent)),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                        backgroundColor: kPurple,
                        padding: const EdgeInsets.symmetric(vertical: 14)),
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(_signup ? 'Create account' : 'Log in'),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _signup = !_signup;
                    _error = null;
                  }),
                  child: Text(_signup
                      ? 'Already have an account? Log in'
                      : 'New agent? Create account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Shell
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  static const _titles = ['CID', 'Missions', 'Members', 'Settings'];

  void _go(int i) => setState(() => _index = i);

  Future<void> _notifications() async {
    try {
      final r = await sb
          .from('items')
          .select()
          .order('created_at', ascending: false)
          .limit(10);
      final list = List<Map<String, dynamic>>.from(r);
      if (!mounted) return;
      showModalBottomSheet(
        context: context,
        backgroundColor: kCard,
        builder: (_) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Latest updates',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            if (list.isEmpty)
              const Text('Nothing new', style: TextStyle(color: kMuted)),
            for (final it in list)
              ListTile(
                leading: Icon(kindIcon(it['kind'] as String), color: kPurple),
                title: Text('${it['title']}'),
                subtitle: Text(kindLabel(it['kind'] as String),
                    style: const TextStyle(color: kMuted)),
              ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) toast(context, '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(onNav: _go),
      const ItemsBody(kind: 'mission'),
      const MembersPage(),
      const SettingsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index],
            style: TextStyle(
                fontWeight: FontWeight.w800,
                fontStyle: _index == 0 ? FontStyle.italic : FontStyle.normal,
                fontSize: _index == 0 ? 28 : 20)),
        actions: [
          IconButton(
              icon: const Icon(Icons.notifications_none),
              onPressed: _notifications),
          IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => _go(3)),
        ],
      ),
      drawer: _CidDrawer(onNav: _go),
      body: pages[_index],
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        backgroundColor: kPurpleDark,
        shape: const CircleBorder(side: BorderSide(color: kPurple, width: 2)),
        onPressed: () => _go(0),
        child: const Icon(Icons.shield, color: Colors.white),
      ),
      bottomNavigationBar: BottomAppBar(
        color: kCard,
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navItem(Icons.home_outlined, 'Home', 0),
            _navItem(Icons.my_location, 'Missions', 1),
            const SizedBox(width: 48),
            _navItem(Icons.groups, 'Members', 2),
            _navItem(Icons.settings, 'Settings', 3),
          ],
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int i) {
    final active = _index == i;
    return InkWell(
      onTap: () => _go(i),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: active ? kPurple : kMuted),
            Text(label,
                style:
                    TextStyle(fontSize: 11, color: active ? kPurple : kMuted)),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Drawer
class _CidDrawer extends StatelessWidget {
  final void Function(int) onNav;
  const _CidDrawer({required this.onNav});

  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String label, VoidCallback onTap,
        {bool selected = false}) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        decoration: BoxDecoration(
          color: selected ? kPurpleDark : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListTile(
          leading: Icon(icon, color: Colors.white70),
          title: Text(label),
          onTap: () {
            Navigator.pop(context);
            onTap();
          },
        ),
      );
    }

    return Drawer(
      backgroundColor: kBg,
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: CidLogo(size: 70)),
            item(Icons.home, 'Home', () => onNav(0), selected: true),
            item(Icons.my_location, 'Missions', () => onNav(1)),
            item(Icons.groups, 'Members', () => onNav(2)),
            item(Icons.description, 'Reports', () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ItemsScreen(kind: 'report')));
            }),
            item(Icons.settings, 'Settings', () => onNav(3)),
            item(Icons.info, 'About', () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AboutPage()));
            }),
            item(Icons.logout, 'Exit', () => SystemNavigator.pop()),
            const Spacer(),
            const Divider(color: kBorder),
            const Text('CID v1.0.0',
                style: TextStyle(fontWeight: FontWeight.w600)),
            const Text('Made for the mission',
                style: TextStyle(color: kMuted, fontSize: 12)),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Home
class HomePage extends StatelessWidget {
  final void Function(int) onNav;
  const HomePage({super.key, required this.onNav});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Container(
          height: 200,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF2A1F4D), kBg]),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Text('C.I.D',
                  style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2)),
              Text('COUNTER INTELLIGENCE DIVISION',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(height: 6),
              Text('« Intelligence. Discipline. Victory. »',
                  style: TextStyle(fontStyle: FontStyle.italic)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              ValueListenableBuilder<Map<String, dynamic>?>(
                valueListenable: me,
                builder: (_, m, __) => Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: kCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: kBorder),
                  ),
                  child: Row(
                    children: [
                      Avatar(
                          url: m?['avatar_url'] as String?,
                          name: '${m?['name'] ?? ''}',
                          r: 24),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Welcome, ${m?['name'] ?? 'Agent'}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 16)),
                            Text('${m?['rank'] ?? ''} · Stay alert.',
                                style: const TextStyle(
                                    color: kMuted, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                    child:
                        _tile(Icons.my_location, 'Missions', () => onNav(1))),
                const SizedBox(width: 12),
                Expanded(
                    child: _tile(Icons.groups, 'Members', () => onNav(2))),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                    child: _tile(Icons.description, 'Reports', () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ItemsScreen(kind: 'report')));
                })),
                const SizedBox(width: 12),
                Expanded(
                    child: _tile(Icons.inventory_2, 'Resources', () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ItemsScreen(kind: 'resource')));
                })),
              ]),
              const SizedBox(height: 12),
              _tile(Icons.settings, 'Settings', () => onNav(3), height: 56),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text('CID ', style: TextStyle(color: Colors.greenAccent)),
                  Icon(Icons.circle, size: 8, color: Colors.greenAccent),
                  Text(' Online', style: TextStyle(color: Colors.greenAccent)),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  static Widget _tile(IconData icon, String label, VoidCallback onTap,
      {double height = 92}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: kBorder),
        ),
        child: height > 60
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: kPurple, size: 30),
                  const SizedBox(height: 6),
                  Text(label),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: kPurple),
                  const SizedBox(width: 10),
                  Text(label),
                ],
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Items
// (missions / reports / resources: everyone reads, admins add & delete)
IconData kindIcon(String k) => k == 'mission'
    ? Icons.my_location
    : k == 'report'
        ? Icons.description
        : Icons.inventory_2;

String kindLabel(String k) => k == 'mission'
    ? 'Mission'
    : k == 'report'
        ? 'Report'
        : 'Resource';

class ItemsScreen extends StatelessWidget {
  final String kind;
  const ItemsScreen({super.key, required this.kind});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${kindLabel(kind)}s')),
      body: ItemsBody(kind: kind),
    );
  }
}

class ItemsBody extends StatefulWidget {
  final String kind;
  const ItemsBody({super.key, required this.kind});

  @override
  State<ItemsBody> createState() => _ItemsBodyState();
}

class _ItemsBodyState extends State<ItemsBody> {
  late Future<List<Map<String, dynamic>>> _f = _load();

  Future<List<Map<String, dynamic>>> _load() async {
    final r = await sb
        .from('items')
        .select()
        .eq('kind', widget.kind)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(r);
  }

  void _reload() => setState(() => _f = _load());

  Future<void> _add() async {
    final t = TextEditingController();
    final b = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add ${kindLabel(widget.kind)}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: t,
                decoration: const InputDecoration(labelText: 'Title')),
            TextField(
                controller: b,
                maxLines: 3,
                decoration: const InputDecoration(labelText: 'Details')),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save')),
        ],
      ),
    );
    if (ok != true || t.text.trim().isEmpty) return;
    try {
      await sb.from('items').insert(
          {'kind': widget.kind, 'title': t.text.trim(), 'body': b.text.trim()});
      _reload();
    } catch (e) {
      if (mounted) toast(context, '$e');
    }
  }

  Future<void> _delete(Map<String, dynamic> it) async {
    if (!await confirm(context, 'Delete "${it['title']}"?')) return;
    try {
      await sb.from('items').delete().eq('id', it['id']);
      _reload();
    } catch (e) {
      if (mounted) toast(context, '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (isAdmin)
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 12),
              child: TextButton.icon(
                onPressed: _add,
                icon: const Icon(Icons.add),
                label: Text('Add ${kindLabel(widget.kind)}'),
              ),
            ),
          ),
        Expanded(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _f,
            builder: (_, s) {
              if (s.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (s.hasError) {
                return Center(child: Text('${s.error}'));
              }
              final list = s.data!;
              if (list.isEmpty) {
                return const Center(
                    child: Text('Nothing here yet',
                        style: TextStyle(color: kMuted)));
              }
              return RefreshIndicator(
                onRefresh: () async => _reload(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final it = list[i];
                    final body = '${it['body'] ?? ''}';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: kCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: kBorder),
                      ),
                      child: ListTile(
                        leading: Icon(kindIcon(widget.kind), color: kPurple),
                        title: Text('${it['title']}'),
                        subtitle: Text(
                          body.isEmpty
                              ? '${it['created_at']}'.substring(0, 10)
                              : body,
                          style: const TextStyle(color: kMuted),
                        ),
                        trailing: isAdmin
                            ? IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.redAccent),
                                onPressed: () => _delete(it),
                              )
                            : null,
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- Members
class MembersPage extends StatefulWidget {
  const MembersPage({super.key});

  @override
  State<MembersPage> createState() => _MembersPageState();
}

class _MembersPageState extends State<MembersPage> {
  static const _filters = ['All', ...groups];
  String _filter = 'All';
  String _query = '';
  late Future<List<Map<String, dynamic>>> _f = _load();

  Future<List<Map<String, dynamic>>> _load() async {
    final r = await sb.from('profiles').select().order('created_at');
    final l = List<Map<String, dynamic>>.from(r);
    l.sort((a, b) {
      final c = groups.indexOf('${a['grp']}').compareTo(groups.indexOf('${b['grp']}'));
      return c != 0 ? c : '${a['created_at']}'.compareTo('${b['created_at']}');
    });
    return l;
  }

  void _reload() => setState(() => _f = _load());

  IconData? _badge(Map<String, dynamic> p) {
    final r = '${p['rank']}'.toLowerCase();
    if (r.contains('vice')) return Icons.star;
    if (r.contains('president')) return Icons.workspace_premium;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Search',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: kCard,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              for (final f in _filters)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(f),
                    selected: _filter == f,
                    selectedColor: kPurple,
                    backgroundColor: kCard,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _f,
            builder: (_, s) {
              if (s.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (s.hasError) return Center(child: Text('${s.error}'));
              final list = s.data!
                  .where((m) => _filter == 'All' || m['grp'] == _filter)
                  .where((m) => '${m['name']}'
                      .toLowerCase()
                      .contains(_query.toLowerCase()))
                  .toList();
              return RefreshIndicator(
                onRefresh: () async => _reload(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final m = list[i];
                    final badge = _badge(m);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: kCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: kBorder),
                      ),
                      child: ListTile(
                        leading: Avatar(
                            url: m['avatar_url'] as String?,
                            name: '${m['name']}'),
                        title: Row(children: [
                          Flexible(child: Text('${m['name']}')),
                          if (badge != null) ...[
                            const SizedBox(width: 6),
                            Icon(badge, size: 16, color: kPurple),
                          ],
                        ]),
                        subtitle: Text('${m['rank']}',
                            style: TextStyle(
                                color: m['grp'] == 'Leadership'
                                    ? kPurple
                                    : kMuted)),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => MemberEditPage(profile: m)));
                          _reload();
                        },
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- Member edit
class MemberEditPage extends StatefulWidget {
  final Map<String, dynamic> profile;
  const MemberEditPage({super.key, required this.profile});

  @override
  State<MemberEditPage> createState() => _MemberEditPageState();
}

class _MemberEditPageState extends State<MemberEditPage> {
  late final TextEditingController _name =
      TextEditingController(text: '${widget.profile['name']}');
  late final TextEditingController _rank =
      TextEditingController(text: '${widget.profile['rank']}');
  late String _grp = groups.contains(widget.profile['grp'])
      ? widget.profile['grp'] as String
      : 'Operators';
  late bool _admin = widget.profile['is_admin'] == true;
  late String? _avatar = widget.profile['avatar_url'] as String?;
  bool _busy = false;

  String get _id => widget.profile['id'] as String;
  bool get _isSelf => _id == sb.auth.currentUser?.id;
  bool get _canEdit => isAdmin || _isSelf;

  Future<void> _pick() async {
    final x = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 600, imageQuality: 80);
    if (x == null) return;
    setState(() => _busy = true);
    try {
      final bytes = await x.readAsBytes();
      final path = '${_id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await sb.storage.from('avatars').uploadBinary(path, bytes,
          fileOptions: const FileOptions(contentType: 'image/jpeg'));
      setState(() => _avatar = sb.storage.from('avatars').getPublicUrl(path));
    } catch (e) {
      if (mounted) toast(context, '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final data = <String, dynamic>{
        'name': _name.text.trim().isEmpty ? 'Agent' : _name.text.trim(),
        'avatar_url': _avatar,
      };
      if (isAdmin) {
        data['rank'] = _rank.text.trim().isEmpty ? 'Operator' : _rank.text.trim();
        data['grp'] = _grp;
        data['is_admin'] = _admin;
      }
      await sb.from('profiles').update(data).eq('id', _id);
      if (_isSelf) await loadMe();
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (mounted) toast(context, '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove() async {
    if (!await confirm(context, 'Remove this member?')) return;
    try {
      await sb.from('profiles').delete().eq('id', _id);
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      if (mounted) toast(context, '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_canEdit ? 'Edit member' : 'Member')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Stack(
              children: [
                Avatar(url: _avatar, name: _name.text, r: 55),
                if (_canEdit)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: kPurple,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(Icons.photo_camera, size: 18),
                        onPressed: _busy ? null : _pick,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _name,
            enabled: _canEdit,
            decoration: const InputDecoration(
                labelText: 'Name', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _rank,
            enabled: isAdmin,
            decoration: const InputDecoration(
                labelText: 'Rank (e.g. President, Operator)',
                border: OutlineInputBorder()),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            value: _grp,
            decoration: const InputDecoration(
                labelText: 'Group', border: OutlineInputBorder()),
            items: [
              for (final g in groups) DropdownMenuItem(value: g, child: Text(g))
            ],
            onChanged: isAdmin ? (v) => setState(() => _grp = v!) : null,
          ),
          if (isAdmin)
            SwitchListTile(
              title: const Text('Admin'),
              subtitle: const Text('Can edit members, ranks and posts'),
              value: _admin,
              activeColor: kPurple,
              onChanged: (v) => setState(() => _admin = v),
            ),
          const SizedBox(height: 20),
          if (_canEdit)
            FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: kPurple,
                  padding: const EdgeInsets.symmetric(vertical: 14)),
              onPressed: _busy ? null : _save,
              child: _busy
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Save'),
            ),
          if (isAdmin && !_isSelf)
            TextButton.icon(
              onPressed: _remove,
              icon: const Icon(Icons.person_remove, color: Colors.redAccent),
              label: const Text('Remove member',
                  style: TextStyle(color: Colors.redAccent)),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Settings
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Widget _group(String title, List<Widget> children) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 0, 8),
            child:
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          Container(
            decoration: BoxDecoration(
                color: kCard, borderRadius: BorderRadius.circular(14)),
            child: Column(children: children),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Map<String, dynamic>?>(
      valueListenable: me,
      builder: (_, m, __) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _group('Account', [
            ListTile(
              leading: Avatar(
                  url: m?['avatar_url'] as String?,
                  name: '${m?['name'] ?? ''}',
                  r: 18),
              title: Text('${m?['name'] ?? ''}'),
              subtitle: Text(sb.auth.currentUser?.email ?? '',
                  style: const TextStyle(color: kMuted)),
              trailing: const Icon(Icons.chevron_right),
              onTap: m == null
                  ? null
                  : () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => MemberEditPage(profile: m))),
            ),
            if (isAdmin)
              const ListTile(
                leading: Icon(Icons.verified_user, color: kPurple),
                title: Text('You are an admin'),
              ),
          ]),
          _group('About App', [
            const ListTile(
                leading: Icon(Icons.info),
                title: Text('Version'),
                trailing: Text('v1.0.0', style: TextStyle(color: kMuted))),
            ListTile(
              leading: const Icon(Icons.shield),
              title: const Text('About CID'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const AboutPage())),
            ),
          ]),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.redAccent,
              side: const BorderSide(color: Color(0xFF5A1D24)),
              backgroundColor: const Color(0xFF2A1015),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () async {
              await sb.auth.signOut();
              me.value = null;
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (_) => false);
            },
            icon: const Icon(Icons.logout),
            label: const Text('Log Out'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- About
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    Widget row(String l, String r) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l,
                  style: const TextStyle(
                      color: kPurple, fontWeight: FontWeight.w600)),
              Text(r),
            ],
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Center(child: CidLogo(size: 100)),
          const SizedBox(height: 24),
          const Text('About the App',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text(
            'A custom application for the CID team, designed to manage '
            'operations, communicate, and keep our agents connected.',
            style: TextStyle(color: Color(0xFFD0CDE0), height: 1.4),
          ),
          const Divider(height: 32, color: kBorder),
          row('Version', 'v1.0.0'),
          row('Developer', 'CID Team'),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: kPurpleDark, borderRadius: BorderRadius.circular(12)),
            child: const Text('"Together, we are stronger."',
                style: TextStyle(fontStyle: FontStyle.italic)),
          ),
        ],
      ),
    );
  }
}
