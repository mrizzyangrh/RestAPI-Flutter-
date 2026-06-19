import 'package:flutter/material.dart';
import '../models/mahasiswa.dart';
import '../services/api_services.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final nimController = TextEditingController();
  final namaController = TextEditingController();

  List<Mahasiswa> mahasiswaList = [];
  bool isLoading = true;

  // --- PERBAIKAN 1: Deklarasi variabel untuk mode edit ---
  bool isEdit = false;
  int? editId;
  int? selectedID; // Jika nanti digunakan, sudah dideklarasikan

  @override
  void initState() {
    super.initState();
    getData();
  }

  // get data
  Future<void> getData() async {
    setState(() {
      isLoading = true;
    });

    try {
      mahasiswaList = await ApiServices.getMahasiswa();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }

    if (!mounted) return;
    setState(() {
      isLoading = false;
    });
  }

  // --- PERBAIKAN 2: Kode "if(isEdit)" dimasukkan ke fungsi simpan/tambah data ---
  Future<void> tambahData() async {
    if (nimController.text.isEmpty || namaController.text.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data wajib diisi')));
      return;
    }

    // MODE EDIT DATA
    if (isEdit) {
      bool success = await ApiServices.editMahasiswa(
        id: editId!, // Menggunakan '!' karena di dalam mode edit, id pasti ada
        nim: nimController.text,
        nama: namaController.text,
      );

      if (success) {
        setState(() {
          isEdit = false;
          editId = null;
          selectedID = null;
        });

        nimController.clear();
        namaController.clear();
        getData();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data berhasil diubah')));
      }
      return; // Berhenti di sini jika dalam mode edit
    }

    // MODE TAMBAH DATA (Jalan jika isEdit = false)
    int nextId = mahasiswaList.isEmpty 
    ? 1 
    : mahasiswaList.map((m) => m.id).reduce((max, id) => id > max ? id : max) + 1;

    bool success = await ApiServices.tambahMahasiswa(
      id: nextId,
      nim: nimController.text,
      nama: namaController.text,
    );

    if (!mounted) return;

    if (success) {
      nimController.clear();
      namaController.clear();
      getData();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data berhasil disimpan')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal menyimpan')));
    }
  }

  // --- PERBAIKAN 3: Menutup kurung kurawal fungsi konfirmasiHapus yang menggantung ---
  void konfirmasiHapus(int id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Konfirmasi'),
          content: const Text('Apakah anda yakin ingin menghapus data ini?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                hapusData(id);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  // --- PERBAIKAN 4: Perbaikan typo pada .showSnackBar dan SnackBar ---
  Future<void> hapusData(int id) async {
    bool success = await ApiServices.deleteMahasiswa(id);
    if (!mounted) return;
    
    if (success) {
      getData();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data berhasil dihapus')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus data')),
      );
    }
  }

  // edit data
  void editData(Mahasiswa mahasiswa) { // Menambahkan tipe data Mahasiswa agar lebih aman
    setState(() {
      isEdit = true;
      editId = mahasiswa.id;
      nimController.text = mahasiswa.nim;
      namaController.text = mahasiswa.nama;
    });
  }

  @override
  void dispose() {
    nimController.dispose();
    namaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("REST API FLUTTER"),
      ),
      body: RefreshIndicator(
        onRefresh: getData,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: nimController,
                decoration: const InputDecoration(
                  labelText: 'NIM',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: tambahData, 
                  // Mengubah text button secara dinamis sesuai mode
                  child: Text(isEdit ? 'Ubah Data' : 'Simpan'), 
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        itemCount: mahasiswaList.length,
                        itemBuilder: (context, index) {
                          final data = mahasiswaList[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(child: Text('${data.id}')), 
                              title: Text(data.nama),
                              subtitle: Text(data.nim),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () => editData(data),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => konfirmasiHapus(data.id),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              )
            ],
          ),
        ),
      ),
    );
  }
}