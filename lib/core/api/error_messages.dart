import 'package:niscala/core/api/api_failure.dart';

/// The message for an error without a known code. Also the only generic text a
/// screen shows.
const genericErrorMessage = 'Terjadi kesalahan. Coba lagi.';

/// The message for a server that answers but cannot serve requests.
const serviceUnavailableMessage =
    'Layanan sedang tidak tersedia. Coba lagi nanti.';

/// The message for an invitation link that has passed its expiry date. The
/// activation and acceptance screens show it for a link that is checked.
const invitationExpiredMessage =
    'Tautan undangan sudah kedaluwarsa. Minta pemilik kost membuat tautan baru.';

/// The message for an invitation link that has already been used.
const invitationUsedMessage = 'Tautan undangan ini sudah dipakai.';

const _sessionEnded = 'Sesi Anda telah berakhir. Silakan masuk lagi.';

const _unknownField = 'Data tidak valid.';

/// The Indonesian label of each API field that a validation failure can name.
const _fieldLabels = {
  'email': 'Email',
  'password': 'Kata sandi',
  'fullName': 'Nama lengkap',
  'name': 'Nama properti',
  'address': 'Alamat',
  'bankAccount.bankName': 'Nama bank',
  'bankAccount.accountNumber': 'Nomor rekening',
  'bankAccount.accountHolderName': 'Nama pemilik rekening',
  'number': 'Nomor kamar',
  'baseRate': 'Tarif dasar per bulan',
  'lengthM': 'Panjang',
  'widthM': 'Lebar',
  'facilities': 'Fasilitas',
  'phone': 'Nomor telepon',
  'description': 'Keluhan',
  'file': 'Bukti transfer',
  'reason': 'Alasan penolakan',
  'receivedOn': 'Tanggal diterima',
  'installments': 'Jadwal cicilan',
  'amount': 'Jumlah pembayaran',
  'method': 'Metode pembayaran',
  'status': 'Status',
};

