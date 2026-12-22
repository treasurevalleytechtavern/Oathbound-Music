begin;
insert into oathbound_music.releases(code,enabled,slug,title,kind,release_at,cover,description,credits,links) values
('001',true,'until-its-gone','Until It’s Gone','EP','2024-09-13 00:00 America/Los_Angeles','/assets/001.jpg',
 'Five songs about the people we lose, the habits we fight, and the moments that pull us back. Oathbound’s debut EP.',null,
 '{"Amazon Music":"https://music.amazon.com/albums/B0DDT5HJXG"}'),
('002',true,'colors-in-grey','Colors In Grey','Album','2026-03-06 00:00 America/Los_Angeles','/assets/002.jpg',
 'From the opening of “Origins” to the last notes of “False Ideals,” nine tracks trace the distance between isolation and connection.',
 '℗ 2026 Eclipse Records',
 '{"Spotify":"https://open.spotify.com/album/744KAclbtOvPHRawHOy1C9","Apple Music":"https://music.apple.com/us/album/colors-in-grey/1842170817","YouTube Music":"https://music.youtube.com/playlist?list=OLAK5uy_mX3NtCciEfpWnJQZXiSWDtOgouXR4NCEM","More platforms":"https://ffm.to/othclr"}')
on conflict do nothing;



insert into oathbound_music.tracks(code,position,title,duration,youtube,video_type,meaning) values
('001',1,'Unexpected Return','4:33','qEUuhpE5Oc8','Official music video','An ex turns up at the door a year after the breakup. Lopez had already made peace with the ending. Now he has to decide whether to reopen it.'),
('001',2,'All for You','4:17','WYcfy0EoGWI','Official music video','Lopez wrote about the strain of caring for someone who feels the same way but won’t acknowledge it.'),
('001',3,'Until It’s Gone','4:49','ZTutelPsG3Q','Official music video','Padgett learned that a friend he’d lost touch with had died. The title track sits with the regret of assuming there would always be another chance to call.'),
('001',4,'Anxiety','4:38','ijemKz7KuAY','Official lyric video','Lopez looks at the dreams he put off because of anxiety and the effort it takes to start pursuing them again.'),
('001',5,'Reflections','4:27','NZNRggJs-so','Official lyric video','Harper looks back on years lost to addiction. He wanted listeners who are still struggling to hear what sobriety made possible for him.'),
('002',1,'Origins','1:31',null,null,null),
('002',2,'Colors in Grey','3:23',null,null,null),
('002',3,'Set Adrift','3:50',null,null,null),
('002',4,'Misunderstood (feat. Everglade)','3:57',null,null,null),
('002',5,'The Masks We Wear','3:28',null,null,null),
('002',6,'Insomniac','3:40','u-2Kbd4l528','Official music video',null),
('002',7,'Searching for an Answer','3:26','l44LKe6pnxc','Official music video',null),
('002',8,'Hold On','4:50',null,null,null),
('002',9,'False Ideals','3:55','_PWGymjTcyw','Official music video',null)
on conflict do nothing;
commit;
