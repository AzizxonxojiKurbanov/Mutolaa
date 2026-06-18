create table if not exists public.books (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  author text not null,
  narrator text,
  description text,
  genres text[] default '{}',
  cover_path text,
  pdf_path text,
  audio_path text,
  pages int default 0,
  duration text default '',
  rating numeric default 0,
  review_count int default 0,
  progress numeric default 0,
  current_chapter int default 1,
  total_chapters int default 1,
  remaining_time text default '',
  chapters jsonb default '[]'::jsonb,
  created_at timestamptz default now()
);

alter table public.books enable row level security;

drop policy if exists "authenticated users can read books" on public.books;
create policy "authenticated users can read books"
on public.books
for select
to authenticated
using (true);

drop policy if exists "authenticated users can read book files" on storage.objects;
create policy "authenticated users can read book files"
on storage.objects
for select
to authenticated
using (bucket_id = 'Books');

-- Example row after uploading these files into the Books bucket:
--
-- insert into public.books (
--   title,
--   author,
--   narrator,
--   description,
--   genres,
--   cover_path,
--   pdf_path,
--   audio_path,
--   pages,
--   duration
-- ) values (
--   'Test Book',
--   'Test Author',
--   'Test Narrator',
--   'Supabase Storage bilan ulangan test kitob.',
--   array['Fiction'],
--   'books/test-book/cover.jpg',
--   'books/test-book/book.pdf',
--   'books/test-book/audio.mp3',
--   120,
--   '1h 20m'
-- );