const _messages = {
  'INSTALLMENT_REVIEW_FORBIDDEN':
      'Anda hanya dapat melihat permintaan cicilan di properti ini.',
  'INSTALLMENT_PAYMENT_NOT_FOUND': 'Pembayaran cicilan tidak ditemukan.',
  'INSTALLMENT_PLAN_NOT_FOUND': 'Jadwal cicilan belum tersedia.',
  'INSTALLMENT_REQUEST_NOT_FOUND': 'Permintaan cicilan tidak ditemukan.',
  'INSTALLMENT_BILL_NOT_ELIGIBLE': 'Tagihan ini belum dapat dijadikan cicilan. Periksa status pembayaran tagihan.',
  'INSTALLMENT_DUE_DATE_PASSED': 'Usulan memuat tanggal yang sudah lewat. Minta penyewa memperbarui usulan.',
  'INSTALLMENT_PAYMENT_EXCEEDS_BALANCE':
      'Jumlah pembayaran melebihi sisa tagihan.',
  'INSTALLMENT_PAYMENT_NOT_PENDING': 'Bukti transfer ini sudah diperiksa.',
  'INSTALLMENT_PAYMENT_NOT_RECORDED':
      'Pembayaran ini belum tercatat atau sudah dibatalkan.',
  'INSTALLMENT_PLAN_ACTIVE': 'Tagihan ini memiliki jadwal cicilan. Buka detail cicilan untuk melanjutkan.',
  'INSTALLMENT_REQUEST_ALREADY_PENDING':
      'Sudah ada permintaan cicilan yang menunggu keputusan.',
  'INSTALLMENT_REQUEST_NOT_PENDING':
      'Permintaan cicilan ini sudah ditutup atau diputuskan.',
  'INSTALLMENT_REQUEST_STALE':
      'Usulan sudah berubah. Muat ulang sebelum melanjutkan.',
  'INSTALLMENT_SCHEDULE_INVALID': 'Isi minimal dua cicilan dengan tanggal berbeda dan total sesuai sisa tagihan.',
  'NETWORK_ERROR':
      'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
  'INTERNAL_ERROR': 'Terjadi kesalahan pada server. Coba lagi.',
  'INVALID_CREDENTIALS': 'Email atau kata sandi salah.',
  'TOO_MANY_LOGIN_ATTEMPTS':
      'Terlalu banyak percobaan masuk yang gagal. Coba lagi dalam 15 menit.',
  'EMAIL_ALREADY_REGISTERED': 'Email sudah terdaftar.',
  'GOOGLE_TOKEN_INVALID': 'Masuk dengan Google gagal. Coba lagi.',
  'GOOGLE_EMAIL_UNVERIFIED': 'Email akun Google ini belum terverifikasi.',
  'GOOGLE_ACCOUNT_ALREADY_REGISTERED':
      'Akun Google ini sudah terdaftar. Masuk dengan Google.',
  'GOOGLE_ACCOUNT_MISMATCH':
      'Akun Google yang dipilih berbeda dari akun yang terhubung.',
  'GOOGLE_SIGN_IN_UNAVAILABLE': 'Masuk dengan Google belum tersedia.',
  'GOOGLE_ALREADY_LINKED': 'Akun ini sudah terhubung ke Google.',
  'GOOGLE_NOT_LINKED': 'Akun ini belum terhubung ke Google.',
  'PASSWORD_LOGIN_REQUIRED':
      'Masuk dengan email dan kata sandi dulu sebelum menghubungkan Google.',
  'PASSWORD_ALREADY_SET': 'Akun ini sudah punya kata sandi.',
  'ACCOUNT_INACTIVE': 'Akun ini dinonaktifkan. Hubungi admin.',
  'EMAIL_NOT_VERIFIED': 'Email belum diverifikasi.',
  'EMAIL_ALREADY_VERIFIED': 'Email sudah diverifikasi.',
  'VERIFICATION_CODE_INVALID': 'Kode verifikasi salah.',
  'VERIFICATION_CODE_EXPIRED':
      'Kode verifikasi sudah kedaluwarsa. Minta kode baru.',
  'VERIFICATION_CODE_TOO_SOON': 'Tunggu sebentar sebelum meminta kode baru.',
  'PASSWORD_TOO_COMMON': 'Kata sandi terlalu umum. Pilih kata sandi lain.',
  'PASSWORD_INCORRECT': 'Kata sandi salah.',
  'PASSWORD_NOT_SET': 'Akun ini belum memiliki kata sandi.',
  'PASSWORD_RESET_NOT_FOUND': 'Tautan atur ulang tidak ditemukan atau tidak berlaku. Minta tautan baru.',
  'PASSWORD_RESET_USED':
      'Tautan atur ulang ini sudah dipakai atau diganti. Minta tautan baru.',
  'PASSWORD_RESET_EXPIRED':
      'Tautan atur ulang sudah kedaluwarsa. Minta tautan baru.',
  'REAUTHENTICATION_REQUIRED': 'Masukkan kata sandi Anda untuk melanjutkan.',
  'PROPERTY_NAME_TAKEN': 'Nama properti sudah dipakai.',
  'PROPERTY_LIMIT_REACHED':
      'Batas jumlah properti pada paket Anda sudah tercapai.',
  'PROPERTY_READ_ONLY':
      'Properti ini hanya bisa dilihat karena paket Anda diturunkan.',
  'PROPERTY_NOT_FOUND': 'Properti tidak ditemukan.',
  'ROOM_NUMBER_TAKEN': 'Nomor kamar sudah dipakai.',
  'ROOM_LIMIT_REACHED': 'Batas jumlah kamar pada paket Anda sudah tercapai.',
  'ROOM_READ_ONLY':
      'Kamar ini hanya bisa dilihat karena paket Anda diturunkan.',
  'ROOM_HAS_ACTIVE_LEASE': 'Kamar ini masih memiliki masa sewa aktif. Akhiri masa sewa terlebih dahulu.',
  'PROPERTY_HAS_ACTIVE_LEASE': 'Masih ada masa sewa aktif di properti ini. Akhiri semua masa sewa terlebih dahulu.',
  'ROOM_NOT_FOUND': 'Kamar tidak ditemukan.',
  'ROOM_NOT_VACANT': 'Kamar sudah terisi.',
  'RESOURCE_VERSION_CONFLICT': 'Data ini sudah diubah oleh pengguna lain. Perubahan Anda belum tersimpan.',
  'TENANT_NOT_FOUND': 'Penyewa tidak ditemukan.',
  'SESSION_NOT_FOUND': 'Perangkat ini sudah keluar atau tidak ditemukan.',
  'SESSION_IS_CURRENT':
      'Perangkat yang sedang dipakai keluar lewat tombol Keluar.',
  'CURRENT_PASSWORD_INCORRECT': 'Kata sandi saat ini salah.',
  'PASSWORD_UNCHANGED': 'Kata sandi baru harus berbeda dari yang sekarang.',
  'TOO_MANY_ATTEMPTS':
      'Terlalu banyak percobaan. Coba lagi beberapa menit lagi.',
  'MANAGER_NOT_FOUND': 'Pengelola tidak ditemukan.',
  'MANAGER_NAME_NOT_EDITABLE':
      'Nama Pengelola yang sudah aktif tidak dapat diubah.',
  'MANAGER_ALREADY_ACTIVE':
      'Pengelola ini sudah aktif, tautan undangan tidak diperlukan.',
  'INVITATION_NOT_FOUND': 'Undangan tidak ditemukan. Periksa tautan Anda.',
  'INVITATION_EXPIRED': invitationExpiredMessage,
  'INVITATION_USED': invitationUsedMessage,
  'INVITATION_ROLE_MISMATCH':
      'Undangan ini untuk peran lain. Akun Anda tidak dapat menerimanya.',
  'TENANT_NAME_NOT_EDITABLE':
      'Nama penyewa yang sudah aktif mengikuti akunnya dan tidak bisa diubah.',
  'TENANT_ALREADY_ACTIVE': 'Penyewa sudah mengaktifkan akunnya, jadi tautan undangan tidak diperlukan lagi.',
  'NOTIFICATION_NOT_FOUND': 'Notifikasi tidak ditemukan.',
  'NOTIFICATION_CATEGORIES_INVALID': 'Pengaturan notifikasi tidak sesuai dengan peran Anda. Muat ulang dan coba lagi.',
  'OWNER_HAS_ACTIVE_LEASE':
      'Pemilik ini masih memiliki properti dengan masa sewa aktif.',
  'TENANT_HAS_ACTIVE_LEASE':
      'Penyewa ini masih punya sewa aktif. Akhiri sewa itu lebih dulu.',
  'SUBSCRIPTION_AUTO_RENEWING':
      'Langganan Google Play masih berjalan otomatis. Batalkan langganan di '
      'Google Play lebih dulu.',
  'SUBSCRIPTION_NOT_AN_UPGRADE':
      'Paket yang dipilih harus lebih tinggi dari paket Anda saat ini.',
  'SUBSCRIPTION_NOT_A_DOWNGRADE':
      'Paket tujuan harus lebih rendah dari paket Anda saat ini.',
  'KEPT_PROPERTIES_INVALID':
      'Pilihan properti tidak sesuai dengan paket tujuan.',
  'KEPT_ROOMS_INVALID': 'Pilihan kamar tidak sesuai dengan paket tujuan.',
  'SUBSCRIPTION_ORDER_NOT_FOUND': 'Pesanan langganan tidak ditemukan.',
  'SUBSCRIPTION_ORDER_CLOSED':
      'Pesanan ini sudah ditutup. Buat pesanan baru untuk membayar.',
  'PURCHASE_TOKEN_IN_USE': 'Pembelian ini sudah dipakai oleh akun lain.',
  'PURCHASE_TOKEN_INVALID':
      'Google Play tidak mengenali pembelian ini. Coba bayar lagi.',
  'PURCHASE_PRODUCT_MISMATCH': 'Paket yang dibeli tidak sesuai dengan pesanan.',
  'GOOGLE_PLAY_UNREACHABLE':
      'Google Play sedang tidak dapat dijangkau. Coba lagi nanti.',
  'MANAGER_ALREADY_ADDED': 'Anda sudah menjadi pengelola untuk pemilik ini.',
  'NO_ACTIVE_LEASE':
      'Anda belum memiliki masa sewa aktif. Hubungi pengelola kost.',
  'USER_ACCOUNT_NOT_FOUND': 'Akun pengguna tidak ditemukan.',
  'USER_ACCOUNT_DELETED': 'Akun ini sudah dihapus.',
  'CANNOT_MODIFY_OWN_ACCOUNT':
      'Anda tidak dapat menonaktifkan akun Anda sendiri.',
  'EMAIL_CHANGE_NOT_FOUND': 'Tautan tidak ditemukan atau tidak valid.',
  'EMAIL_CHANGE_USED': 'Tautan ini sudah digunakan.',
  'EMAIL_CHANGE_EXPIRED':
      'Tautan sudah kedaluwarsa. Minta admin mengirim ulang.',
  'COMPLAINT_NOT_FOUND': 'Keluhan tidak ditemukan.',
  'COMPLAINT_WITHDRAWN':
      'Keluhan ini sudah ditarik dan tidak dapat diklasifikasikan.',
  'COMPLAINT_STATUS_NOT_NEXT':
      'Status keluhan sudah diubah oleh pengguna lain.',
  'COMPLAINT_CATEGORY_INVALID':
      'Kategori tidak valid. Pilih kategori dari daftar.',
  'COMPLAINT_NOT_NEW': 'Foto hanya bisa diubah selama keluhan berstatus Baru.',
  'PHOTO_TYPE_INVALID': 'Foto harus JPG atau PNG.',
  'PHOTO_TOO_LARGE': 'Ukuran foto maksimal 5 MB.',
  'PHOTO_NOT_FOUND': 'Foto tidak ditemukan.',
  'RECEIPT_TYPE_INVALID': 'Bukti transfer harus berupa gambar JPG atau PNG.',
  'RECEIPT_TOO_LARGE': 'Ukuran bukti transfer maksimal 5 MB.',
  'RENT_BILL_NOT_UPLOADABLE':
      'Bukti transfer untuk tagihan ini tidak bisa diunggah.',
  'PROPERTY_BANK_ACCOUNT_MISSING': 'Properti ini belum memiliki rekening bank.',
  'RENT_BILL_NOT_FOUND': 'Tagihan tidak ditemukan.',
  'RENT_BILL_NOT_AWAITING_VERIFICATION':
      'Status pembayaran sudah diubah oleh pengguna lain.',
  'RENT_BILL_NOT_PAYABLE':
      'Tagihan ini tidak bisa dibayar tunai karena statusnya sudah berubah.',
  'REASON_REQUIRED': 'Alasan perubahan wajib diisi.',
  'STATUS_UNCHANGED': 'Status baru harus berbeda dari status saat ini.',
  'RECEIVED_ON_IN_FUTURE': 'Tanggal diterima tidak boleh lebih dari hari ini.',
  'RECEIPT_NOT_FOUND': 'Bukti transfer tidak ditemukan.',
  'FORBIDDEN': 'Anda tidak memiliki akses untuk tindakan ini.',
  'ACCESS_TOKEN_INVALID': _sessionEnded,
  'REFRESH_TOKEN_INVALID': _sessionEnded,
};

