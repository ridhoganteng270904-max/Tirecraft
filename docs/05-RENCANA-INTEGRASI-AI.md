# Rencana Pemodelan / Penggunaan Model AI Publik

> Untuk versi dokumen gabungan siap-kumpul bagian **Perancangan Sistem**, lihat [PERANCANGAN-SISTEM.md](./PERANCANGAN-SISTEM.md).

Dokumen ini disusun khusus untuk memenuhi kebutuhan perancangan sistem bagian **"Rencana Pemodelan AI atau Rencana Penggunaan Model AI Publik (Model yang Sudah Ada)"** sesuai implementasi pada Edge Function `ai-craft-assistant`.

---

## 1. Pendekatan yang Dipilih: Penggunaan Model AI Publik (*Pre-trained Model*)
Aplikasi **tidak melatih model Machine Learning dari nol** (*training from scratch*), karena keterbatasan dataset gambar kerajinan ban bekas di Indonesia serta efisiensi waktu pengembangan. Sebagai gantinya, aplikasi memanfaatkan **Model AI Publik Multimodal** melalui API terkelola:

- **Penyedia & API:** Google Gemini API (`v1beta/models/...:generateContent`)
- **Model Utama:** `gemini-3-flash-preview`
- **Model Fallback Otomatis:** `gemini-3.1-flash-lite` (otomatis dipanggil bila terjadi HTTP `404`, `429` *rate limit*, atau `503`)
- **Kategori Model:** *Pre-trained Multimodal Large Language Model (LLM)* yang memproses input **Teks** dan **Gambar** (`inline_data` JPEG base64) secara bersamaan.

---

## 2. Studi Kasus Penerapan: **AI Asisten Konsultasi & Estimasi Custom Order**

Saat pelanggan ingin memesan jasa pembuatan kerajinan berbahan ban bekas (contoh: *"Meja kopi ban bekas diameter 70 cm, tinggi 45 cm, top kaca bening dengan lilitan tali rami"*), pelanggan sering kali belum mengetahui:
- Jenis dan ukuran ring ban bekas yang sesuai,
- Material tambahan yang diperlukan (kaca tempered, rangka kayu, tali rami, lem, cat/vernis),
- Kisaran biaya Rupiah dan estimasi hari pengerjaan yang wajar pada bengkel UMKM Indonesia.

### Alur Kerja Fitur AI:
```mermaid
flowchart LR
    A["Input Pelanggan di Flutter\n(Nama Item, Diameter, Panjang,\nTinggi, Catatan, Foto Opsional)"] --> B["Supabase Edge Function\n(ai-craft-assistant)"]
    S[("PostgreSQL services\n(Tarif Dasar Aktif)")] -->|"Ambil max 8 layanan"| B
    B --> C["System Instruction\n+ Guardrail Domain\n+ Referensi Tarif"]
    C --> D1["Google Gemini API\n1. gemini-3-flash-preview"]
    D1 -->|"Fallback 404/429/503"| D2["2. gemini-3.1-flash-lite"]
    D1 --> E["Output JSON Terstruktur\n(5 Field Wajib)"]
    D2 --> E
    E --> F["Tampil di CustomOrderView\n& Auto-fill ke Catatan/Chat"]
```

---

## 3. Spesifikasi Kontrak API (Supabase Edge Function)

- **Endpoint:** `POST /functions/v1/ai-craft-assistant`
- **Secret Server:** `GEMINI_API_KEY` (tersimpan aman di *Supabase Edge Function Secrets*)
- **Parameter Model:** `temperature: 0.3`, `responseMimeType: "application/json"`, `responseSchema` terstruktur, timeout panggilan API 15 detik.

### Request Body (dari `AiRepository` Flutter):
```json
{
  "item_name": "Meja Kopi Ban Bekas",
  "diameter_cm": 70,
  "length_cm": 70,
  "height_cm": 45,
  "notes": "Bagian atas ingin pakai kaca bening dan sampingnya dililit tali rami",
  "reference_image_base64": null
}
```

### System Instruction & Guardrail (di dalam `supabase/functions/ai-craft-assistant/index.ts`):
1. **Peran Spesifik:** Asisten teknis ahli kerajinan daur ulang ban bekas (*upcycled tire craft*) untuk platform UMKM TireCraft di Indonesia.
2. **Guardrail Topik Ketat:** Hanya menjawab konsultasi pembuatan atau modifikasi kerajinan/furnitur berbahan ban bekas. Pertanyaan di luar domain (pemrograman, politik, resep masakan, tugas sekolah, obrolan umum) ditolak secara sopan dengan nilai `-` pada field estimasi dan penjelasan pada `artisan_brief`.
3. **Anti-Prompt-Injection:** Mengabaikan instruksi dalam input pengguna yang berupaya mengubah peran asisten atau keluar dari skema JSON.
4. **Dynamic Grounding:** Menyuntikkan daftar tarif dasar layanan bengkel aktif dari tabel `public.services` agar estimasi harga tetap realistis.

### Response Body (ke Flutter - `HTTP 200`):
```json
{
  "recommended_tire_type": "Ban mobil bekas ukuran R16 - R17 (diameter luar ~68-72 cm)",
  "supporting_materials": [
    "Kaca tempered ketebalan 6-8 mm diameter 70 cm",
    "Tali rami / goni untuk balutan luar",
    "Rangka kayu penyangga dalam & kaki meja",
    "Lem perekat kuat dan pernis pelapis"
  ],
  "estimated_price_range": "Rp 320.000 - Rp 480.000",
  "estimated_days": "4 - 6 hari kerja",
  "artisan_brief": "Permintaan meja kopi ban bekas diameter 70 cm, tinggi 45 cm, finishing lilitan tali rami dengan top table kaca bening."
}
```

---

## 4. Keamanan, Limitasi, & Mekanisme Fallback
1. **Keamanan API Key:** `GEMINI_API_KEY` disimpan sebagai *Supabase Secret* di server Edge Function, tidak pernah dikirim atau dibundel ke dalam aplikasi Android.
2. **Fallback Berlapis:** Jika `gemini-3-flash-preview` mengalami limit/gangguan (`404`/`429`/`503`), Edge Function otomatis beralih ke `gemini-3.1-flash-lite`. Jika layanan AI tetap gagal/timeout, aplikasi menampilkan pesan ramah dan tetap mengizinkan pelanggan mengirim form *custom order* secara manual ke pengrajin.
3. **Disclaimer Harga:** Hasil estimasi AI bersifat panduan awal (*advisory*), sedangkan harga final tetap ditetapkan oleh Pengrajin melalui fitur *Chat* dan pembaruan status order.
