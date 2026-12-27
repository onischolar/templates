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
  set par(first-line-indent:0pt,leading:5pt,spacing:6pt,justify:false)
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
    if it.placement==none and measure(block(width:468pt,it)).height <= 180pt {block(breakable:false,it)} else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let section(label,present)=block(width:100%,above:8pt,below:6pt,sticky:present,text(weight:"bold",label))
  block(width:100%,above:0pt,below:12pt,sticky:true,text(size:16pt,top-edge:1em,weight:"bold",title))
  for a in authors{
    let nm=a.at("name",default:"")
    let org=a.at("affiliation_list",default:()).map(u=>{
      let en=u.at("name_en",default:"")
      if en not in ("",none){en}else{u.at("name",default:"")}
    }).filter(v=>v not in ("",none)).dedup()
    if nm not in ("",none){block(width:100%,above:0pt,below:6pt,[#nm#if org.len()>0{[ · #org.join("; ")] }])}
  }
  section("Abstract",has("abstract"))
  if has("abstract"){get("abstract")}
  for (k,label) in (
    ("alignment","Research Focus and Alignment"),
    ("qualifications","Principal Investigator Qualifications"),
    ("body","Project Description"),
    ("timeline","Timeline"),
    ("funding","External Funding Plans"),
    ("budget-justification","Budget and Justification"),
    ("declaration","Generative AI Attribution"),
  ){
    let present=has(k)
    if present or k!="declaration" {
      section(label,present)
      if present and (not blind or k not in ("qualifications","funding","declaration")){
        set par(first-line-indent:(amount:22pt,all:false))
        show heading:set block(above:13pt)
        get(k)
        parbreak()
      }
    }
  }
  if refs{
    pagebreak(weak:true)
    section("References",true)
    render-bib(get("bibliography"),size:11pt,leading:5pt,entry-spacing:5pt)
  }
  if not blind and has("biography"){
    pagebreak(weak:true)
    section("Lead Faculty Curriculum Vitae",true)
    get("biography")
  }
}
