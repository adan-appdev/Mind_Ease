import express from "express";
import bodyParser from "body-parser";
import { createClient } from "@supabase/supabase-js";

const app = express();
app.use(bodyParser.json());

// Supabase setup
const supabaseUrl = "https://YOUR_SUPABASE_URL";
const supabaseKey = "YOUR_SUPABASE_ANON_KEY";
const supabase = createClient(supabaseUrl, supabaseKey);

// Tambah mood baru
app.post("/api/mood", async (req, res) => {
  const { user_id, mood, note } = req.body;

  if (!user_id || !mood) {
    return res.status(400).json({ error: "user_id dan mood wajib diisi" });
  }

  const { data, error } = await supabase
    .from("moods")
    .insert([{ user_id, mood, note }])
    .select();

  if (error) return res.status(500).json({ error: error.message });

  res.status(200).json({ message: "Mood berhasil ditambahkan", data });
});

// Ambil riwayat mood user
app.get("/api/mood/:user_id", async (req, res) => {
  const { user_id } = req.params;

  const { data, error } = await supabase
    .from("moods")
    .select("*")
    .eq("user_id", user_id)
    .order("created_at", { ascending: false });

  if (error) return res.status(500).json({ error: error.message });

  res.status(200).json({ data });
});

// Jalankan server
app.listen(3000, () => {
  console.log("Server running on http://localhost:3000");
});
