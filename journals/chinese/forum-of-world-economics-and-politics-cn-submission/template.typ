#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let get(k,default:"")=meta.at(k,default:default)
 let has(k)=slots.at(k,default:none) not in (none,[],[ ],"")
 let a=if meta.is_blind{()}else{meta.authors}
 let song=latin-serif+zh-serif
 let kai=zh-kai
 let size=10pt
 let lead=8.7pt
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(width:185mm,height:260mm,margin:(x:22.6mm,top:29mm,bottom:20mm),header:none,footer:context align(center,counter(page).display("1")),numbering:none)
 set text(font:song,size:size,top-edge:size,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
 set heading(numbering:none)
 show heading:h=>block(width:100%,sticky:true,above:lead,below:lead,{
  set par(first-line-indent:0pt)
  align(if h.level==1{center}else{left},text(font:if h.level<=2{zh-sans}else{kai},size:if h.level==1{11.6pt}else{size},weight:if h.level<=2{"bold"}else{"regular"},h.body))
 })
 show ref:r=>if r.element!=none and r.element.func()==heading{link(r.target,r.element.body)}else{r}
 let field(label,body,font:song)=if body not in (none,"",[],[ ]){
  block(width:100%,above:0pt,below:lead,{
   set text(font:font)
   set par(first-line-indent:0pt,justify:true)
   [#strong(label)#h(.5em)#body]
  })
 }
 if not meta.is_blind and (a.len()>0 or get("author_info")!="" or get("funding")!=""){
  block(width:100%,below:22pt,align(center,text(font:zh-sans,size:17pt,weight:"bold")[作者信息页]))
  field([题名],meta.title)
  for x in a{
   field([姓名],x.name)
   let units=x.affiliation_list.map(u=>u.name).filter(n=>n not in (none,"")).dedup()
   if units.len()>0{field([工作单位],units.join("；"))}
   if x.at("email",default:"") not in ("",none){field([电子信箱],x.email)}
  }
  field([作者简介],get("author_info"))
  field([通信地址],get("contact_address"))
  field([联系电话],get("contact_phone"))
  field([基金项目],get("funding"))
  pagebreak(weak:true)
 }
 block(width:100%,below:24pt,align(center,text(font:zh-sans,size:17pt,weight:"bold",meta.title)))
 if has("abstract"){field([摘　要],slots.abstract,font:kai)}
 if meta.keywords_list.len()>0{field([关键词],meta.keywords_list.join("　"),font:kai)}
 v(7pt)
 set footnote(numbering:i=>{
  let ns=query(footnote)
  let f=ns.at(i - 1,default:none)
  let j=if f==none{1}else{ns.slice(0,i).filter(q=>q.location().page()==f.location().page()).len()}
  if j<=20{str.from-unicode(0x245f+j)}else{str(j)}
 })
 set footnote.entry(separator:line(length:30%,stroke:.45pt),clearance:10pt,gap:3pt,indent:0pt)
 show footnote.entry:set text(size:7.8pt,top-edge:7.8pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show footnote.entry:e=>block(breakable:true,inset:(bottom:12pt),e)
 set figure(numbering:"1",gap:5pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):f=>{
  set figure.caption(position:top)
  show block:set block(breakable:true)
  block(width:100%,breakable:true,f)
 }
 set figure.caption(separator:h(.7em))
 show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,{
  set text(size:9pt,weight:"bold")
  set par(first-line-indent:0pt)
  c
 }))
 show figure:set block(above:lead,below:lead)
 set table(align:left+top,inset:(x:3pt,y:3pt),stroke:(_,y)=>(top:if y==0{.75pt},bottom:if y==0{.5pt}))
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
 set math.equation(numbering:"(1)")
 show math.equation.where(block:true):set block(above:lead,below:lead)
 slots.at("body",default:[])
 if has("appendix"){heading(numbering:none)[附录];slots.appendix}
 let entries=slots.at("bib_entries",default:())
 if has("bibliography") or entries.len()>0{
  block(width:100%,sticky:true,above:lead,below:lead,text(font:zh-sans,weight:"bold")[参考文献：])
  // The generated bibliography carries links and the user-entered slot may also contain manual references.
  // Separate the generated content before ordering structured entries according to language and author order.
  let manual=slots.at("bib_manual", default: none)
  render-bib(manual,size:8.2pt,leading:5pt,entry-spacing:5pt)
  let ordered=entries.sorted(key:e=>(if e.lang=="zh"{0}else{1},e.at("order",default:e.index)))
  if ordered.len()>0{render-bib(oni-bib-default(mode:"hanging",entries:ordered.enumerate().map(((i,e))=>(..e,label:[\[#(i+1)\]]))),size:8.2pt,leading:5pt,entry-spacing:5pt)}
 }
 if has("abstract-en") or get("title_en")!=""{
  block(width:100%,above:lead,below:lead,{
   set text(font:latin-serif,size:10pt)
   set par(first-line-indent:0pt)
   if get("title_en") not in ("",none){align(center,strong(get("title_en")))}
   if has("abstract-en"){[ #strong[Abstract:] #slots.at("abstract-en")]}
   if meta.keywords_en_list.len()>0{[ #strong[Keywords:] #meta.keywords_en_list.join("; ")]}
  })
 }
}
