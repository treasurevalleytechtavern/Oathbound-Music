# Oathbound Music

Server-rendered discography for https://music.oathboundband.com with the tour site's branding and Supabase project. No client secret or build-time release export.

## Setup

1. Review and run [music.sql](music.sql) in the TVTT Supabase SQL Editor as project owner. Keep the oathbound_music schema out of exposed schemas. Only the read function belongs in public. Existing tour tables are untouched.
2. Run [catalog.sql](catalog.sql) to add the first two records. Inserts skip existing keys. Check `select public.oathbound_music_v1('001');` and `select public.oathbound_music_v1('');`. The second should list two releases. Review copy before launch.
3. Connect this repository to Cloudflare Workers with the repository root as project directory, no build step and deploy command `npx wrangler deploy`. Alternatively run that command locally after Cloudflare login. Attach music.oathboundband.com as a Worker custom domain on the band's Cloudflare zone. Only public/ is served as static files. Keep dynamic HTML and sitemap out of cache. GitHub Pages alone cannot execute the Worker.
4. Check /, /001, /until-its-gone, /002, /colors-in-grey, /sitemap.xml and a nonexistent route. Both aliases return 200 with the named page as canonical. Only released slugs appear in the sitemap.

## Publishing from Supabase

Use the SQL Editor or Table Editor with the oathbound_music schema. Keep future material out of Git and public asset folders. An unlisted number can be guessed. Never put secrets in teaser text or use it as a private listening room. Use an authenticated preview for confidential materials.

- Leave enabled false for drafts. With enabled true and a teaser, the code alone opens a noindex page. No schedule is required. Without a teaser both paths return 404 before announcement.
- At announce_at the homepage links to the number. The page shows title, cover, announcement, Pacific release date and optional presave URL. The slug still returns 404. Only singles with a YouTube ID and a reached video_at appear.
- At release_at the full page opens on both paths, even if announce_at is unset. The next request picks up changes automatically. Use explicit offsets or named time zones. Display dates use Pacific time. A later video_at delays the video independently. Leave it null to premiere with the record.
- Set enabled false to withdraw both URLs. Existing downloads or copies cannot be recalled.

Example with fictional values, for use in Supabase only. Use HTTPS for external URLs. Use plain text for lyrics and notes. Preserve line breaks with dollar quoting.

```sql
insert into oathbound_music.releases (code,teaser) values ('907','Keep this link.');
update oathbound_music.releases set
  title='Example', slug='example', kind='EP',
  announce_at='2030-04-01 09:00 America/Los_Angeles',
  release_at='2030-05-01 00:00 America/Los_Angeles',
  announcement='Our next EP arrives May 1.',
  cover='https://example.org/cover.jpg', presave='https://example.org/save',
  description='Release notes', credits='Production and artwork credits',
  links='{"Spotify":"https://example.org/listen"}', enabled=true
where code='907';

insert into oathbound_music.tracks (code,position,title,duration,lyrics,meaning)
values ('907',1,'Example song','3:24',$lyrics$First line
Second line$lyrics$,'The story behind the song.');

update oathbound_music.tracks set youtube='abcdefghijk',
  video_type='Official music video', video_at='2030-04-08 09:00 America/Los_Angeles'
where code='907' and position=1;
```

## Local verification

With Node 22+ run `npm install --no-save @electric-sql/pglite@0.3.14` then `node test.mjs`. This runs SQL on disposable PostgreSQL, including anonymous access, scheduling and HTML tests. Set PREVIEW=1 to serve a local sample at http://127.0.0.1:4392/ with a fictional teaser at /907. No live writes.

## Catalog sources

Artwork and video IDs from [Oathbound](https://oathboundband.com/music). Track order, dates and durations from Amazon Music for [Until It's Gone](https://music.amazon.com/albums/B0DDT5HJXG) and [Colors In Grey](https://music.amazon.com/albums/B0FSMZYBDQ). Debut song notes paraphrase [the band's Outburn interview](https://outburn.com/all-features/oathbound-until-its-gone/). Album links also come from the tour archive. Add approved lyrics and remaining notes directly in Supabase. Empty sections stay hidden.
