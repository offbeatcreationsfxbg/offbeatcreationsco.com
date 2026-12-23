import { createClient } from 'https://esm.sh/@supabase/supabase-js@2.57.0';
const db=createClient('https://stkhsfxtmeeiepxnzgym.supabase.co','sb_publishable_FKxLA2wuSeEauCYWFx3vJA_mjJ7Az6X');
const categories={"drinkware":"Tumblers & Drinkware","glass":"Glass","crystal":"Crystal","metal":"Metal","wood":"Wood","cutting":"Laser Cutting","leather":"Leather","awards":"Awards","apparel":"Apparel","sublimation":"Sublimation","decals":"Decals & Stickers","gifts":"Gifts"};
const root=document.querySelector('[data-gallery]');
if(root){
 const filter=root.dataset.gallery, category=new URLSearchParams(location.search).get('service');
 let q=db.from('offbeat_gallery_photos').select('photo_path,title,category,description').eq('published',true).order('created_at',{ascending:true}).order('id',{ascending:true});
 if(filter==='first-responder')q=q.eq('first_responder',true);
 if(filter==='featured')q=q.eq('featured',true).limit(6);
 if(filter==='service'){if(!categories[category])q=q.eq('category','__none__');else q=q.eq('category',category);}
 const {data,error}=await q;
 if(filter==='first-responder'){if(error)root.textContent='Unable to load project photos right now. Please try again later.';else if(!data?.length)root.textContent='Check back as we add completed First Responder projects.';}
 if(!error&&data?.length){
 const {data:urls,error:urlError}=await db.storage.from('offbeat-gallery').createSignedUrls(data.map(p=>p.photo_path),3600);
 if(!urlError){
 const byPath=new Map(urls.map(u=>[u.path,u.signedUrl]));const grid=document.createElement('div');grid.style.cssText='display:grid;grid-template-columns:repeat(auto-fit,minmax(min(230px,100%),1fr));gap:18px;margin:20px 0;text-align:left';if(filter==='first-responder')grid.className='responder-gallery'+(data.length===1?' responder-gallery-single':'');
 for(const p of data){const url=byPath.get(p.photo_path);if(!url)continue;const card=document.createElement('article');card.style.cssText='border:1px solid #444;border-radius:6px;overflow:hidden;background:#202020';const img=document.createElement('img');img.src=url;img.alt=p.title;img.loading='lazy';img.style.cssText='display:block;width:100%;aspect-ratio:4/3;object-fit:contain;background:#171717';const body=document.createElement('div');body.style.padding='16px';const h=document.createElement('h3');h.textContent=p.title;const label=document.createElement('small');label.textContent=categories[p.category]||'';const desc=document.createElement('p');desc.textContent=p.description;body.append(h,label,desc);card.append(img,body);grid.append(card)}
 if(grid.childElementCount){root.replaceChildren(grid);root.closest('[data-gallery-section]')?.removeAttribute('hidden');}else if(filter==='first-responder')root.textContent='Project photos are temporarily unavailable.';
 }else if(filter==='first-responder')root.textContent='Project photos are temporarily unavailable.';}
}
