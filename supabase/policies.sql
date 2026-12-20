


-- ============ enable RLS ============
alter table public.profiles enable row level security;
alter table public.courses  enable row level security;
alter table public.entries  enable row level security;

-- ============ grants ============
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.courses to authenticated;
grant select, insert, update, delete on public.entries to authenticated;
grant select, update on public.profiles to authenticated;

-- ============ profiles policies ============
create policy "profiles_select_own" on public.profiles
    for select to authenticated
    using (id = (select auth.uid()));

create policy "profiles_update_own" on public.profiles
    for update to authenticated
    using (id = (select auth.uid()))
    with check (id = (select auth.uid()));

-- ============ courses policies ============
create policy "courses_select_own" on public.courses
    for select to authenticated
    using (user_id = (select auth.uid()));

create policy "courses_insert_own" on public.courses
    for insert to authenticated
    with check (user_id = (select auth.uid()));

create policy "courses_update_own" on public.courses
    for update to authenticated
    using (user_id = (select auth.uid()))
    with check (user_id = (select auth.uid())); 

create policy "courses_delete_own" on public.courses
    for delete to authenticated
    using (user_id = (select auth.uid()));

-- ============ entries policies (ownership through the course) ============
create policy "entries_select_own" on public.entries
    for select to authenticated
    using (exists (
    select 1 from public.courses c
    where c.id = entries.course_id
    and c.user_id = (select auth.uid())
));

create policy "entries_insert_own" on public.entries
    for insert to authenticated
    with check (exists (
    select 1 from public.courses c
    where c.id = entries.course_id
    and c.user_id = (select auth.uid())
));

create policy "entries_update_own" on public.entries
    for update to authenticated
    using (exists (
    select 1 from public.courses c
    where c.id = entries.course_id
    and c.user_id = (select auth.uid())
))
    with check (exists (
    select 1 from public.courses c
    where c.id = entries.course_id
    and c.user_id = (select auth.uid())
));

create policy "entries_delete_own" on public.entries
    for delete to authenticated
    using (exists (
    select 1 from public.courses c
    where c.id = entries.course_id
    and c.user_id = (select auth.uid())
));

-- ============ storage bucket (private, images only, 5 MB) ============
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
    'attachments',
    'attachments',
    false,
    5242880,
    array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do nothing;

-- ============ storage policies ============
-- File path convention: {user_id}/{entry_id}/{filename}
create policy "attachments_select_own" on storage.objects
    for select to authenticated
    using (
    bucket_id = 'attachments'
    and (storage.foldername(name))[1] = (select auth.uid())::text
);

create policy "attachments_insert_own" on storage.objects
    for insert to authenticated
    with check (
    bucket_id = 'attachments'
    and (storage.foldername(name))[1] = (select auth.uid())::text
);

create policy "attachments_update_own" on storage.objects
    for update to authenticated
    using (
    bucket_id = 'attachments'
    and (storage.foldername(name))[1] = (select auth.uid())::text
)
    with check (
    bucket_id = 'attachments'
    and (storage.foldername(name))[1] = (select auth.uid())::text
);

create policy "attachments_delete_own" on storage.objects
    for delete to authenticated
    using (
    bucket_id = 'attachments'
    and (storage.foldername(name))[1] = (select auth.uid())::text
);