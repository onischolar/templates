
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let names=if named {meta.authors.map(a=>a.name)}else{()}
 let d(k)={
  let x=meta.at(k,default:none)
  if x==none {""}else{str(x)}
 }
 let f=(..latin-serif,..zh-serif).dedup()
 let t(x,s:12pt,font:f,b:false)=text(font:font,size:s,weight:if b {"bold"}else{"regular"},top-edge:s,bottom-edge:0pt,[#x])
 let keep(x,a:left)=block(width:100%,above:0pt,below:0pt,sticky:true,align(a,x))
 set document(title:meta.title,author:names)
 set page(paper:"a4",margin:(left:89.85pt,right:80.35pt,y:72pt),header:none,footer:none,numbering:none)
 set text(font:f,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:9.75pt,spacing:9.75pt)
 v(50pt)
 keep(t(meta.title,s:16pt,font:zh-sans,b:true),a:center)
 if named and (names.len()>0 or (d("department")+d("major")+d("student_id")+d("advisor")+d("advisor_rank"))!="") {
  v(38pt)
  pad(left:26.35pt,block(width:100%,breakable:false,above:0pt,below:0pt,grid(
   columns:(148.2pt,29.5pt,1fr),row-gutter:19.05pt,align:left+top,
   grid.cell(colspan:2,t([学　院：#d("department")])),t([专　业：#d("major")]),
   t([姓　名：#names.join("、")]),grid.cell(colspan:2,t([学　号：#d("student_id")])),
   grid.cell(colspan:3,t([指导教师：#d("advisor")#if d("advisor_rank")!="" {h(2em);d("advisor_rank")}])),
  )))
  v(48pt)
 } else {v(32.5pt)}
 keep(t([摘#h(2em)要],s:12pt,font:zh-sans,b:true),a:center)
 v(24pt)
 set heading(numbering:"1.1")
 set math.equation(numbering:"(1)")
 show raw.where(block:true):oni-raw-block
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 if "abstract" in slots {slots.abstract;parbreak()}
 slots.body
 if meta.keywords_list.len()>0 {
  v(12pt)
  block(above:0pt,below:0pt,[#t([关键词：],s:10.5pt,b:true)#meta.keywords_list.join("；")])
 }
 if d("title_en")!="" or "abstract-en" in slots or meta.keywords_en_list.len()>0 {
  v(16pt)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
  if d("title_en")!="" {keep(t(d("title_en"),s:16pt,font:latin-serif,b:true),a:center);v(23pt)}
  keep(t([Abstract],s:15pt,font:latin-serif,b:true),a:center)
  v(18pt)
  if "abstract-en" in slots {slots.at("abstract-en")}
  if meta.keywords_en_list.len()>0 {
   v(8pt)
   block(above:0pt,below:0pt,[#t([Key words:],font:latin-serif,b:true) #meta.keywords_en_list.join("; ")])
  }
 }
 if slots.bibliography not in (none,[],[ ]) {
  block(sticky:true,[参考文献])
  {
    slots.at("bib_manual", default: none)
    if slots.bib_entries.len()>0 {
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:9.75pt,entry-spacing:9.75pt)
    }
  }
 }
 if "appendix" in slots {slots.appendix}
}
