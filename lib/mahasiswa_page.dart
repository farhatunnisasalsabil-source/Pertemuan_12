import 'package:flutter/material.dart';

class MahasiswaPage extends StatefulWidget {
  const MahasiswaPage({super.key});

  @override
  State<MahasiswaPage> createState() => _MahasiswaPageState();
}

class _MahasiswaPageState extends State<MahasiswaPage> {
  final List<Map<String, String>> _daftarMahasiswa = [
    {
      'nim': '240111012',
      'nama': 'Rosita Zeni Saputri',
      'prodi': 'Informatika',
      'fakultas': 'Sains & Teknologi',
      'angkatan': '2024',
      'foto_url': '',
    },
  ];

  Future<void> _tambahMahasiswa() async {
    final hasil = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (context) => const MahasiswaFormPage(),
      ),
    );

    if (hasil != null && mounted) {
      setState(() {
        _daftarMahasiswa.add(hasil);
      });
    }
  }

  void _hapusMahasiswa(int index) {
    setState(() {
      _daftarMahasiswa.removeAt(index);
    });
  }

  Widget _buildAvatar(Map<String, String> mhs) {
    final fotoUrl = (mhs['foto_url'] ?? '').trim();
    final nama = (mhs['nama'] ?? '?').trim();

    final inisial =
        nama.isNotEmpty ? nama[0].toUpperCase() : '?';

    if (fotoUrl.isEmpty) {
      return CircleAvatar(
        radius: 24,
        child: Text(inisial),
      );
    }

    return CircleAvatar(
      radius: 24,
      backgroundColor: Colors.grey.shade200,
      child: ClipOval(
        child: Image.network(
          fotoUrl,
          width: 48,
          height: 48,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Center(child: Text(inisial));
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mahasiswa & Prodi'),
      ),
      body: _daftarMahasiswa.isEmpty
          ? const Center(
              child: Text('Belum ada data mahasiswa'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _daftarMahasiswa.length,
              itemBuilder: (context, index) {
                final mhs = _daftarMahasiswa[index];

                final infoTambahan = [
                  if ((mhs['prodi'] ?? '').isNotEmpty)
                    mhs['prodi']!,
                  if ((mhs['fakultas'] ?? '').isNotEmpty)
                    mhs['fakultas']!,
                  if ((mhs['angkatan'] ?? '').isNotEmpty)
                    'Angkatan ${mhs['angkatan']}',
                ].join(' • ');

                return Card(
                  child: ListTile(
                    leading: _buildAvatar(mhs),
                    title: Text(
                      '${mhs['nama']} (${mhs['nim']})',
                    ),
                    subtitle: Text(infoTambahan),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete),
                      tooltip: 'Hapus mahasiswa',
                      onPressed: () => _hapusMahasiswa(index),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _tambahMahasiswa,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// FORM MAHASISWA

class MahasiswaFormPage extends StatefulWidget {
  const MahasiswaFormPage({super.key});

  @override
  State<MahasiswaFormPage> createState() =>
      _MahasiswaFormPageState();
}

class _MahasiswaFormPageState
    extends State<MahasiswaFormPage> {
  final _formKey = GlobalKey<FormState>();

  final _nimController = TextEditingController();
  final _namaController = TextEditingController();
  final _prodiController = TextEditingController();
  final _fakultasController = TextEditingController();
  final _angkatanController = TextEditingController();
  final _fotoUrlController = TextEditingController();

  @override
  void dispose() {
    _nimController.dispose();
    _namaController.dispose();
    _prodiController.dispose();
    _fakultasController.dispose();
    _angkatanController.dispose();
    _fotoUrlController.dispose();

    super.dispose();
  }

  String? _validasiWajib(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }

    return null;
  }

  String? _validasiAngkatan(String? value) {
    final teks = (value ?? '').trim();

    if (teks.isEmpty) {
      return 'Angkatan wajib diisi';
    }

    final tahun = int.tryParse(teks);

    if (tahun == null || tahun < 1990 || tahun > 2035) {
      return 'Masukkan tahun angkatan yang valid (contoh: 2024)';
    }

    return null;
  }

  String? _validasiFotoUrl(String? value) {
    final url = (value ?? '').trim();

    if (url.isEmpty) {
      return 'URL gambar profil wajib diisi';
    }

    final uri = Uri.tryParse(url);

    final validScheme = uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https');

    if (!validScheme || uri.host.isEmpty) {
      return 'Masukkan URL valid (diawali http:// atau https://)';
    }

    return null;
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(
      context,
      <String, String>{
        'nim': _nimController.text.trim(),
        'nama': _namaController.text.trim(),
        'prodi': _prodiController.text.trim(),
        'fakultas': _fakultasController.text.trim(),
        'angkatan': _angkatanController.text.trim(),
        'foto_url': _fotoUrlController.text.trim(),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final previewUrl = _fotoUrlController.text.trim();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Mahasiswa Prodi'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nimController,
              decoration: const InputDecoration(
                labelText: 'NIM',
              ),
              validator: (v) => _validasiWajib(v, 'NIM'),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _namaController,
              decoration: const InputDecoration(
                labelText: 'Nama',
              ),
              validator: (v) => _validasiWajib(v, 'Nama'),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _prodiController,
              decoration: const InputDecoration(
                labelText: 'Prodi',
              ),
              validator: (v) => _validasiWajib(v, 'Prodi'),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _fakultasController,
              decoration: const InputDecoration(
                labelText: 'Fakultas',
              ),
              validator: (v) => _validasiWajib(v, 'Fakultas'),
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _angkatanController,
              decoration: const InputDecoration(
                labelText: 'Angkatan',
                hintText: 'Contoh: 2024',
              ),
              keyboardType: TextInputType.number,
              validator: _validasiAngkatan,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _fotoUrlController,
              decoration: const InputDecoration(
                labelText: 'URL Gambar Profil',
                hintText: 'https://contoh.com/profil.jpg',
              ),
              keyboardType: TextInputType.url,
              onChanged: (_) => setState(() {}),
              validator: _validasiFotoUrl,
            ),

            if (previewUrl.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Preview Gambar Profil:'),
              const SizedBox(height: 8),

              Center(
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.grey.shade200,
                  child: ClipOval(
                    child: Image.network(
                      previewUrl,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.broken_image,
                          size: 32,
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),

            FilledButton(
              onPressed: _simpan,
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}