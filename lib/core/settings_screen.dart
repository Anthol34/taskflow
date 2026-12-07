import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'user_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _controller = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefsController = context.read<UserPreferencesController>();
    if (!prefsController.isLoaded) {
      await prefsController.load();
    }
    if (!mounted) return;
    setState(() {
      _controller.text = prefsController.userName;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      setState(() {
        _errorText = 'Ingresa un nombre para guardar.';
      });
      return;
    }

    setState(() {
      _saving = true;
      _errorText = null;
    });

    await context.read<UserPreferencesController>().saveName(name);
    if (!mounted) return;

    setState(() {
      _saving = false;
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Nombre guardado')));
  }

  @override
  Widget build(BuildContext context) {
    final prefsController = context.watch<UserPreferencesController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Configuración'), centerTitle: true),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _controller,
                  enabled: !_saving,
                  decoration: InputDecoration(
                    labelText: 'Tu nombre',
                    hintText: 'Ej. Anthony',
                    errorText: _errorText,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _saving ? null : _save,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(_saving ? 'Guardando...' : 'Guardar'),
                ),
                const SizedBox(height: 24),
                SwitchListTile(
                  title: const Text('Modo oscuro'),
                  subtitle: const Text(
                    'Conserva el tema visual al reiniciar la app',
                  ),
                  secondary: const Icon(Icons.dark_mode_outlined),
                  value: prefsController.isDarkMode,
                  onChanged: (value) {
                    context.read<UserPreferencesController>().setDarkMode(
                      value,
                    );
                  },
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Las preferencias se almacenan localmente en el dispositivo y no representan una sesión autenticada ni guardan credenciales.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
