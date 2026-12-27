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
  set page(paper:"us-letter",margin:1in,header:none,footer:none,numbering:none)
  set text(font:latin-serif,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:3pt,spacing:5pt,justify:false)
  set table(align:left+top)
  show heading: set text(size: 11pt, weight: "bold", style: "normal")
    show heading.where(level: 2): set text(size: 11pt, weight: "bold", style: "italic")
    show heading.where(level: 3): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 5): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 6): set text(size: 11pt, weight: "regular", style: "italic")
  show heading:set block(sticky:true,above:2pt,below:2pt)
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
  let section(label,present)=block(width:100%,above:8pt,below:5pt,sticky:present,text(weight:"bold",label))
  block(width:100%,above:0pt,below:12pt,sticky:true,text(size:16pt,top-edge:1em,weight:"bold",title))
  if authors.len()>0{
    section("Investigators",true)
    for a in authors {
      let nm=a.at("name",default:"")
      let units=a.at("affiliation_list",default:()).map(u=>{
        let en=u.at("name_en",default:"")
        if en not in ("",none){en}else{u.at("name",default:"")}
      }).filter(v=>v not in ("",none)).dedup()
      if nm not in ("",none){
        block(width:100%,above:0pt,below:4pt,[#nm#if units.len()>0{[ · #units.join("; ")]}])
      }
    }
  }
  section("Abstract",has("abstract"))
  if has("abstract"){get("abstract")}
  let active=has("abstract") or has("body") or refs or has("budget") or authors.len()>0
  if active and has("body"){pagebreak(weak:true)}
  section("Project Narrative",has("body"))
  if has("body"){get("body")}
  if refs {pagebreak(weak:true)}
  section("References",refs)
  if refs {render-bib(get("bibliography"),size:11pt,leading:3pt,entry-spacing:5pt)}
  if has("budget"){pagebreak(weak:true)}
  section("Budget",has("budget"))
  if has("budget"){get("budget")}
}
