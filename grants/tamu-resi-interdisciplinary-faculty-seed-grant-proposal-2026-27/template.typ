#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
show:oni-academic-defaults
let get(k)=slots.at(k,default:[])
let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:468pt,get(k))).height > .1pt
let t=meta.at("title",default:"")
let title=if t in (none,""){""}else{t}
let blind=meta.at("is_blind",default:false)
let authors=if blind{()}else{meta.at("authors",default:())}
let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
set document(title:title,author:authors.map(a=>a.at("name",default:"")).filter(v=>v not in (none,"")))
set page(paper:"us-letter",margin:1in,header:none)
set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
set table(align:left+top)
show heading: set text(size: 12pt, weight: "bold", style: "normal")
    show heading.where(level: 2): set text(size: 12pt, weight: "bold", style: "italic")
    show heading.where(level: 3): set text(size: 12pt, weight: "regular", style: "italic")
    show heading.where(level: 4): set text(size: 12pt, weight: "regular", style: "italic")
    show heading.where(level: 5): set text(size: 12pt, weight: "regular", style: "italic")
    show heading.where(level: 6): set text(size: 12pt, weight: "regular", style: "italic")
show heading:set block(sticky:true,above:6pt,below:6pt)
show figure.where(kind:table):set figure.caption(position:top)
show figure.where(kind:table):set block(breakable:true)
show figure.where(kind:table):it=>{
let parts=it.body.fields().at("children",default:(it.body,))
let t=parts.first()
if it.caption==none or t.func()!=table{it}else{
show block:set block(breakable:true)
block(width:100%,above:13.8pt,below:6pt,sticky:true,it.caption)
t
parts.slice(1).join()
v(13.8pt)
}
}
show raw.where(block:true):r=>block(above:13.8pt,below:13.8pt,oni-raw-block(r))
show figure.where(kind:image):it=>context {
let gap=text.size+par.leading
if it.placement==none {block(above:gap,below:gap,it)} else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
}
let section(h)=block(width:100%,above:12pt,below:12pt,sticky:true,text(size:14pt,weight:"bold",h))
let subsection(h)=block(width:100%,above:12pt,below:6pt,sticky:true,strong(h))
let units(a)=a.at("affiliation_list",default:()).map(u=>{
let en=u.at("name_en",default:"")
if en in ("",none){u.at("name",default:"")}else{en}
}).filter(v=>v not in ("",none)).dedup()
let parts=(("objectives",
  "Specific Aims"),
  ("background",
  "Background"),
  ("significance",
  "Importance and Implications"),
  ("partnership",
  "Evidence of Interdisciplinary Partnership"),
  ("participants",
  "Subjects and Recruitment"),
  ("body",
  "Analytic Plan"),
  ("qualifications",
  "Qualifications of the Principal Investigators"),
  ("publication-plans",
  "Plans for Scholarly Publications"),
  ("future-work",
  "Plans for External Funding"))
let n=meta.at("pi_count",default:1)
let np=if n in (none,""){1}else{calc.max(1,int(n))}
let active=title not in ("",none) or has("abstract") or authors.len()>0 or refs or parts.any(p=>has(p.first())) or has("budget")
align(center,block(width:100%,above:0pt,below:0pt,{
text(size:12pt,weight:"bold")[Texas A&M University Race & Ethnic Studies Institute]
parbreak();v(8pt)
text(size:17pt,weight:"bold")[Interdisciplinary Faculty Seed Grant Proposal]
if title not in ("",none){parbreak();v(9pt);text(size:18pt,weight:"bold",title)}
}))
section([Project Overview])
subsection([Project Abstract])
if has("abstract"){get("abstract");parbreak()}
if not blind and authors.len()>0 {
subsection([Principal Investigators])
for (i,a) in authors.enumerate() {
if i < np {
let name=a.at("name",default:"")
let email=a.at("email",default:"")
let affiliation=units(a)
if name not in ("",none) {block(above:0pt,below:4pt,breakable:false,[#strong(name)#if affiliation.len()>0 {[ — #affiliation.join("; ")]}#if email not in ("",none){[ — #email]}])}
}
}
if authors.len()>np {
subsection([Co-investigators])
for (i,a) in authors.enumerate() {
if i>=np {
let name=a.at("name",default:"")
let affiliation=units(a)
if name not in ("",none) {block(above:0pt,below:4pt,breakable:false,[#strong(name)#if affiliation.len()>0 {[ — #affiliation.join("; ")]}])}
}
}
}
}
if active {pagebreak(weak:true)}
section([Proposal Narrative])
for (k,h) in parts {
  subsection(h)
  if has(k){
    set par(first-line-indent:(amount:24pt,all:false))
    get(k)
    parbreak()
  }
}
if refs {pagebreak(weak:true);section([References]);render-bib(get("bibliography"),size:12pt,leading:1.8pt,entry-spacing:6pt)}
if has("budget") or not active {if active{pagebreak(weak:true)};section([Project Budget and Justification]);if has("budget"){get("budget");parbreak()}}
}
