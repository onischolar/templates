#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
show:oni-academic-defaults
let get(k)=slots.at(k,default:[])
let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:462.3pt,get(k))).height > .1pt
let t=meta.at("title",default:"")
let title=if t in (none,""){"Project Title"}else{t}
let blind=meta.at("is_blind",default:false)
let authors=if blind{()}else{meta.at("authors",default:())}
let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
set document(title:title,author:authors.map(a=>a.at("name",default:"")).filter(v=>v not in (none,"")))
set page(paper:"a4",margin:(top:28.4pt,bottom:78pt,left:61pt,right:72pt),header:none)
set text(font:latin-sans,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
set par(first-line-indent:0pt,leading:2.75pt,spacing:6pt,justify:false)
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
if it.placement==none and measure(block(width:462.3pt,it)).height <= 180pt {block(breakable:false,it)} else {it}
}
show figure.where(kind:image):it=>context {
let gap=text.size+par.leading
if it.placement==none {set block(above:gap, below:gap);it}
else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
}
let blue=rgb("#365f91")
let section(label,sub:false)=block(width:100%,above:12pt,below:6pt,sticky:true,text(size:if sub{12pt}else{13pt},fill:blue,label))
let title-line=block(width:100%,above:6pt,below:12pt,align(center,text(size:14pt,weight:"bold",[Application for the call “Transdisciplinary Research Accelerator”])))
let units(a)=a.at("affiliation_list",default:()).map(u=>{
let en=u.at("name_en",default:"")
if en in ("",none){u.at("name",default:"")}else{en}
}).filter(v=>v not in ("",none)).dedup()
let detail(a,i)=block(width:100%,above:0pt,below:6pt,breakable:false,inset:(left:18pt),{
let n=a.at("name",default:"")
let mail=a.at("email",default:"")
let first=if i==0{[Name (applicant 1, responsible for correspondence):]}else{[Name (applicant #(i+1)): ]}
[• #strong(first) #if n not in ("",none){n}]
parbreak()
pad(left:10pt)[Affiliation: #units(a).join("; ")]
parbreak()
pad(left:10pt)[Email: #if mail not in ("",none){mail}]
})
let active=authors.len()>0 or refs or ("abstract","partners","collaboration","budget","body","outcomes","background-funding","biography").any(k=>has(k))
title-line
section([1.  Title and abstract])
block(width:100%,above:0pt,below:6pt,sticky:has("abstract"),strong(title))
if has("abstract"){get("abstract");parbreak()}
section([2.  Applicants, partners and collaboration])
section([2.1.  Applicants – scientifically responsible persons within proposed project:],sub:true)
if authors.len()>0 {for (i,a) in authors.enumerate(){detail(a,i)}} else if not active {detail((:),0);detail((:),1)}
if not blind and has("partners"){section([2.2.  Further partners involved in the proposed project],sub:true);get("partners");parbreak()}
if has("collaboration") or not active {section([2.3.  Collaboration],sub:true);if has("collaboration"){get("collaboration");parbreak()}}
for (k,hd) in (("budget","3.  Budget plan"),("body","4.  Description of the project idea"),("outcomes","5.  Expected output and (strategic) goals of the project")){
section(hd)
if has(k){get(k);parbreak()}
}
section([6.  Background information and consent])
let d=meta.at("application_date",default:"")
[Date of application: #if d not in (none,""){d}]
parbreak()
[By submitting this application, the applicants confirm that:]
list([they are aware of the conditions of the call and the selection process],[a short report on the outcome of the project will be prepared within four months after the funding period])
parbreak()
[The applicants have applied for other funding for a similar or related project:]
if has("background-funding"){parbreak();get("background-funding")}
if refs{pagebreak(weak:true);section([References]);render-bib(get("bibliography"),size:11pt,leading:2.75pt,entry-spacing:5pt)}
if not blind and has("biography") {pagebreak(weak:true);section([Short CVs]);get("biography")}
}
