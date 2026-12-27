#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:468pt,get(k))).height > .1pt
  let t=meta.at("title",default:"")
  let title=if t in (none,""){"Project Title"}else{t}
  let total=meta.at("total-request",default:"")
  let authors=if meta.at("is_blind",default:false){()}else{meta.at("authors",default:())}
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  set document(title:title,author:authors.map(a=>a.at("name",default:"")).filter(v=>v not in (none,"")))
  set page(paper:"us-letter",margin:1in,header:none,footer:none,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:false)
  set table(align:left+top)
  show heading: set text(size: 12pt, weight: "bold", style: "normal")
    show heading.where(level: 2): set text(size: 12pt, weight: "bold", style: "italic")
    show heading.where(level: 3): set text(size: 12pt, weight: "regular", style: "italic")
    show heading.where(level: 4): set text(size: 12pt, weight: "regular", style: "italic")
    show heading.where(level: 5): set text(size: 12pt, weight: "regular", style: "italic")
    show heading.where(level: 6): set text(size: 12pt, weight: "regular", style: "italic")
  show heading:set block(sticky:true,above:12pt,below:12pt)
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
  let section(label,present)=block(width:100%,above:12pt,below:12pt,sticky:present,text(weight:"bold",label))
  block(width:100%,above:0pt,below:12pt,sticky:true,text(size:16pt,top-edge:1em,weight:"bold",title))
  section("Proposal Summary / Abstract",has("abstract"))
  if has("abstract"){get("abstract")}
  let fields=(("body","Implementation Plan and Timeline"),("team","Team Members"),("research","Research into Practice"),("field","Community Development Field Building"),("focus","Building Civic Capacity for Thriving Communities"),("strengthening","Strengthening or Scaling Existing Work"),("collaboration","MU Extension and MU System Collaboration"))
  if (has("abstract") or t not in (none,"")) and (fields.any(e=>has(e.first())) or authors.len()>0){pagebreak(weak:true)}
  section("Proposal Narrative",fields.any(e=>has(e.first())) or authors.len()>0)
  for (k,label) in fields{
    let present=has(k)
    let named=k=="team" and authors.len()>0
    if k!="strengthening" or present {
      section(label,present or named)
      if named{
        for a in authors{
          let nm=a.at("name",default:"")
          let org=a.at("affiliation_list",default:()).map(u=>{
            let en=u.at("name_en",default:"")
            if en not in ("",none){en}else{u.at("name",default:"")}
          }).filter(v=>v not in ("",none)).dedup()
          if nm not in ("",none){block(width:100%,above:0pt,below:0pt,[#nm#if org.len()>0{[ · #org.join("; ")]}])}
        }
      }
      if present{
        set par(first-line-indent:(amount:24pt,all:false))
        show heading:set block(above:24pt)
        get(k)
      }
    }
  }
  let has-budget=has("personnel-budget") or has("project-budget") or total not in (none,"")
  if has-budget{pagebreak(weak:true)}
  {
    set par(leading:2pt,spacing:5pt)
    section("Budget",true)
    section("Salaries, Wages, and Benefits",true)
    if has("personnel-budget"){get("personnel-budget")}
    section("Non-salary Project Support",has("project-budget"))
    if has("project-budget"){get("project-budget")}
    if total not in (none,""){block(width:100%,above:12pt,below:0pt,[*Total Grant Request:* #total])}
  }
  if refs{pagebreak(weak:true)}
  if refs{section("References",true)}
  if refs{render-bib(get("bibliography"),size:12pt,leading:12pt,entry-spacing:12pt)}
}
