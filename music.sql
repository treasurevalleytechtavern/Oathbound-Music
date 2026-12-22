begin;
create schema if not exists oathbound_music;
revoke all on schema oathbound_music from public, anon, authenticated;

create table if not exists oathbound_music.releases (
  code text primary key check (code ~ '^[0-9]{3}$'),
  slug text unique check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$' and slug ~ '[a-z]'),
  title text,
  kind text not null default 'EP',
  enabled boolean not null default false,
  teaser text,
  announce_at timestamptz,
  announcement text,
  release_at timestamptz,
  cover text,
  presave text,
  description text,
  credits text,
  links jsonb not null default '{}' check (jsonb_typeof(links)='object'),
  check (announce_at is null or (release_at is not null and announce_at <= release_at)),
  check (release_at is null or (slug is not null and nullif(trim(title),'') is not null))
);
create table if not exists oathbound_music.tracks (
  code text references oathbound_music.releases,
  position integer check (position > 0),
  title text not null,
  duration text,
  lyrics text,
  meaning text,
  listen text,
  youtube text check (youtube ~ '^[a-zA-Z0-9_-]{11}$'),
  video_type text default 'Official music video',
  video_at timestamptz,
  primary key(code, position)
);
alter table oathbound_music.releases enable row level security;
alter table oathbound_music.tracks enable row level security;
revoke all on all tables in schema oathbound_music from public, anon, authenticated;

-- Only expose fields approved for the current phase. No caller-provided clock.
create or replace function public.oathbound_music_v1(route text default '')
returns jsonb language sql stable security definer set search_path = '' as $$
with eligible as (
  select r.*, case when release_at <= now() then 'released'
                   when announce_at <= now() then 'announced'
                   else 'teaser' end as phase
  from oathbound_music.releases r where enabled
), pages as (
  select code, release_at, jsonb_build_object('code',code,'phase',phase) ||
    case when phase='teaser' then jsonb_build_object('message',teaser)
    else jsonb_build_object('title',title,'kind',kind,'cover',cover,
      'date',(release_at at time zone 'America/Los_Angeles')::date,
      'releaseAt',release_at,
      'message',case when phase='released' then description else announcement end,
      'slug',case when phase='released' then slug end,
      'links',case when phase='released' then links
                   when presave is not null then jsonb_build_object('Pre-save',presave)
                   else '{}'::jsonb end) end ||
    case when route='' or phase='teaser' then '{}'::jsonb else
    jsonb_build_object('credits',case when phase='released' then credits end,
      'tracks',coalesce((
        select jsonb_agg(jsonb_build_object('position',t.position,'title',t.title) ||
          case when phase='released' then jsonb_build_object('duration',t.duration,
            'lyrics',t.lyrics,'meaning',t.meaning,'listen',t.listen) else '{}'::jsonb end ||
          case when coalesce(t.video_at,r.release_at)<=now() and t.youtube is not null
            then jsonb_build_object('youtube',t.youtube,'videoType',t.video_type)
            else '{}'::jsonb end order by t.position)
        from oathbound_music.tracks t where t.code=r.code
          and (phase='released' or (t.youtube is not null and t.video_at<=now()))
      ),'[]'::jsonb)) end as data
  from eligible r where (route='' and phase<>'teaser')
    or (route=code and (phase<>'teaser' or nullif(trim(teaser),'') is not null))
    or (phase='released' and route=slug)
)
select coalesce(jsonb_agg(jsonb_strip_nulls(data) order by release_at desc,code desc),'[]'::jsonb)
from pages;
$$;
revoke all on function public.oathbound_music_v1(text) from public;
grant execute on function public.oathbound_music_v1(text) to anon, authenticated;
commit;
