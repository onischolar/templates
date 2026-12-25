#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let part(k)=slots.at(k,default:none)
  let has(k)=part(k) not in (none,[],[ ])
  let names=if not meta.is_blind {meta.authors.map(a=>a.name).filter(x=>x!="")} else {()}
  let title=if meta.title in (none,[], "") {[Project description]} else {meta.title}
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    if p.above {p.words;p.captions;v(4pt);p.body} else {p.body;p.captions}
    if p.note!=none {block(above:0.4em,align(left,text(size:11pt,p.note)))}
    p.footnotes
  })
  set document(title:title,author:names)
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:5.5pt,spacing:5.5pt)
  set heading(numbering:"1.1",supplement:[Section])
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:5.5pt,below:5.5pt,sticky:true)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:5.5pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:4pt)
  set table(align:left+top,inset:3pt)
  show table.cell:set text(size:11pt)
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(leading:5.5pt)
  if meta.title not in (none,[], "") {
    block(text(size:14pt,weight:"bold",meta.title))
  }
  if names.len()>0 {block(names.join(", "))}
  let components=(
    ("state-of-research",[State of the art of relevant international research]),
    ("objectives",[Aims and hypotheses or research questions]),
    ("originality",[Originality and scientific or scholarly innovation]),
    ("body",[Methods]),
    ("schedule",[Work plan and timeline]),
    ("research-partners",[Associated research partners]),
    ("cooperation",[National and international cooperation partners]),
    ("qualifications",[Academic and project-relevant qualifications]),
    ("ethics",[Ethical, safety-related and regulatory aspects]),
    ("gender",[Sex-specific and gender-related aspects]),
  )
  let cvs=("cv-pi","cv-participant-1","cv-participant-2","cv-participant-3")
  if components.any(x=>has(x.first())) or ("bibliography","in-kind","funding","sustainability","collaboration-letters").any(has) or cvs.any(has) {
    outline(title:[Table of contents],depth:3)
    for (k,head) in components {
      if k not in ("research-partners","cooperation") or has(k) {
        heading(level:1,head)
        if has(k) {
          set heading(offset:1)
          {
            set par(spacing:11pt)
            show table.cell: set par(spacing:5.5pt)
            show figure.caption: set par(spacing:5.5pt)
            show footnote.entry: set par(spacing:5.5pt)
            part(k)
          }
        }
      }
    }
    set heading(numbering:none,supplement:[Annex])
    if has("bibliography") {
      pagebreak(weak:true)
      heading(level:1,[Annex 1: References])
      render-bib(part("bibliography"),size:11pt,leading:5.5pt,entry-spacing:5.5pt)
    }
    if has("in-kind") or has("funding") {
      pagebreak(weak:true)
      heading(level:1,[Annex 2: Research institution and financial aspects])
      heading(level:2,[a) In-kind contributions])
      if has("in-kind"){part("in-kind")}
      heading(level:2,[b) Funding requested])
      if has("funding"){part("funding")}
    }
    if cvs.any(has) and not meta.is_blind {
      pagebreak(weak:true)
      heading(level:1,[Annex 3: CVs and previous research achievements])
      for k in cvs {
        if has(k) {
          if k!="cv-pi" {pagebreak(weak:true)}
          part(k)
        }
      }
    }
    if has("sustainability") {
      pagebreak(weak:true)
      heading(level:1,[Annex 4: Ecological sustainability in the research process])
      part("sustainability")
    }
    if has("collaboration-letters") and not meta.is_blind {
      pagebreak(weak:true)
      heading(level:1,[Annex 5: Collaboration letters])
      part("collaboration-letters")
    }
  }
}
