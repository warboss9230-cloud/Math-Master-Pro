# Math Master PRO — Supabase Edition

This package is a Supabase-backed rebuild of the public Math Master PRO game. It keeps the same core flow (player name, class 1–10, 10-question round, timer, result screen, scoreboard, seven-logo-tap admin entry) and replaces the Firebase-labelled backend with Supabase.

## Folder structure
- `index.html` — game screens
- `style.css` — responsive styling
- `script.js` — game, Supabase reads/writes, admin question tools
- `config.js` — paste Supabase URL and public/anon key here
- `supabase/schema.sql` — database tables, trigger and RLS policies
- `questions/class-1.json` … `class-10.json` — 50 starter questions per class
- `sw.js` — basic offline shell cache

## A. Create Supabase project
1. Go to https://supabase.com/dashboard and create a NEW project.
2. Choose a region near your users (India region if offered).
3. Wait until the project is ready.
4. Open Project Settings → API (or Connect). Copy **Project URL** and the **publishable key** (or legacy `anon` public key).
5. Open `config.js`. Replace the two placeholder strings. Do not put a `service_role` or secret key in browser code.

## B. Create database
1. Supabase Dashboard → SQL Editor → New query.
2. Paste all contents of `supabase/schema.sql`.
3. Click Run.
4. Confirm `profiles`, `questions`, and `scores` tables exist.

## C. Create admin login securely
1. Authentication → Users → Add user. Enter your admin email and a strong password; confirm the user if the dashboard asks.
2. Copy that user's UUID from the Users list.
3. In SQL Editor run this command after replacing the UUID:
   `update public.profiles set role='admin' where id='PASTE-ADMIN-USER-UUID';`
4. The game admin panel is opened by tapping the ∑ logo seven times. Login using that email/password.
5. Do not make an admin role editable from the public browser. Do not expose service_role keys.

## D. Load the question banks
The `questions` folder contains 50 starter questions for each class.
1. Sign in to the game admin panel.
2. Select a class.
3. Upload that class's JSON file, e.g. `questions/class-1.json`.
4. Confirm replacement. Repeat for other classes.
The JSON format is an array of `{ "question": "...", "options": ["A","B","C","D"], "answer": 0, "topic": "Addition" }`. `answer` is zero-based (0=A, 1=B, 2=C, 3=D).
You can also upload CSV with columns: `question,option1,option2,option3,option4,answer,topic`.

## E. Publish on GitHub Pages
1. Unzip this folder.
2. Upload the contents (not the enclosing folder) into your repository's `main` branch, replacing old `index.html`, `script.js`, and `style.css`, and adding `config.js`, `sw.js`, `supabase/`, `questions/`.
3. Commit changes.
4. Repository Settings → Pages → Deploy from branch → `main` → `/ (root)` → Save.
5. Open the Pages URL and refresh. Test one class, submit a score, then check the global scoreboard.

## Notes and security
- This static site uses Supabase browser client and the public key; RLS is the security boundary.
- Public users can read active questions and submit leaderboard scores. Admin-only policies protect question insert/update/delete.
- The starter `scores` table intentionally allows public score submissions; for a production competitive leaderboard, add server-side validation/rate limiting to prevent score spoofing.
- The header's best/trophy/match counters are stored on the current device. Global leaderboard scores are stored in Supabase. This starter build does not yet merge per-player trophy totals across devices.
- When no Supabase config or no class questions are available, a local sample question bank is used so the game remains testable.
