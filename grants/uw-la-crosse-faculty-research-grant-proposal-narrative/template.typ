#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let blind=meta.at("is_blind",default:false)
  let authors=if blind{()}else{meta.at("authors",default:())}
  let names=authors.map(a=>a.at("name",default:"")).filter(x=>x not in ("",none))
  let normalize(a)=a.at("affiliation_list",default:()).map(d=>d.at("name",default:""))
  let groups=authors.map(normalize).flatten().filter(x=>x not in ("",none)).dedup()
  let value(k)=if blind{""}else{meta.at(k,default:"")}
  let v0(k)=slots.at(k,default:[])
  let has(k)=v0(k) not in ([],none) and measure(block(width:468pt,v0(k))).height > .1pt
  let title=meta.at("title",default:"UWL Faculty Research Grant Proposal")
  set document(title:title,author:names)
  set page(paper:"us-letter",margin:1in,header:none,footer:none,numbering:none)
  set text(font:latin-sans,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:7.95pt,spacing:7.95pt,justify:false)
  set table(align:left+top)
  show heading: set text(size: 11pt, weight: "bold", style: "normal")
    show heading.where(level: 2): set text(size: 11pt, weight: "bold", style: "italic")
    show heading.where(level: 3): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 5): set text(size: 11pt, weight: "regular", style: "italic")
    show heading.where(level: 6): set text(size: 11pt, weight: "regular", style: "italic")
  show heading:set block(sticky:true,above:7.95pt,below:7.95pt)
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
  let B(body,height:auto,above:0pt,below:0pt,sticky:false)=block(width:100%,height:height,above:above,below:below,sticky:sticky,body)
  let label(l,v)=par([#strong(l)#h(3pt)#v])
  let rows(b)=B(b,below:7.65pt)
  let choose(p,opts,first)=opts.at(meta.at(p,default:first),default:opts.at(first))
  let pos=value("position_titles")
  let years=value("initial_years")
  if not blind {
    let protected=names.map(n=>if measure(text(n)).width <= 180pt {box(text(n))}else{text(n)}).join([; ])
    rows(label("Applicant Name(s):",protected))
    rows(label("Department(s):",groups.join("; ")))
    rows(grid(columns:(288.8pt,1fr),align:left+top,label("Position Title(s):",pos),label("Initial Year(s) at UWL:",years)))
    pad(left:20pt,right:20pt,line(length:100%,stroke:.65pt))
    v(41.5pt)
  }
  let labels=(
    ("background",choose("problem_heading",(problem:"Statement of the Problem",significance:"Significance of the Project"),"problem"),false),
    ("objectives",choose("aims_heading",(objectives:"Objectives",aims:"Specific Aims",findings:"Anticipated Findings",results:"Anticipated Results"),"objectives"),false),
    ("body",choose("methods_heading",(design:"Design",methodology:"Methodology",approach:"Approach"),"design"),false),
    ("limitations","Project Limitations",true),
    ("implications","Project Implications",true),
    ("dissemination","Final Product(s) and Dissemination",false),
  )
  for (key,label,optional) in labels {
    let shown=has(key)
    if not optional or shown {
      B(text(weight:"bold",label),above:0pt,below:if shown{7.95pt}else{13.95pt},sticky:shown)
      if shown {
        {
          set par(spacing:13.95pt)
          show heading:set block(above:13.95pt)
          v0(key)
        }
        v(13.95pt)
      }
    }
  }
  let bib=(slots.at("bibliography", default: none) not in (none, [], [ ]))
  B(align(center,text(weight:"bold",choose("reference_heading",(references:"REFERENCES",bibliography:"BIBLIOGRAPHY",works:"WORKS CITED"),"references"))),
    above:7.95pt,below:13.95pt,sticky:bib)
  if bib {render-bib(v0("bibliography"),size:11pt,leading:7.95pt,entry-spacing:7.95pt)}
  if not blind {
    B(align(center,text(weight:"bold")[VITAE SUMMARY]),above:13.95pt,below:13.95pt,sticky:has("vitae-summary"))
    if has("vitae-summary"){v0("vitae-summary")}
  }
}
