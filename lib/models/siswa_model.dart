class SiswaModel {
  String id;
  String nama;
  String nis;
  String jenisKelamin;
  String alamat;
  String namaOrtu;
  String noHp;
  String kelasId; // relasi ke KelasModel.id

  SiswaModel({
    required this.id,
    required this.nama,
    required this.nis,
    required this.jenisKelamin,
    required this.alamat,
    required this.namaOrtu,
    required this.noHp,
    required this.kelasId,
  });
}

List<SiswaModel> seedSiswa() => [
      SiswaModel(
        id: 'SIS-001',
        nama: 'Ahmad Fauzi',
        nis: '24010001',
        jenisKelamin: 'Laki-laki',
        alamat: 'Jl. Melati No. 3, Babakan Ciparay',
        namaOrtu: 'Bpk. Hasan',
        noHp: '+62 821-1122-3344',
        kelasId: 'KLS-01',
      ),
      SiswaModel(
        id: 'SIS-002',
        nama: 'Dewi Lestari',
        nis: '24010002',
        jenisKelamin: 'Perempuan',
        alamat: 'Jl. Kenanga No. 7, Babakan Ciparay',
        namaOrtu: 'Ibu Yanti',
        noHp: '+62 822-9988-7766',
        kelasId: 'KLS-02',
      ),
    ];
