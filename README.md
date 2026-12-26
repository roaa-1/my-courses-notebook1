My Courses Notebook
A Flutter mobile application backed by Supabase that enables university students to manage personal digital notebooks for each course, record lecture notes, track important dates, and interact with an integrated AI assistant powered by Gemini.

Tech Stack
Frontend: Flutter (Dart, Provider for state management)

Backend: Supabase (Auth, PostgreSQL with RLS, Storage, Edge Functions)

AI Integration: Google Gemini API (gemini-3.5-flash-lite) via Supabase Edge Function

Setup Instructions
1. Flutter Frontend
Ensure Flutter SDK is installed on your machine.

Clone or extract the repository and navigate into the project folder.

Install dependencies by running: flutter pub get

Verify your Supabase URL and publishable/anon key in lib/main.dart.

Run the application by running: flutter run

2. Supabase Database & Security
Create a Supabase project.

Run the SQL scripts located in the supabase/ folder in the Supabase SQL Editor:

supabase/schema.sql (creates tables and relationships)

supabase/policies.sql (enables Row Level Security and access policies)

Refer to supabase/er_diagram.png for the database schema diagram and supabase/isolation_test.md for data isolation verification.

3. AI Assistant Edge Function
In your Supabase Dashboard, go to Project Settings → Edge Functions → Secrets (or use the CLI).

Add the following secret:

Name: GEMINI_API_KEY

Value: Your Google Gemini API key (free tier)

Deploy the Edge Function located at supabase/functions/ai-assistant/index.ts under the name ai-assistant.

Ensure GEMINI_API_KEY is never hardcoded in Flutter or committed to version control.