

-- ============ profiles ============
create table public.profiles (
    id          uuid primary key references auth.users(id) on delete cascade,
    full_name   text,
    avatar_url  text,
    created_at  timestamptz not null default now()
);

-- ============ courses ============
create table public.courses (
    id           uuid primary key default gen_random_uuid(),
    user_id      uuid not null default auth.uid()
            references auth.users(id) on delete cascade,
    name         text not null check (char_length(trim(name)) >= 3),
    code         text not null check (char_length(trim(code)) > 0),
    instructor   text not null check (char_length(trim(instructor)) > 0),
    description  text not null default '',
    color_value  bigint not null,
    created_at   timestamptz not null default now()
);

-- ============ entries ============
create table public.entries (
    id               uuid primary key default gen_random_uuid(),
    course_id        uuid not null references public.courses(id) on delete cascade,
    title            text not null check (char_length(trim(title)) > 0),
    content          text not null check (char_length(trim(content)) > 0),
    type             text not null check (type in (
                    'lectureNote', 'importantDate', 'announcement',
                    'resource', 'generalNote')),
    event_date       timestamptz,
    created_at       timestamptz not null default now(),
    is_bookmarked    boolean not null default false,
    attachment_path  text,
    constraint important_date_needs_date
    check (type <> 'importantDate' or event_date is not null)
);

-- ============ indexes ============
create index courses_user_id_idx    on public.courses (user_id);
create index entries_course_id_idx  on public.entries (course_id);
create index entries_event_date_idx on public.entries (event_date)
where event_date is not null;

-- ============ auto-create profile on signup ============
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
insert into public.profiles (id, full_name)
values (new.id, new.raw_user_meta_data ->> 'full_name');
return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();