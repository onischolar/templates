#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let get(k,default:"")=meta.at(k,default:default)
 let has(k)=slots.at(k,default:none) not in (none,[],[ ],"")
 let authors=if meta.is_blind{()}else{meta.authors}
 let song=zh-serif
 let af(a)=a.affiliation_list.map(u=>u.name).filter(n=>n not in ("",none)).dedup()
 let size=12pt
 let leading=8.7pt
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom,footer-descent:25%)
 set text(font:song,size:size,top-edge:size,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:leading,spacing:leading,justify:true)
 let linefield(x,fs:size,where:left,weight:"regular",face:song,gap:leading)=if x not in (none,"",[],[ ]){
  block(width:100%,above:gap,below:gap,align(where,{
   set text(font:face,size:fs,top-edge:fs,bottom-edge:0pt,weight:weight)
   set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:where==left)
   x
  }))
 }

 linefield(meta.title,fs:18pt,weight:"bold",where:center,face:zh-strong,gap:9pt)
 if authors.len()>0{linefield(authors.map(a=>a.name).join("　"),fs:12pt,where:center,face:zh-serif,gap:8pt)}
 if has("abstract"){linefield([#strong[摘要：]#slots.abstract],fs:10.5pt,gap:3pt)}
 if meta.keywords_list.len()>0{linefield([#strong[关键词：]#meta.keywords_list.join("；")],fs:10.5pt,gap:3pt)}
 if get("title_en")!=""{linefield(get("title_en"),face:latin-serif,weight:"bold",fs:12pt,where:center,gap:5pt)}
 if has("abstract-en"){linefield([#strong[Abstract:] #slots.at("abstract-en")],face:latin-serif,fs:10.5pt,gap:3pt)}
 if meta.keywords_en_list.len()>0{linefield([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif,fs:10.5pt,gap:3pt)}
 set heading(numbering:none)
 show heading:set block(sticky:true,above:leading,below:leading)
 show heading:set text(font:zh-strong,size:12pt,weight:"bold")
 show heading:set par(first-line-indent:0pt,justify:false)
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none{link(r.target,r.element.body)}else{r}
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:35%,stroke:.5pt),clearance:10pt,gap:4pt,indent:0pt)
 show footnote.entry:set text(size:9.75pt,top-edge:9.75pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
 show footnote.entry:e=>block(breakable:true,inset:(bottom:12pt),e)
 set figure(numbering:"1",gap:6pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure:set block(above:leading,below:leading)
 show figure.caption:set text(size:10.5pt)
 show figure.caption:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
 set math.equation(numbering:"(1)")
 let entries=slots.at("bib_entries",default:())
 let target(c)={
  if c.func()==link and entries.any(e=>e.target!=none and c.dest==label(e.target)){entries.find(e=>e.target!=none and c.dest==label(e.target)).target}
  else if c.func()==[].func(){c.children.map(target).find(x=>x!=none)}
  else if c.func() in (strong,emph,link){target(c.body)}
  else{none}
 }
 let manualrefs=get("reference_note_ordinals").split("\n").map(x=>x.split("｜")).filter(x=>x.len()>1)
 let overrides=get("reference_text").split("\n").map(x=>x.split("｜")).filter(v=>v.len()==2 and v.first()!="" and v.last()!="")
 let mark(f)={
  counter("taoism-allnote").step()
  context{
   let ordinal=counter("taoism-allnote").get().first()
   let dest=target(f.body)
   let line=manualrefs.find(x=>x.first()==str(ordinal))
   let linked=if dest!=none{(dest,)}else if line!=none and line.slice(1).all(k=>entries.any(e=>e.key==k and e.target!=none)){line.slice(1).map(k=>entries.find(e=>e.key==k).target)}else{()}
   if linked.len()>0{
    for d in linked{
     counter("taoism-note").step()
     context{
      let n=counter("taoism-note").get().first()
      super(link(label("taoism-note-"+str(n)),[#("["+str(n)+"]")]))
      [#metadata((n:n,dest:d,body:f.body)) <taoism-note>]
     }
    }
   }else{
    counter("taoism-note").step()
    context{
      let n=counter("taoism-note").get().first()
      super(link(label("taoism-note-"+str(n)),[#("["+str(n)+"]")]))
      [#metadata((n:n,dest:none,body:f.body)) <taoism-note>]
    }
   }
  }
 }
  let has-note(c)={
    if c.func()==footnote{true}
    else if c.func()==[].func(){c.children.any(has-note)}
    else if c.func() in (list,enum){c.children.any(has-note)}
    else if c.func() in (quote,strong,emph,link,list.item,enum.item){has-note(c.body)}
    else{false}
  }
  let render-endnotes(c)={
    if c.func()==footnote{mark(c)}
    else if c.func()==[].func(){c.children.map(render-endnotes).join()}
    else if not has-note(c){c}
    else if c.func()==quote{quote(block:c.block,render-endnotes(c.body))}
    else if c.func()==strong{strong(render-endnotes(c.body))}
    else if c.func()==emph{emph(render-endnotes(c.body))}
    else if c.func()==link{link(c.dest,render-endnotes(c.body))}
    else if c.func()==list.item{list.item(render-endnotes(c.body))}
    else if c.func()==enum.item{if c.fields().at("number",default:none)==none{enum.item(render-endnotes(c.body))}else{enum.item(c.number,render-endnotes(c.body))}}
    else if c.func()==list{list(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else if c.func()==enum{enum(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else{c}
  }

 render-endnotes(slots.at("body",default:[]))
 if has("appendix"){heading(numbering:none)[附录];render-endnotes(slots.appendix)}
 if not meta.is_blind{
  let afrows=authors.map(a=>[#a.name#if af(a).len()>0{[，#af(a).join("；")]}])
  if afrows.len()>0 or get("author_bio")!="" or get("funding")!="" {
   linefield([\* #if afrows.len()>0{afrows.join("；")}#if get("author_bio")!=""{[。#get("author_bio")]}#if get("funding")!=""{[　基金项目：#get("funding")]}],fs:10.5pt,gap:4pt)
  }
  if get("contact")!=""{linefield([联系方式：#get("contact")],fs:10.5pt,gap:3pt)}
  if has("acknowledgements"){linefield([致谢：#slots.acknowledgements],fs:10.5pt,gap:3pt)}
 }

 context{
  let all=query(<taoism-note>).map(x=>x.value)
  let hand=slots.at("bib_manual", default: [])
  if all.len()>0 or hand not in ([],[ ]) or entries.len()>0{
   linefield([注：],weight:"bold",fs:11pt,where:left,gap:5pt)
   let seen=()
   for occ in all{
    let matching=if occ.dest==none{(occ,)}else{all.filter(x=>x.dest==occ.dest)}
    if occ.dest==none or occ.dest not in seen{
     if occ.dest!=none{seen.push(occ.dest)}
     let e=entries.find(e=>e.target==occ.dest)
     let o=overrides.find(x=>x.first()==(if e==none{str(occ.n)}else{e.key}))
     let b=if o!=none{o.last()}else{
       let bodies=matching.map(x=>x.body).dedup()
       bodies.join([ ])
     }
     block(width:100%,above:3pt,below:3pt,{
      set text(size:10.5pt,font:zh-serif)
      set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
      for q in matching{[#metadata(none)#label("taoism-note-"+str(q.n))]}
      if e!=none{[#metadata(none)#label(e.target)]}
      [#matching.map(q=>str(q.n)).join("、"). #b]
     })
    }
   }
   for e in entries.filter(e=>e.target not in seen){
    let o=overrides.find(x=>x.first()==e.key)
    block(width:100%,text(size:10.5pt,font:zh-serif,[#if e.target!=none{[#metadata(none)#label(e.target)]}#if o!=none{o.last()}else{e.body}]))
   }
   render-bib(hand,size:10.5pt,leading:5.5pt)
  }
 }
}
