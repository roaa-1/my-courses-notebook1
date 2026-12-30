create table public.courses (
    id           uuid primary key default gen_random_uuid(),
    user_id      uuid not null default auth.uid()
            references auth.users(id) on delete cascade,
    name         text not null check (char_length(trim(name)) >= 3),
    code         text not null check (char_length(trim(code)) > 0),
    instructor   text not null default '',
    description  text not null default '',
    color_value  bigint not null default 4282549685,
    created_at   timestamptz not null default now()
);

create table public.notes (
    id               uuid primary key default gen_random_uuid(),
    course_id        uuid not null references public.courses(id) on delete cascade,
    title            text not null check (char_length(trim(title)) > 0),
    content          text not null check (char_length(trim(content)) > 0),
    category         text not null,
    event_date       timestamptz,
    is_bookmarked    boolean not null default false,
    attachment_path  text,
    created_at       timestamptz not null default now(),
    constraint important_date_needs_date
    check (category <> 'importantDate' or event_date is not null)
);

create index courses_user_id_idx  on public.courses (user_id);
create index notes_course_id_idx  on public.notes (course_id);
create index notes_event_date_idx on public.notes (event_date)
where event_date is not null;