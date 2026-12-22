import {readFileSync} from 'node:fs'
import assert from 'node:assert/strict'
import {page} from './worker.mjs'
const {PGlite}=await import(process.env.PGLITE || '@electric-sql/pglite')
const db=new PGlite()
await db.exec('create role anon; create role authenticated;')
for(const file of ['music.sql','catalog.sql']) await db.exec(readFileSync(file,'utf8'))
await db.exec("insert into oathbound_music.releases(code,enabled,teaser) values ('907',true,'Sample')")
const feed=async route=>(await db.query('select public.oathbound_music_v1($1) as data',[route])).rows[0].data
const get=route=>page(new Request('https://music.oathboundband.com/'+route),feed)
await db.exec('set role anon')
await assert.rejects(db.query('select * from oathbound_music.releases'))
assert.equal((await feed('')).length,2)
assert.deepEqual(await feed('001'),await feed('until-its-gone'))
assert.equal((await feed('002'))[0].tracks.length,9)
assert.match(await (await get('001')).text(),/canonical" href="https:\/\/music.oathboundband.com\/until-its-gone"/)
assert.equal((await get('907')).headers.get('X-Robots-Tag'),'noindex, nofollow')
assert.deepEqual(Object.keys((await feed('907'))[0]).sort(),['code','message','phase'])
assert.equal((await get('missing')).status,404)
async function edit(sql){await db.exec('reset role; '+sql+'; set role anon')}
await edit(`update oathbound_music.releases set title='Confidential',slug='third',release_at=now()+interval '1 day',
  announce_at=now()-interval '1 day',announcement='News',presave='https://example.org' where code='907';
  insert into oathbound_music.tracks(code,position,title,lyrics,youtube,video_at) values
  ('907',1,'Early','Hidden','aaaaaaaaaaa',now()),('907',2,'Later','<script>','bbbbbbbbbbb',now()+interval '2 days')`)
assert.equal((await get('third')).status,404)
assert.doesNotMatch(await (await get('sitemap.xml')).text(),/third|907/)
const announced=await (await get('907')).text()
assert.match(announced,/News/)
assert.match(announced,/Early/)
assert.doesNotMatch(announced,/Hidden|Later|third/)
await edit("update oathbound_music.releases set release_at=now() where code='907'")
assert.deepEqual(await feed('907'),await feed('third'))
const live=await (await get('third')).text()
assert.match(live,/&lt;script&gt;/)
assert.doesNotMatch(live,/bbbbbbbbbbb|Pre-save/)
assert.match(await (await get('sitemap.xml')).text(),/third/)
console.log('Publication tests passed')
if(process.env.PREVIEW){
  await edit("update oathbound_music.releases set release_at=null,announce_at=null where code='907'")
  const {createServer}=await import('node:http')
  createServer(async(req,res)=>{
    if(/^\/(assets\/[\w.-]+|style.css)$/.test(req.url)){
      res.setHeader('Content-Type',req.url.endsWith('.css')?'text/css':req.url.endsWith('.mp4')?'video/mp4':'image/'+(req.url.endsWith('png')?'png':'jpeg'))
      return res.end(readFileSync('public'+req.url))
    }
    const response=await get(req.url.slice(1))
    res.writeHead(response.status,Object.fromEntries(response.headers))
    res.end(await response.text())
  }).listen(4392,'127.0.0.1')
}else await db.close()
