#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:468pt,get(k))).height > .1pt
  let t=meta.at("title",default:"")
  let title=if t in (none,""){"Project Title"}else{t}
  let blind=meta.at("is_blind",default:false)
  let authors=if blind{()}else{meta.at("authors",default:())}
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  set document(title:title,author:authors.map(a=>a.at("name",default:"")).filter(v=>v not in (none,"")))
  set page(paper:"us-letter",margin:1in,header:none,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set table(align:left+top)
  show heading: set text(size: 11pt, weight: "bold", style: "normal")
    show heading.where(level: 2): set text(size: 11pt, weight: "bold", style: "italic")
    show heading.where(level: 3): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 5): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 6): set text(size: 11pt, weight: "regular", style: "italic")
  show heading:set block(sticky:true,above:11pt,below:11pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:468pt,it)).height <= 180pt {
      block(breakable:false,it)
    } else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let section(label,present)=block(width:100%,above:11pt,below:11pt,sticky:present,text(weight:"bold",label))
  block(width:100%,above:0pt,below:12pt,sticky:true,text(size:16pt,top-edge:1em,weight:"bold",title))
  for a in authors{
    let nm=a.at("name",default:"")
    if nm not in ("",none){block(width:100%,above:0pt,below:6pt,nm)}
  }
  let fields=(
    ("questions","Research Questions"),
    ("theory","Theoretical Foundations"),
    ("body","Research Approach"),
    ("career","Research Career Development"),
    ("significance","Significance of the Eventual Project"),
  )
  let proposal=fields.any(e=>has(e.first()))
  let active=has("abstract") or proposal or refs or has("funding-plan") or has("budget-justification")
  section("Abstract",has("abstract"))
  if has("abstract"){get("abstract")}
  if active{pagebreak(weak:true)}
  section("Project Narrative",proposal)
  for (k,label) in fields{
    section(label,has(k))
    if has(k){
      set par(first-line-indent:(amount:22pt,all:false))
      get(k)
    }
  }
  if refs{
    pagebreak(weak:true)
    section("References",true)
    render-bib(get("bibliography"),size:11pt,leading:2pt,entry-spacing:2pt)
  }
  for (k,label) in (("funding-plan","Appendix: Plan for Obtaining External Funding"),("budget-justification","Budget and Justification")){
    let present=has(k)
    if present{pagebreak(weak:true)}
    if present or not active{
      section(label,present)
      if present{get(k)}
    }
  }
}