/// The Indonesian message for an API error code. Unknown codes get the generic
/// message.
String _errorMessage(String code) => _messages[code] ?? genericErrorMessage;

/// The labels of the person form fields on screens where a person is named
/// differently from a property. Passed as the [labels] of [validationMessage]
/// or [errorMessageFor].
const personFormLabels = {'name': 'Nama lengkap'};

/// The label of the photo file on screens that show a complaint photo, so a
/// validation failure on the file reads "Foto tidak valid.". Passed as the
/// [labels] of [errorMessageFor].
const photoFormLabels = {'file': 'Foto'};

/// The Indonesian message for a validation failure on [field], such as
/// "Email tidak valid.". [labels] replaces the label of a known field, for a
/// screen that shows the field under another name. A null or unknown field
/// gets a plain message.
String validationMessage(String? field, {Map<String, String>? labels}) {
  if (field == null || !_fieldLabels.containsKey(field)) {
    return _unknownField;
  }
  return '${labels?[field] ?? _fieldLabels[field]} tidak valid.';
}

/// The Indonesian message for an error caught by a screen. A validation
/// failure gets the message of its field, with [labels] applied. Anything
/// other than an [ApiFailure] gets the generic message.
String errorMessageFor(Object error, {Map<String, String>? labels}) {
  if (error is! ApiFailure) return genericErrorMessage;
  if (error.code == 'VALIDATION_FAILED') {
    return validationMessage(error.field, labels: labels);
  }
  return _errorMessage(error.code);
}
