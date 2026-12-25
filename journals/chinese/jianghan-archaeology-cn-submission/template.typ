#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:), slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 let authors=if meta.is_blind{()}else{meta.authors}
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in (none,"",[])
 let song=(latin-serif,zh-serif).flatten()
 let round=(latin-sans,zh-sans).flatten()
 let mark=<jhkg-note>
 let idx(i)="["+str(i)+"]"
 let ref-targets=slots.bib_entries.map(e=>e.target).filter(ok).map(label)
 show link:l=>if not other-style and (l.dest in ref-targets) {l.body}else{l}
 let note-tag(i)=label("jhkg-end-"+str(i))
 let size(pt,v,font:song)=text(font:font,size:pt,top-edge:pt,bottom-edge:0pt,v)
 let mid(pt,face,v,after:4pt)=block(width:100%,sticky:true,below:after,align(center,size(pt,v,font:face)))
 let field(key,val,keep:false)=if ok(val){block(width:100%,sticky:keep,above:3pt,below:4pt,[#strong(key)#val])}
 let heading-style(h)=h in ([引言],[前言],[结语])
 show:oni-academic-defaults
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:song,lang:"zh",size:10pt,top-edge:10pt,bottom-edge:0pt)
 set par(justify:true,first-line-indent:(amount:20pt,all:true),leading:5pt,spacing:5pt)
 set heading(numbering:(..n)=>{
  let p=n.pos()
  numbering(("一、","（一）","1.","（1）").at(calc.min(p.len()-1,3)),p.last())
 })
 show heading:it=>context{
  let n=if it.numbering!=none and not heading-style(it.body){counter(heading).display(it.numbering)}else{none}
  block(width:100%,sticky:true,above:8pt,below:5pt,[#set par(first-line-indent:0pt);#if n!=none{n;h(.35em)}#strong(it.body)])
 }
 show quote.where(block:true):q=>block(inset:(left:4em),[
  #set par(first-line-indent:0pt)
  #q.body
  #if q.attribution!=none{align(right,[— #q.attribution])}
 ])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:set par(first-line-indent:0pt)
 show figure.caption.where(position:top):c=>block(sticky:true,c)
 set footnote.entry(separator:none)
 show footnote.entry:e=>[]
 {
  set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  mid(20pt,round,meta.title,after:8pt)
  if authors.len()>0{
   mid(14pt,round,authors.map(a=>a.name).join("　"))
   let units=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(ok).dedup()
   if units.len()>0{mid(10pt,song,units.join("；"))}
   if ok(m("postal_code")){mid(11pt,round,m("postal_code"))}
  }
  {
   set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
   field("摘要：",s("abstract"),keep:meta.keywords_list.len()>0)
   if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
   if ok(m("title_en")){mid(10pt,latin-serif,m("title_en"))}
   field("Abstract: ",s("abstract-en"),keep:meta.keywords_en_list.len()>0)
   if meta.keywords_en_list.len()>0{field("Keywords: ",meta.keywords_en_list.join("; "))}
  }
 }
 v(6pt)
 {
  show footnote:n=>context{
   let i=query(selector(mark).before(here(),inclusive:false)).len()+1
   [#metadata(n.body)#mark#link(note-tag(i),idx(i))]
  }
  slots.body
  if ok(s("appendix")){heading(numbering:none)[附录];s("appendix")}
 }
 if not meta.is_blind and ok(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
 context{
  let notes=query(mark)
  if notes.len()>0{
   heading(numbering:none)[注释]
   set text(font:song,size:9pt,top-edge:9pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
   for (i,n) in notes.enumerate(){
    [#block(width:100%,breakable:true,above:0pt,below:4.5pt,[#link(n.location(),idx(i+1))#h(.35em)#n.value])#note-tag(i+1)]
   }
  }
 }
  if other-style and slots.bib_entries.len() > 0 {
    parbreak()
    slots.at("bibliography", default: none)
  }
}
