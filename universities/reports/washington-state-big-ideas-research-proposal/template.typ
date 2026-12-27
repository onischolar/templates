#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:468pt,get(k))).height > .1pt
  let t=meta.at("title",default:"")
  let title=if t in (none,""){"Proposal Narrative"}else{t}
  let track=meta.at("track",default:"public-impact")
  let blind=meta.at("is_blind",default:false)
  let authors=if blind{()}else{meta.at("authors",default:())}
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  set document(title:title,author:authors.map(a=>a.at("name",default:"")).filter(v=>v not in (none,"")))
  set page(paper:"us-letter",margin:1in,header:none,footer:none,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2pt,spacing:8pt,justify:false)
  set table(align:left+top)
  show heading: set text(size: 12pt, weight: "bold", style: "normal")
    show heading.where(level: 2): set text(size: 12pt, weight: "bold", style: "italic")
    show heading.where(level: 3): set text(size: 12pt, weight: "regular", style: "italic")
    show heading.where(level: 4): set text(size: 12pt, weight: "regular", style: "italic")
    show heading.where(level: 5): set text(size: 12pt, weight: "regular", style: "italic")
    show heading.where(level: 6): set text(size: 12pt, weight: "regular", style: "italic")
  show heading:set block(sticky:true,above:8pt,below:2pt)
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
  let section(label,present)=block(width:100%,above:8pt,below:2pt,sticky:present,text(weight:"bold",label))
  if t not in (none,""){
    block(width:100%,above:0pt,below:8pt,sticky:true,text(weight:"bold",title))
  }
  section("Non-Technical Abstract",has("abstract"))
  if has("abstract"){
    get("abstract")
    pagebreak(weak:true)
  }
  let fields=(
    ("background","Background"),
    ("objectives","Objectives and Significance"),
    ("body","Methodology and Assessment"),
    ("facilities","Facilities and Resources"),
    ("timeline","Timeline and Milestones"),
    ("strategy",if track=="enterprise"{"Project Sustainability Strategy"}else{"Future Funding Strategy"}),
    ("team","Project Team"),
  )
  for (k,label) in fields{
    let present=has(k)
    let named=k=="team" and authors.len()>0
    section(label,present or named)
    if named {
      for a in authors {
        let nm=a.at("name",default:"")
        let role=a.at("role",default:"")
        let org=a.at("affiliation_list",default:()).map(u=>{
          let en=u.at("name_en",default:"")
          if en not in ("",none){en}else{u.at("name",default:"")}
        }).filter(v=>v not in ("",none)).dedup()
        if nm not in ("",none){
          block(width:100%,above:2pt,below:2pt,[#nm#if role not in ("",none){[ (#role)]}#if org.len()>0{[; #org.join("; ")]}])
        }
      }
    }
    if present {get(k)}
  }
  if refs {pagebreak(weak:true)}
  section("References Cited",refs)
  if refs {render-bib(get("bibliography"),size:12pt,leading:2pt,entry-spacing:2pt)}
}
