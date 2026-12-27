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
set text(font:latin-serif,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
set par(first-line-indent:0pt,leading:3pt,spacing:7pt,justify:false)
set table(align:left+top)
show heading: set text(size: 11pt, weight: "bold", style: "normal")
    show heading.where(level: 2): set text(size: 11pt, weight: "bold", style: "italic")
    show heading.where(level: 3): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 5): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 6): set text(size: 11pt, weight: "regular", style: "italic")
show heading:set block(sticky:true,above:6pt,below:6pt)
show figure.where(kind:table):set figure.caption(position:top)
show figure.where(kind:table):set block(breakable:true)
show figure.where(kind:table):it=>context {
show figure.caption:cap=>block(sticky:true,breakable:false,cap)
if it.placement==none and measure(block(width:468pt,it)).height <= 180pt {block(breakable:false,it)} else {it}
}
show figure.where(kind:image):it=>context {
let gap=text.size+par.leading
if it.placement==none {block(above:gap,below:gap,it)} else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
}
let section(h)=block(width:100%,above:10pt,below:7pt,sticky:true,text(size:14pt,weight:"bold",h))
let subsection(h)=block(width:100%,above:7pt,below:6pt,sticky:true,strong(h))
let units(a)=a.at("affiliation_list",default:()).map(u=>{
let en=u.at("name_en",default:"")
if en in ("",none){u.at("name",default:"")}else{en}
}).filter(v=>v not in ("",none)).dedup()
let amount=meta.at("budget_request",default:"")
let parts=(("objectives","Specific Goals or Objectives"),("background","Background and Need for the Work"),("body","Project Plan, Approach, and Timeline"),("mission-alignment","Alignment with the GES Center’s Mission"),("future-work","Future Directions or Plans for External Support"))
let active=title not in ("",none) or has("abstract") or authors.len()>0 or refs or parts.any(p=>has(p.first())) or has("budget") or has("biography") or has("support-letters")
align(center,block(width:100%,above:0pt,below:0pt,{
text(size:12pt,weight:"bold")[NC State Genetic Engineering and Society Center]
parbreak()
text(size:17pt,weight:"bold")[GES Seed Funding Proposal]
if title not in ("",none){parbreak();text(size:18pt,weight:"bold",title)}
}))
v(14pt)
if not blind and authors.len()>0 {
subsection([Investigators and Affiliations])
for a in authors {
let name=a.at("name",default:"")
let affiliation=units(a)
if name not in ("",none) {block(above:0pt,below:5pt,breakable:false,[#strong(name)#if affiliation.len()>0 {[ — #affiliation.join("; ")]}])}
}
}
subsection([Abstract])
if has("abstract"){get("abstract");parbreak()}
subsection([Total Budget Request])
if amount not in ("",none){amount;parbreak()}
if active {pagebreak(weak:true)}
section([Project Description])
for (k,h) in parts {subsection(h);if has(k){get(k);parbreak()}}
if refs {section([References Cited]);render-bib(get("bibliography"),size:11pt,leading:3pt,entry-spacing:5pt)}
if has("budget") or not active {if active{pagebreak(weak:true)};section([Budget and Justification]);if has("budget"){get("budget");parbreak()}}
if not blind and (has("biography") or not active) {if active{pagebreak(weak:true)};section([Biosketches]);if has("biography"){get("biography");parbreak()}}
if not blind and has("support-letters") {pagebreak(weak:true);section([Letters of Support]);get("support-letters")}
}
