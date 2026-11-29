import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Penerjemah error teknis (Supabase/Jaringan) ke Bahasa Indonesia yang ramah pengguna awam.
class ErrorMapper {
  ErrorMapper._();

  static String parse(Object error) {
    if (error is AuthException) {
      final msg = error.message.toLowerCase();
      if (msg.contains('invalid login credentials')) {
        return 'Email atau kata sandi salah.';
      }
      if (msg.contains('email not confirmed')) {
        return 'Email belum diverifikasi. Periksa kotak masuk Anda.';
      }
      if (msg.contains('user already registered') ||
          msg.contains('already exists')) {
        return 'Email sudah terdaftar. Silakan masuk.';
      }
      if (msg.contains('password should be at least')) {
        return 'Kata sandi minimal 6 karakter.';
      }
      if (msg.contains('invalid email')) {
        return 'Format email tidak valid.';
      }
      if (msg.contains('rate limit')) {
        return 'Terlalu banyak percobaan. Tunggu beberapa saat lalu coba lagi.';
      }
      return error.message;
    }

    if (error is PostgrestException) {
      if (error.code == '23505') {
        return 'Data sudah ada sebelumnya.';
      }
      if (error.code == '42501') {
        return 'Anda tidak memiliki izin untuk melakukan aksi ini.';
      }
      if (error.code == '23503') {
        return 'Data terkait tidak ditemukan atau sedang digunakan.';
      }
      return 'Gagal memproses data. Silakan coba lagi.';
    }

    if (error is StorageException) {
      final msg = error.message.toLowerCase();
      if (msg.contains('payload too large') || msg.contains('size')) {
        return 'Ukuran file terlalu besar. Maksimal 5 MB untuk foto atau 15 MB untuk video.';
      }
      return 'Gagal mengunggah media. Pastikan ukuran file wajar dan koneksi stabil.';
    }

    if (error is FunctionException) {
      return 'Layanan estimasi AI belum tersedia saat ini. Silakan konsultasi via Chat.';
    }

    if (error is TimeoutException) {
      return 'Waktu koneksi habis. Periksa jaringan internet Anda.';
    }

    final raw = error.toString().toLowerCase();
    if (raw.contains('functions') || raw.contains('failed to fetch')) {
      return 'Layanan estimasi AI belum tersedia saat ini. Silakan konsultasi via Chat.';
    }
    if (raw.contains('socketexception') ||
        raw.contains('failed host lookup') ||
        raw.contains('network') ||
        raw.contains('xmlhttprequest')) {
      return 'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.';
    }

    final cleaned = error.toString().replaceFirst('Exception: ', '').trim();
    return cleaned.isEmpty ? 'Terjadi kendala. Silakan coba lagi.' : cleaned;
  }
}
