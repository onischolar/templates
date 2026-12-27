#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))=context {
  show:oni-academic-defaults
  let get(k)=slots.at(k,default:[])
  let has(k)=get(k) not in (none,[],[ ],"") and measure(block(width:468pt,get(k))).height > .1pt
  let t=meta.at("title",default:"")
  let title=if t in (none,""){"Project Title"}else{t}
  let refs=slots.at("bib_entries",default:()).len()>0 or has("bibliography")
  set document(title:title,author:())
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
    if it.placement==none and measure(block(width:468pt,it)).height <= 180pt {
      block(breakable:false,it)
    } else {it}
  }
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let section(label,present)=block(width:100%,above:9pt,below:6pt,sticky:present,text(weight:"bold",label))
  block(width:100%,above:0pt,below:10pt,sticky:true,text(size:15pt,top-edge:1em,weight:"bold",title))
  for (k,label) in (
    ("abstract","Abstract"),
    ("introduction","Introduction"),
    ("objectives","Objectives"),
    ("body","Methodology"),
    ("significance","Significance"),
    ("evaluation","Evaluation"),
    ("dissemination","Dissemination"),
    ("existing-support","Existing Support"),
    ("previous-work","Previous Work"),
    ("external-support","External Support Plans"),
  ){
    let present=has(k)
    if k=="introduction" and present{
      let intro-content=get(k)
      let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
      let root=intro-nodes.position(it=>it.func()==heading and it.depth==1)
      if root==none{section(label,present);intro-content}else{
        for item in intro-nodes{
          if item.func()==heading and item.depth==1{{
            set heading(numbering:none)
            show heading:it=>section(it.body,true)
            item
          }}else{item}
        }
      }
    }else{section(label,present);if present{get(k)}}
  }
  section("References Cited",refs)
  if refs{render-bib(get("bibliography"),size:11pt,leading:5pt,entry-spacing:5pt)}
}
