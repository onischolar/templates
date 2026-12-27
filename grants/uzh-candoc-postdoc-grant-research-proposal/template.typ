#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let get(k)=slots.at(k,default:[])
  let t=meta.at("title",default:"")
  let title=if t in (none,""){"Research Proposal"}else{t}
  let has(k)=get(k) not in ([],none) and measure(block(width:450pt,get(k))).height > .1pt
  set document(title:title,author:())
  set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
  set text(font:latin-serif,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt,justify:false)
  set table(align:left+top)
  show heading: set text(size: 11pt, weight: "bold", style: "normal")
    show heading.where(level: 2): set text(size: 11pt, weight: "bold", style: "italic")
    show heading.where(level: 3): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 5): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 6): set text(size: 11pt, weight: "regular", style: "italic")
  show heading:set block(sticky:true,above:7.4pt,below:2.4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:450pt,it)).height <= 180pt {
      block(breakable:false,it)
    } else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  if t not in (none,"") {
    block(width:100%,above:0pt,below:8pt,sticky:true,text(size:14pt,weight:"bold",title))
  }
  let prose(c) = {
    set par(first-line-indent: (amount: 1em, all: true))
    show heading: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    show footnote.entry: set par(first-line-indent: 0pt)
    c
  }
  let fields=(
    ("abstract","Abstract",true),
    ("rationale","Background and Rationale",false),
    ("objectives","Research Question and Objectives",false),
    ("body","Research Methods",false),
    ("risks","Feasibility and Risks",true),
    ("contribution","Applicant’s Contribution",false),
    ("outcomes","Expected Results and Implications",false),
    ("ai-disclosure","Disclosure of AI Tool Use",true),
  )
  for (k,label,optional) in fields {
    let present=has(k)
    if not optional or present {
      block(width:100%,above:5.4pt,below:2.4pt,sticky:present,text(weight:"bold",label))
      if present {prose(get(k))}
    }
  }
  let refs=(slots.at("bibliography", default: none) not in (none, [], [ ]))
  if refs {block(width:100%,above:5.4pt,below:2.4pt,sticky:true,text(weight:"bold")[References])}
  if refs {render-bib(get("bibliography"),size:11pt,leading:2.4pt,entry-spacing:2.4pt)}
}
