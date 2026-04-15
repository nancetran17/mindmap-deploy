# Mosaic Team Concerns Mind Map — Deploy Guide

Interactive team mind map with shared backend. New concerns added by any teammate persist for everyone.

## What's in this folder

- `index.html` — the app (single file, no build step).
- `setup.sql` — one-time SQL to set up the Supabase database and seed the 25 offsite concerns.
- `netlify.toml` — tells Netlify to serve the folder as-is.

## One-time setup (about 10 minutes)

### 1. Create a Supabase project

Go to https://supabase.com, sign up (free tier is fine), and create a new project. Remember the database password you set.

### 2. Run the schema

In the Supabase dashboard, open **SQL Editor** (left sidebar), click **New query**, paste the full contents of `setup.sql`, and click **Run**. This creates the `concerns` table, opens it up for team read/write, and seeds the 25 offsite concerns.

### 3. Get your keys and paste them into `index.html`

In Supabase, go to **Project Settings → API**. Copy:

- **Project URL** (looks like `https://abcdxyz.supabase.co`)
- **anon public** key (a long string starting with `eyJ...`)

Open `index.html`, find the `SUPABASE CONFIG` block near the top of the `<script>`, and paste them in:

```js
const SUPABASE_URL      = "https://abcdxyz.supabase.co";
const SUPABASE_ANON_KEY = "eyJhbGciOi...long string...";
```

Save the file.

### 4. Deploy to Netlify

Drag the whole `mindmap-deploy` folder onto https://app.netlify.com/drop. Netlify gives you a public URL. Share it with the team.

To update later, edit files locally and drag the folder again (or connect a Git repo for auto-deploy).

## How it works

- Everyone who opens the link is prompted once for their name (stored in their browser).
- Adding, editing, or deleting a concern writes to Supabase and shows up for everyone within 20 seconds.
- Priority is shown as a tag ("High" = offsite, "Added" = added later).
- Bubble sizes reflect concern counts; intersection badges show multi-bucket concerns.

## Security notes

The table is wide open on purpose so anyone with the link can read and write. The anon key is safe to ship in client code; it only has the permissions granted by the Row Level Security policies. If you later want to lock this down to Mosaic email addresses only, we can add Supabase Auth with a domain restriction and tighten the RLS policies — ping me when you're ready.

## Troubleshooting

- **"Backend not configured" banner** → You haven't pasted your URL and key into `index.html` yet.
- **"Error loading"** → Either the keys are wrong, or you haven't run `setup.sql`. Double-check both.
- **Concerns don't show up for teammates** → Confirm they're on the same Netlify URL, and that 20 seconds have passed since the change. A page refresh also works.
