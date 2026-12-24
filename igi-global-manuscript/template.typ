#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
 show: oni-academic-defaults
 let get(k,default:"")=meta.at(k,default:default)
 let has(k)=slots.at(k,default:none) not in (none,[],[ ],"")
 let chapter=get("manuscript_type",default:"journal")=="chapter"
 let authors=if meta.is_blind{()}else{meta.authors}
 let author-name(a)={let en=a.at("name_en",default:"");if en not in ("",none){en}else{a.name}}
 let unit-name(u)={let en=u.at("name_en",default:"");if en not in ("",none){en}else{u.name}}
 let units=authors.map(a=>a.affiliation_list.map(unit-name)).flatten().filter(u=>u not in ("",none)).dedup()
 let run=upper(if get("running_head") not in ("",none){get("running_head")}else{meta.title}).clusters()
 let short=run.slice(0,calc.min(50,run.len())).join("")
 let subtitle=get("subtitle")
 let title=if subtitle not in ("",none){[#meta.title: #subtitle]}else{meta.title}
 set document(title:meta.title,author:authors.map(author-name))
 set page(paper:"us-letter",margin:1in,header-ascent:.5in,footer:none,numbering:none,
  header:context {
   set text(font:latin-serif,size:12pt)
   grid(columns:(1fr,auto),gutter:12pt,align:(left,right),short,counter(page).display("1"))
  })
 set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
 set par(first-line-indent:(amount:.5in,all:true),leading:12pt,spacing:12pt,justify:false)
 set heading(numbering:none)
 show heading:set text(size:12pt,weight:"bold")
 show heading:set block(above:12pt,below:12pt,sticky:true)
 show heading.where(level:1):set par(first-line-indent:0pt)
 show heading.where(level:2):set par(first-line-indent:0pt)
 show heading.where(level:3):set par(first-line-indent:0pt)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set align(left)
 show heading.where(level:3):set align(left)
 show heading.where(level:3):set text(style:"italic")
 show heading.where(level:4):it=>[#strong[#it.body.]#h(.35em)]
 show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.35em)]
 let major(b)=heading(level:1,numbering:none,b)
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)}else{r}
 let body-runin(body)={
  let pending=false
  for p in (if body.func()==[].func(){body.children}else{(body,)}){
   if pending and p.func()==parbreak{[ ]}else{p}
   pending=p.func()==heading and p.at("depth",default:1) in (4,5)
  }
 }
 set figure(numbering:"1",gap:12pt)
 set figure.caption(position:top)
 show figure.caption:c=>block(width:100%,sticky:true,align(left,{
  set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
  strong[#c.supplement #c.counter.display(c.numbering)]
  linebreak()
  emph(c.body)
 }))
 show figure.where(kind:table):f=>{
  set figure.caption(position:top)
  show block:set block(breakable:true)
  block(width:100%,breakable:true,f)
 }
 show figure:set block(above:24pt,below:24pt)
 set figure(placement:none)
 set table(align:left+top,inset:(x:4pt,y:4pt),fill:none,stroke:(_,y)=>(top:if y==0{.75pt},bottom:if y==0{.5pt}))
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
 set math.equation(numbering:"(1)")
 show math.equation.where(block:true):set block(above:24pt,below:24pt)
 show footnote.entry:set text(size:10pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 show footnote.entry:e=>block(breakable:true,inset:(bottom:12pt),e)
 set footnote.entry(clearance:24pt,gap:4pt)
 show quote.where(block:true):q=>block(inset:(left:.5in),above:12pt,below:12pt,{
  set par(first-line-indent:0pt)
  q.body
  if q.attribution!=none{[ — #q.attribution]}
 })
 v(72pt)
 {
  set par(first-line-indent:0pt,leading:12pt,spacing:12pt)
  block(width:100%,align(center,strong(title)))
  if authors.len()>0{
   v(24pt)
   block(width:100%,align(center,{
    for (i,a) in authors.enumerate(){
     if i>0{if i==authors.len()-1{[ and ]}else{[, ]}}
     author-name(a)
     let ids=a.affiliation_list.map(u=>units.position(x=>x==unit-name(u))).filter(n=>n!=none).map(n=>str(n+1)).dedup()
     if units.len()>1 and ids.len()>0{super(ids.join(","))}
    }
   }))
   for (i,u) in units.enumerate(){block(width:100%,align(center,[#if units.len()>1{super(str(i+1))} #u]))}
   let idx=get("corresponding_index",default:none)
   if has("author-note") or idx!=none{
    v(24pt)
    major[Author Note]
    if has("author-note"){slots.at("author-note");parbreak()}
    if idx!=none and idx>=1 and idx<=authors.len(){
     let a=authors.at(int(idx)-1)
     [Correspondence concerning this manuscript: #author-name(a)#if a.at("email",default:"") not in ("",none){[, #a.email]}]
    }
   }
  }
 }
 let hasmain=has("body") or has("bibliography") or slots.at("bib_entries",default:()).len()>0 or has("appendix") or (chapter and (has("additional-reading") or has("key-terms")))
 if has("abstract"){
  pagebreak(weak:true)
  major[Abstract]
  block(width:100%,{
   set par(first-line-indent:0pt)
   slots.abstract
  })
  if get("keywords") not in ("",none){parbreak();[#emph[Keywords:] #get("keywords")]}
 }
 if hasmain{
  pagebreak(weak:true)
  if has("body"){major(title);body-runin(slots.body)}
  for (label,k) in (([Ethics],"ethics"),([Consent],"consent"),([Data Availability],"data-availability"),([Code Availability],"code-availability")){
   if has(k){major(label);slots.at(k)}
  }
  if not meta.is_blind{
   for (label,k) in (([Author Contributions],"author-contributions"),([Acknowledgments],"acknowledgements"),([Competing Interests],"competing-interests"),([Funding],"funding")){
    if has(k){major(label);slots.at(k)}
   }
  }
  if has("ai-declaration"){major[AI Disclosure];slots.at("ai-declaration")}
  if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
   pagebreak(weak:true)
   major[References]
   render-bib(slots.at("bibliography",default:[]),size:12pt,hanging-indent:.5in,leading:12pt,entry-spacing:12pt)
  }
  if chapter{
   if has("additional-reading"){major[Additional Reading];slots.at("additional-reading")}
   if has("key-terms"){major[Key Terms and Definitions];slots.at("key-terms")}
  }
  if has("appendix"){pagebreak(weak:true);major[Appendix];body-runin(slots.appendix)}
 }
}
