import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'database_helper.dart';
import 'item.dart';

class CRUD extends StatefulWidget {
  const CRUD({super.key});

  @override
  State<CRUD> createState() => _CRUDState();
}

class _CRUDState extends State<CRUD> {
  final nameController = TextEditingController();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  List<Item> items = [];
  Item? editing;
  bool hideForm = true; 
  String status = 'Akun Pertama'; 
  String tipe = 'Social Media'; 
  final Set<int> visibleIds = {}; 

  @override
  void initState() {
    super.initState();
    loadItems();
  }

  @override
  void dispose() {
    nameController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // READ 
  Future<void> loadItems() async {
    final data = await DatabaseHelper.instance.readAll();
    setState(() => items = data);
  }

  // CREATE & UPDATE 
  Future<void> save() async {
    final name = nameController.text.trim();
    final username = usernameController.text.trim();
    final password = passwordController.text;

    if (name.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama situs dan password wajib diisi')),
      );
      return;
    }

    final item = Item(
      id: editing?.id,
      name: name,
      username: username,
      password: password,
      status: status,
      tipe: tipe,
    );

    if (editing == null) {
      await DatabaseHelper.instance.create(item);
    } else {
      await DatabaseHelper.instance.update(item);
    }

    clearForm();
    loadItems();
  }

  void clearForm() {
    nameController.clear();
    usernameController.clear();
    passwordController.clear();
    setState(() {
      editing = null;
      status = 'Akun Pertama';
      tipe = 'Social Media';
    });
  }

  void edit(Item item) {
    setState(() => editing = item);
    nameController.text = item.name;
    usernameController.text = item.username;
    passwordController.text = item.password;
    setState(() {
      status = item.status;
      tipe = item.tipe;
    });
  }

  // DELETE
  Future<void> delete(Item item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Hapus data?'),
        content: Text('"${item.name}" akan dihapus permanen.'),
        actions: [
          TextButton(
            style: TextButton.styleFrom(foregroundColor: const Color(0xFF9A9A9A)),
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE57373),
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await DatabaseHelper.instance.delete(item.id!);
      if (editing?.id == item.id) clearForm();
      loadItems();
    }
  }

  void copyPassword(Item item) {
    Clipboard.setData(ClipboardData(text: item.password));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Password disalin')),
    );
  }

  // TAMPILAN
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF000000),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF4DA3FF)),
        title: const Text(
          'Data Akun',
          style: TextStyle(fontWeight: FontWeight.w600, color: Color(0xFFEDEDED)),
        ),
      ),
      body: Container(
        color: const Color(0xFF000000),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // FORM 
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF121212),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0x0DFFFFFF)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    editing == null ? 'Tambah Akun' : 'Edit Akun',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFEDEDED),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama situs (misal: Gmail)',
                      prefixIcon: Icon(Icons.language_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Username / email',
                      prefixIcon: Icon(Icons.person_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    obscureText: hideForm,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.key_rounded),
                      suffixIcon: IconButton(
                        icon: Icon(
                          hideForm ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                        ),
                        onPressed: () => setState(() => hideForm = !hideForm),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    key: ValueKey('tipe$tipe'),
                    value: tipe,
                    dropdownColor: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(16),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFF4DA3FF),
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Tipe akun',
                      prefixIcon: Icon(Icons.category_rounded),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Game', child: Text('Game')),
                      DropdownMenuItem(value: 'Social Media', child: Text('Social Media')),
                    ],
                    onChanged: (v) => setState(() => tipe = v!),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    key: ValueKey('status$status'),
                    value: status,
                    dropdownColor: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(16),
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFF4DA3FF),
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Status akun',
                      prefixIcon: Icon(Icons.layers_rounded),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'Akun Pertama', child: Text('Akun Pertama')),
                      DropdownMenuItem(value: 'Akun Kedua', child: Text('Akun Kedua')),
                    ],
                    onChanged: (v) => setState(() => status = v!),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFEDEDED),
                              foregroundColor: const Color(0xFF000000),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: save,
                            icon: Icon(
                              editing == null ? Icons.add_rounded : Icons.check_rounded,
                              color: const Color(0xFF2F8CFF),
                            ),
                            label: Text(editing == null ? 'Tambah' : 'Update'),
                          ),
                        ),
                      ),
                      if (editing != null) ...[
                        const SizedBox(width: 10),
                        SizedBox(
                          height: 50,
                          child: TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFF9A9A9A),
                              backgroundColor: const Color(0xFF1A1A1A),
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: clearForm,
                            child: const Text('Batal'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // JUDUL DAFTAR 
            Row(
              children: [
                const Text(
                  'Tersimpan',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFEDEDED),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${items.length}',
                    style: const TextStyle(color: Color(0xFF9A9A9A), fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // DAFTAR DATA 
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  children: [
                    Icon(Icons.inbox_rounded, size: 48, color: Color(0xFF4DA3FF)),
                    SizedBox(height: 8),
                    Text(
                      'Belum ada data',
                      style: TextStyle(color: Color(0xFF9A9A9A)),
                    ),
                  ],
                ),
              )
            else
              ...items.map((item) {
                final shown = visibleIds.contains(item.id);
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF121212),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: editing?.id == item.id
                          ? const Color(0x66FFFFFF)
                          : const Color(0x0DFFFFFF),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF1E1E1E),
                            ),
                            child: const Icon(
                              Icons.key_rounded,
                              size: 22,
                              color: Color(0xFF4DA3FF),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFFEDEDED),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.username.isEmpty ? '-' : item.username,
                                  style: const TextStyle(
                                    color: Color(0xFF9A9A9A),
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF1E1E1E),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            item.tipe == 'Game'
                                                ? Icons.sports_esports_rounded
                                                : Icons.public_rounded,
                                            size: 14,
                                            color: const Color(0xFF4DA3FF),
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            item.tipe,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFFD6D6D6),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF1E1E1E),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            item.status == 'Akun Pertama'
                                                ? Icons.looks_one_rounded
                                                : Icons.looks_two_rounded,
                                            size: 14,
                                            color: const Color(0xFF4DA3FF),
                                          ),
                                          const SizedBox(width: 5),
                                          Text(
                                            item.status,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFFD6D6D6),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 250),
                                  child: Text(
                                    shown ? item.password : '••••••••••',
                                    key: ValueKey(shown),
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 14,
                                      color: Color(0xFFBDBDBD),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              shown ? Icons.visibility_off_rounded : Icons.visibility_rounded,
                              size: 20,
                              color: const Color(0xFF4DA3FF),
                            ),
                            onPressed: () => setState(() {
                              shown ? visibleIds.remove(item.id) : visibleIds.add(item.id!);
                            }),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(
                              Icons.copy_rounded,
                              size: 20,
                              color: Color(0xFF4DA3FF),
                            ),
                            onPressed: () => copyPassword(item),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(
                              Icons.edit_rounded,
                              size: 20,
                              color: Color(0xFF4DA3FF),
                            ),
                            onPressed: () => edit(item),
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: const Icon(
                              Icons.delete_rounded,
                              size: 20,
                              color: Color(0xFFE57373),
                            ),
                            onPressed: () => delete(item),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}