alter table public.courses enable row level security;
alter table public.notes   enable row level security;

grant usage on schema public to authenticated;


revoke all privileges on table public.courses, public.notes
    from public, anon, authenticated, service_role;
grant select, insert, update, delete on table public.courses, public.notes
    to authenticated;


create policy "courses_owner" on public.courses
    for all to authenticated
    using (user_id = (select auth.uid()))
    with check (user_id = (select auth.uid()));

-- notes: ownership through the course
create policy "notes_owner" on public.notes
    for all to authenticated
    using (exists (
    select 1 from public.courses c
    where c.id = notes.course_id and c.user_id = (select auth.uid())
))
    with check (exists (
    select 1 from public.courses c
    where c.id = notes.course_id and c.user_id = (select auth.uid())
));

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('attachments', 'attachments', false, 5242880,
        array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

create policy "attachments_select_own" on storage.objects
    for select to authenticated
    using (bucket_id = 'attachments'
        and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "attachments_insert_own" on storage.objects
    for insert to authenticated
    with check (bucket_id = 'attachments'
        and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "attachments_update_own" on storage.objects
    for update to authenticated
    using (bucket_id = 'attachments'
        and (storage.foldername(name))[1] = (select auth.uid())::text)
    with check (bucket_id = 'attachments'
        and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "attachments_delete_own" on storage.objects
    for delete to authenticated
    using (bucket_id = 'attachments'
        and (storage.foldername(name))[1] = (select auth.uid())::text);