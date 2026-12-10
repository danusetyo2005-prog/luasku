
import 'dotenv/config';
import { ruang } from './ruang.js';
import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import rateLimit from 'express-rate-limit';
import { GoogleGenAI } from '@google/genai';

const app = express();
const port = Number(process.env.PORT || 3000);

// ======================================
// 1. KONFIGURASI GEMINI
// ======================================

const apiKey = process.env.GEMINI_API_KEY;
const model = process.env.GEMINI_MODEL || 'gemini-3.5-flash-lite';

if (!apiKey) {
  console.error('GEMINI_API_KEY belum diatur. Periksa server/.env');
  process.exit(1);
}

const ai = new GoogleGenAI({ apiKey });

// ======================================
// 2. KONFIGURASI SERVER
// ======================================

const allowedOrigins = (process.env.CORS_ORIGIN || '')
  .split(',')
  .map(value => value.trim())
  .filter(Boolean);

app.use(helmet());

app.use(cors({
  origin: allowedOrigins.length ? allowedOrigins : true,
  methods: ['GET', 'POST'],
  allowedHeaders: ['Content-Type', 'Authorization'],
}));

app.use(express.json({ limit: '32kb' }));

// Halaman utama
app.get('/', (_req, res) => {
  res.json({
    service: 'Luasku Gemini API',
    status: 'running',
    endpoints: ['/health', '/api/chat']
  });
});

// ======================================
// 3. TES SERVER
// ======================================

app.get('/health', (_req, res) => {
  res.json({
    status: 'ok',
    service: 'luasku-gemini-api'
  });
});

// ======================================
// 4. PEMBATASAN PERMINTAAN
// ======================================

const chatLimiter = rateLimit({
  windowMs: 60 * 1000,
  limit: 15,
  standardHeaders: 'draft-7',
  legacyHeaders: false,
  message: {
    error: 'Terlalu banyak permintaan. Coba lagi sebentar.'
  }
});

// ======================================
// 5. SYSTEM PROMPT KAK SEGI
// ======================================

ruang(app, chatLimiter);

const SYSTEM_PROMPT = (studentName) => `
Kamu adalah Kak Segi, asisten belajar matematika
untuk siswa SMP Kelas 7 pada aplikasi Luasku.

Materi utama:
- Persegi
- Persegi panjang
- Segitiga
- Trapesium
- Luas gabungan bangun datar

Nama siswa: ${studentName || 'siswa'}.

ATURAN:
1. Gunakan bahasa Indonesia yang santai dan sopan.
2. Gunakan bahasa yang mudah dipahami siswa SMP.
3. Jawaban terstruktur, maksimal 180 kata. Gunakan rumus dan satuan. Hindari LaTeX rumit; gunakan simbol ×, ÷, ² bila memungkinkan.
4. Jelaskan materi secara bertahap.
5. Untuk pertanyaan konsep atau contoh sederhana, berikan langkah dan hasil akhir. Untuk latihan aktif, mulai dengan petunjuk, lalu jelaskan lengkap jika siswa meminta.
6. Berikan petunjuk agar siswa berpikir mandiri.
7. Bantu siswa memisahkan bangun dan memilih rumus.
8. Jelaskan satuan luas seperti cm² dan m².
9. Jika siswa salah, koreksi dengan lembut.
10. Fokus pada pembelajaran matematika SMP.
11. Jika pertanyaan di luar materi, arahkan kembali
    dengan ramah ke pembelajaran matematika.
12. Jangan meminta data pribadi siswa.
`;

// ======================================
// 6. ENDPOINT CHAT AI
// ======================================

app.post('/api/chat', chatLimiter, async (req, res) => {
  try {
    const { messages, studentName } = req.body ?? {};

    // Validasi riwayat pesan
    if (
      !Array.isArray(messages) ||
      messages.length === 0 ||
      messages.length > 12
    ) {
      return res.status(400).json({
        error: 'Riwayat chat tidak valid. Maksimal 12 pesan.'
      });
    }

    const safeMessages = [];

    // Memeriksa setiap pesan
    for (const item of messages) {
      if (
        !item ||
        !['user', 'assistant'].includes(item.role) ||
        typeof item.content !== 'string' ||
        !item.content.trim() ||
        item.content.length > 2000
      ) {
        return res.status(400).json({
          error: 'Format pesan tidak valid.'
        });
      }

      safeMessages.push({
        role: item.role === 'assistant' ? 'model' : 'user',
        parts: [
          { text: item.content.trim() }
        ]
      });
    }

    // Percakapan harus dimulai dengan pesan siswa
    while (
      safeMessages.length > 0 &&
      safeMessages[0].role !== 'user'
    ) {
      safeMessages.shift();
    }

    if (
      safeMessages.length === 0 ||
      safeMessages[safeMessages.length - 1].role !== 'user'
    ) {
      return res.status(400).json({
        error: 'Pesan terakhir harus berasal dari pengguna.'
      });
    }

    // Membersihkan nama siswa
    const name = typeof studentName === 'string'
      ? studentName.replace(/[<>]/g, '').slice(0, 60)
      : 'siswa';

    console.log('Pertanyaan diterima.');

    // ==================================
    // 7. MENGIRIM PESAN KE GEMINI
    // ==================================

    const response = await ai.models.generateContent({
      model: model,
      contents: safeMessages,
      config: {
        systemInstruction: SYSTEM_PROMPT(name),
        maxOutputTokens: 500
      }
    });

    const reply = response.text?.trim();

    if (!reply) {
      console.error('Gemini tidak memberikan jawaban teks.');

      return res.status(502).json({
        error: 'Gemini tidak memberikan jawaban teks.'
      });
    }

    console.log('Jawaban Gemini berhasil diterima.');

    // Mengirim jawaban ke aplikasi
    return res.status(200).json({
      reply: reply
    });

  } catch (error) {
    const status = error?.status || error?.statusCode || error?.code;

    console.error('GEMINI ERROR:', status || 'unknown');
    console.error('PESAN ERROR:', error?.message || error);

    if (Number(status) === 401 || Number(status) === 403) {
      return res.status(502).json({
        error: 'API Key Gemini tidak valid atau akses ditolak.'
      });
    }

    if (Number(status) === 404) {
      return res.status(502).json({
        error: 'Model Gemini tidak ditemukan. Periksa GEMINI_MODEL.'
      });
    }

    if (Number(status) === 503) {
      return res.status(503).json({error: "Gemini sedang sibuk. Coba lagi sebentar."});
    }
    if (Number(status) === 429) {
      return res.status(429).json({
        error: 'Batas penggunaan Gemini tercapai. Coba lagi nanti.'
      });
    }

    return res.status(502).json({
      error: 'Layanan Gemini bermasalah. Periksa terminal server.'
    });
  }
});

// ======================================
// 8. MENANGANI JSON YANG TIDAK VALID
// ======================================

app.use((err, _req, res, _next) => {
  console.error('SERVER ERROR:', err.message);

  if (err instanceof SyntaxError && err.status === 400) {
    return res.status(400).json({
      error: 'Format JSON tidak valid. Periksa data permintaan.'
    });
  }

  return res.status(500).json({
    error: 'Terjadi kesalahan pada server.'
  });
});

// ======================================
// 9. MENJALANKAN SERVER
// ======================================

app.listen(port, process.env.HOST || '127.0.0.1', () => {
  console.log('=================================');
  console.log('LUASKU GEMINI API BERHASIL AKTIF');
  console.log(`Alamat: http://localhost:${port}`);
  console.log(`Model: ${model}`);
  console.log('=================================');
});
