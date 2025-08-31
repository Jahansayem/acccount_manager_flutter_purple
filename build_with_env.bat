@echo off
set SUPABASE_URL=https://vudbmzmjaglbqtuwztmw.supabase.co
set SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZ1ZGJtem1qYWdsYnF0dXd6dG13Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTY0MDA5MjMsImV4cCI6MjA3MTk3NjkyM30.CWjf9LoYybUJNeRMRrER2f0eseVHy2ckrInb4IHRRgM
set ONESIGNAL_APP_ID=b5e2944b-51a4-4148-95c7-955c3423cfcb

echo Building Flutter debug APK with environment variables...
flutter build apk --debug --dart-define=SUPABASE_URL=%SUPABASE_URL% --dart-define=SUPABASE_ANON_KEY=%SUPABASE_ANON_KEY% --dart-define=ONESIGNAL_APP_ID=%ONESIGNAL_APP_ID%




