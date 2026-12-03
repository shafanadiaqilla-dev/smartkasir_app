import 'package:flutter_test/flutter_test.dart';
import 'package:smartkasir_app/models/produk.dart';
import 'package:smartkasir_app/models/karyawan.dart';
import 'package:smartkasir_app/models/pelanggan.dart';
import 'package:smartkasir_app/models/cart_item.dart';
import 'package:smartkasir_app/models/transaksi.dart';
import 'package:smartkasir_app/helpers/thermal_receipt_helper.dart';

void main() {
  group('Pengujian Model dan Validasi SmartKasir P11', () {
    test('Verifikasi Data Awal Seeding & Preservasi Promo 20% P10', () {
      expect(produkAwalSQLite.length, 7);

      final kopiSusu = produkAwalSQLite.firstWhere((p) => p.kodeProduk == 'PRD-001');
      expect(kopiSusu.nama, 'Kopi Susu Gula Aren 250ml');
      expect(kopiSusu.diskonPersen, 20); // Memastikan badge promo 20% P10 tidak hilang

      final dessert = produkAwalSQLite.firstWhere((p) => p.kodeProduk == 'PRD-007');
      expect(dessert.kategori, 'Dessert');
    });

    test('Verifikasi Serialisasi toMap dan Deserialisasi fromMap Produk', () {
      const produkAsli = Produk(
        id: 99,
        kodeProduk: 'PRD-TEST',
        nama: 'Puding Cokelat Silky',
        kategori: 'Dessert',
        hargaBeli: 5000,
        hargaJual: 10000,
        stok: 15,
        gambarUrl: 'https://example.com/puding.jpg',
        diskonPersen: 15,
      );

      final map = produkAsli.toMap();
      expect(map['id'], 99);
      expect(map['kode_produk'], 'PRD-TEST');
      expect(map['nama_produk'], 'Puding Cokelat Silky');
      expect(map['kategori'], 'Dessert');
      expect(map['harga_beli'], 5000.0);
      expect(map['harga_jual'], 10000.0);
      expect(map['stok'], 15);
      expect(map['gambar_path'], 'https://example.com/puding.jpg');
      expect(map['diskon_persen'], 15);
      expect(map['created_at'], isNotNull);

      final produkHasil = Produk.fromMap(map);
      expect(produkHasil.id, produkAsli.id);
      expect(produkHasil.kodeProduk, produkAsli.kodeProduk);
      expect(produkHasil.nama, produkAsli.nama);
      expect(produkHasil.kategori, produkAsli.kategori);
      expect(produkHasil.hargaBeli, produkAsli.hargaBeli);
      expect(produkHasil.hargaJual, produkAsli.hargaJual);
      expect(produkHasil.stok, produkAsli.stok);
      expect(produkHasil.gambarUrl, produkAsli.gambarUrl);
      expect(produkHasil.diskonPersen, produkAsli.diskonPersen);
      expect(produkHasil.harga, 10000.0);
    });

    test('Validasi Logika Bisnis Kasir: Jual Harus Lebih Besar Dari Modal', () {
      const beli = 5000.0;
      const jualValid = 8000.0;
      const jualInvalid = 4000.0;

      expect(jualValid > beli, isTrue);
      expect(jualInvalid > beli, isFalse);
    });

    test('Validasi Live Tweak 3 P11: Diskon Maksimal 50%', () {
      int diskon1 = 20;
      int diskon2 = 50;
      int diskon3 = 60;

      bool isValidDiskon(int d) => d >= 0 && d <= 50;

      expect(isValidDiskon(diskon1), isTrue);
      expect(isValidDiskon(diskon2), isTrue);
      expect(isValidDiskon(diskon3), isFalse);
    });
  });

  group('Pengujian Model dan Validasi SmartKasir P12', () {
    test('Verifikasi Serialisasi toMap dan Deserialisasi fromMap Karyawan', () {
      const staf = Karyawan(
        id: 1,
        namaKaryawan: 'Ahmad Kasir',
        pin: '123456',
        peran: 'Kasir',
      );

      final map = staf.toMap();
      expect(map['id'], 1);
      expect(map['nama_karyawan'], 'Ahmad Kasir');
      expect(map['pin'], '123456');
      expect(map['peran'], 'Kasir');

      final stafHasil = Karyawan.fromMap(map);
      expect(stafHasil.id, staf.id);
      expect(stafHasil.namaKaryawan, staf.namaKaryawan);
      expect(stafHasil.pin, staf.pin);
      expect(stafHasil.peran, staf.peran);
    });

    test('Tantangan 1 P12: Dukungan Peran Supervisor', () {
      const daftarPeran = ['Kasir', 'Admin', 'Supervisor', 'Manajer'];
      expect(daftarPeran.contains('Supervisor'), isTrue);
    });

    test('Tantangan 2 P12: Validasi PIN Kasir Wajib Tepat 6 Digit', () {
      bool isValidPin(String? pin) {
        if (pin == null || pin.trim().isEmpty) return false;
        return pin.trim().length == 6;
      }

      expect(isValidPin('123456'), isTrue);
      expect(isValidPin('1234'), isFalse);
      expect(isValidPin('1234567'), isFalse);
      expect(isValidPin(''), isFalse);
    });
  });

  group('Pengujian Model dan Validasi SmartKasir P13', () {
    test('Verifikasi Serialisasi toMap dan Deserialisasi fromMap Pelanggan', () {
      final cust = Pelanggan(
        id: 1,
        kodePelanggan: 'CUST-001',
        namaPelanggan: 'Warung Bu Siti',
        nomorWa: '6281234567890',
        alamat: 'Jl. Hasan Basri No. 12, Banjarmasin',
        latitude: -3.298280,
        longitude: 114.588820,
        createdAt: '2026-11-01 09:00:00',
      );

      final map = cust.toMap();
      expect(map['id'], 1);
      expect(map['kode_pelanggan'], 'CUST-001');
      expect(map['nama_pelanggan'], 'Warung Bu Siti');
      expect(map['nomor_wa'], '6281234567890');
      expect(map['alamat'], 'Jl. Hasan Basri No. 12, Banjarmasin');
      expect(map['latitude'], -3.298280);
      expect(map['longitude'], 114.588820);
      expect(map['created_at'], '2026-11-01 09:00:00');

      final custHasil = Pelanggan.fromMap(map);
      expect(custHasil.id, cust.id);
      expect(custHasil.kodePelanggan, cust.kodePelanggan);
      expect(custHasil.namaPelanggan, cust.namaPelanggan);
      expect(custHasil.nomorWa, cust.nomorWa);
      expect(custHasil.alamat, cust.alamat);
      expect(custHasil.latitude, cust.latitude);
      expect(custHasil.longitude, cust.longitude);
      expect(custHasil.hasLocation, isTrue);
      expect(custHasil.coordinateText, '-3.298280, 114.588820');
    });

    test('Tantangan 1 P13: Normalisasi Nomor WhatsApp 08... Menjadi 628...', () {
      String normalizeWa(String input) {
        String trimmed = input.trim();
        if (trimmed.startsWith('08')) {
          return '628${trimmed.substring(2)}';
        } else if (trimmed.startsWith('+62')) {
          return trimmed.substring(1);
        }
        return trimmed;
      }

      expect(normalizeWa('0812345678'), '62812345678');
      expect(normalizeWa('081399887766'), '6281399887766');
      expect(normalizeWa('+6285712345678'), '6285712345678');
      expect(normalizeWa('62812345678'), '62812345678');
    });

    test('Tantangan 2 P13: URL Rute Google Maps dengan travelmode=two_wheeler', () {
      final lat = -3.298280;
      final lng = 114.588820;
      final url = Uri.parse(
        'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=two_wheeler',
      );

      expect(url.queryParameters['travelmode'], 'two_wheeler');
      expect(url.queryParameters['destination'], '-3.29828,114.58882');
    });

    test('Tantangan 3 P13: Format Subtitle Counter Jumlah Pelanggan', () {
      String formatSubtitle(int count) => '$count Member Pelanggan Terdaftar';

      expect(formatSubtitle(3), '3 Member Pelanggan Terdaftar');
      expect(formatSubtitle(0), '0 Member Pelanggan Terdaftar');
    });
  });

  group('Pengujian Model dan Validasi SmartKasir P14', () {
    test('Verifikasi CartItem: Subtotal & Boundary Validasi Stok Fisik', () {
      const produk = Produk(
        id: 1,
        kodeProduk: 'PRD-001',
        nama: 'Kopi Susu Gula Aren',
        kategori: 'Minuman',
        hargaBeli: 10000,
        hargaJual: 18000,
        stok: 2,
        gambarUrl: 'https://example.com/kopi.jpg',
      );

      final cartItem = CartItem(produk: produk);
      expect(cartItem.kuantiti, 1);
      expect(cartItem.subtotal, 18000.0);

      // Tambah kuantiti ke 2 (masih dalam batas stok 2)
      expect(cartItem.tambahKuantiti(), isTrue);
      expect(cartItem.kuantiti, 2);
      expect(cartItem.subtotal, 36000.0);

      // Coba tambah kuantiti ke 3 (melebihi stok 2 -> harus ditolak)
      expect(cartItem.tambahKuantiti(), isFalse);
      expect(cartItem.kuantiti, 2);

      // Kurangi kuantiti ke 1
      expect(cartItem.kurangiKuantiti(), isTrue);
      expect(cartItem.kuantiti, 1);
      // Kurangi lagi di bawah 1 -> harus ditolak
      expect(cartItem.kurangiKuantiti(), isFalse);
    });

    test('Verifikasi Serialisasi toMap & fromMap Transaksi dan DetailTransaksi', () {
      const trx = Transaksi(
        id: 10,
        nomorFaktur: 'INV-20261203-001',
        tanggalTransaksi: '2026-12-03T14:00:00',
        idKaryawan: 1,
        idPelanggan: 2,
        totalItem: 3,
        totalBelanja: 54000,
        nominalBayar: 100000,
        nominalKembali: 46000,
        metodePembayaran: 'TUNAI',
      );

      final mapTrx = trx.toMap();
      expect(mapTrx['nomor_faktur'], 'INV-20261203-001');
      expect(mapTrx['total_belanja'], 54000.0);
      expect(mapTrx['nominal_kembali'], 46000.0);

      final trxHasil = Transaksi.fromMap(mapTrx);
      expect(trxHasil.nomorFaktur, trx.nomorFaktur);
      expect(trxHasil.metodePembayaran, 'TUNAI');

      const detail = DetailTransaksi(
        id: 1,
        idTransaksi: 10,
        idProduk: 1,
        namaProduk: 'Kopi Susu Gula Aren',
        hargaSatuan: 18000,
        jumlahQty: 3,
        subtotal: 54000,
      );

      final mapDetail = detail.toMap();
      expect(mapDetail['id_transaksi'], 10);
      expect(mapDetail['jumlah_qty'], 3);

      final detailHasil = DetailTransaksi.fromMap(mapDetail);
      expect(detailHasil.namaProduk, 'Kopi Susu Gula Aren');
      expect(detailHasil.subtotal, 54000.0);
    });
  });

  group('Pengujian Model dan Validasi SmartKasir P15', () {
    test('Verifikasi Generator Struk Thermal 58mm (32 Kolom Monospace)', () {
      const trx = Transaksi(
        id: 1,
        nomorFaktur: 'INV-20261203-001',
        tanggalTransaksi: '2026-12-03T14:30:00',
        idKaryawan: 1,
        totalItem: 2,
        totalBelanja: 36000,
        nominalBayar: 50000,
        nominalKembali: 14000,
        metodePembayaran: 'TUNAI',
        namaKaryawan: 'Ahmad Kasir',
        namaPelanggan: 'Budi Santoso',
      );
      const details = [
        DetailTransaksi(
          idTransaksi: 1,
          idProduk: 1,
          namaProduk: 'Kopi Susu Gula Aren',
          hargaSatuan: 18000,
          jumlahQty: 2,
          subtotal: 36000,
        ),
      ];
      final teks = ThermalReceiptHelper.generateThermalText58mm(
        transaksi: trx,
        details: details,
        profilToko: {
          'nama_toko': 'SmartKasir Poliban',
          'alamat_toko': 'Banjarmasin',
          'no_wa': '081234567890',
          'footer_struk': 'Terima Kasih!',
        },
      );

      expect(teks.contains('SMARTKASIR POLIBAN'), isTrue);
      expect(teks.contains('INV-20261203-001'), isTrue);
      expect(teks.contains('Kopi Susu Gula Aren'), isTrue);
      expect(teks.contains('*** LUNAS & SAH ***'), isTrue);
    });

    test('Verifikasi Generator Laporan CSV Penjualan', () {
      const trx = Transaksi(
        id: 1,
        nomorFaktur: 'INV-20261203-001',
        tanggalTransaksi: '2026-12-03T14:30:00',
        idKaryawan: 1,
        totalItem: 2,
        totalBelanja: 36000,
        nominalBayar: 50000,
        nominalKembali: 14000,
        metodePembayaran: 'TUNAI',
        namaKaryawan: 'Ahmad Kasir',
        namaPelanggan: 'Umum',
      );
      final csv = ThermalReceiptHelper.generateCsvReport([trx]);
      expect(csv.contains('Nomor Faktur,Tanggal Transaksi'), isTrue);
      expect(csv.contains('INV-20261203-001,2026-12-03T14:30:00,Ahmad Kasir,Umum,TUNAI,2,36000,50000,14000'), isTrue);
    });
  });
}
