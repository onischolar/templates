#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let face=latin-sans
  let get(k)=slots.at(k,default:[])
  let title=meta.at("title",default:"")
  let folios=meta.at("page_numbers",default:false)==true
  set document(title:if title in ("",none){"2027–29 ARF Proposal Body"}else{title},author:())
  set page(paper:"us-letter",margin:1in,footer:none,
    header:if folios {context align(right,text(font:face,size:11pt,counter(page).display("1")))} else {none})
  set text(font:face,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt,justify:false)
  set table(align:left+top)
  show heading:set text(font:face,size:11pt,weight:"bold")
  show heading:set block(sticky:true,above:2.4pt,below:2.4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):it=>context {
    show figure.caption:cap=>block(sticky:true,breakable:false,cap)
    if it.placement==none and measure(block(width:468pt,it)).height <= 190pt {
      block(breakable:false,it)
    } else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  block(width:100%,above:0pt,below:0pt,sticky:true,
    pad(top:3pt,[#text(size:14pt,weight:"bold",style:"italic")[2027-29 ARF PROPOSAL BODY] #text(size:11pt,weight:"bold",style:"italic")[(four-page limit)]]))
  v(14.2pt)
  let rows=(
    ("justification",[Justification:]),
    ("objectives",[Objectives:]),
    ("body",[Procedures:]),
    ("team-roles",[Co-PI and cooperator roles (if applicable):]),
    ("impact",[Impact:]),
    ("bibliography",[References cited (six maximum, #strong[use full citations]):]),
    ("duration",[Duration of study:]),
  )
  for (i,(key,label)) in rows.enumerate(){
    let has=if key=="bibliography"{(slots.at("bibliography", default: none) not in (none, [], [ ]))}
      else{get(key) not in ([],none) and measure(block(width:468pt,get(key))).height > .1pt}
    block(width:100%,above:0pt,below:0pt,sticky:has,label)
    if has {
      v(2.4pt)
      if key=="bibliography"{render-bib(get(key),size:11pt,leading:2.4pt)}else{
        set par(first-line-indent:(amount:22pt,all:false))
        show heading:set block(above:9.1pt)
        get(key)
      }
    }
    if i + 1 < rows.len(){v(15.9pt)}
  }
}
