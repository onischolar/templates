#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let full=m("stage",d:"eoi")=="full"
  let part=m("part",d:"research")
  set document(title:m("title"))
  set page(paper:"a4",margin:20mm,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",region:"NZ",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:0pt,spacing:4pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:4pt,below:4pt)
  set figure(gap:9pt)
  show figure:set par(spacing:6pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:0pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:0pt,spacing:0pt,justify:false)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:0pt,spacing:0pt)
  let fresh()=pagebreak(weak:true)
  let sec(label,it,new:false)=if has(it){if new{fresh()};heading(level:1,label);it}
  let bib(label)=if has(s("bibliography")){
    fresh()
    heading(level:1,label)
    render-bib(s("bibliography"),size:12pt,leading:0pt,entry-spacing:4pt,hanging-indent:10mm)
  }
  if m("draft_title",d:"no")=="yes" and has(m("title")){heading(level:1,m("title"))}
  if part=="translation"{
    if has(s("body")){s("body")}else if has(m("title")){m("title")}
  }else if part=="roles"{
    if full{
      sec([3g. Timetable],s("timetable"))
      sec([3h. Roles and Resources],s("roles-resources"))
      sec([3i. Ethical or Regulatory Obligations],s("ethical-obligations"))
    }else{
      sec([3d. Roles and Resources],s("roles-resources"))
    }
    if has(s("body")){s("body")}
  }else if full{
    sec([3a. Background],s("background"))
    sec([3b. Overall Aim of the Research],s("overall-aim"))
    let body=if has(s("proposed-research")) and has(s("body")){[ #s("proposed-research") #parbreak() #s("body") ]}else if has(s("proposed-research")){s("proposed-research")}else{s("body")}
    sec([3c. Proposed Research],body)
    if m("vision",d:"no")=="yes" or has(s("vision-matauranga")){
      sec([3d. Vision Mātauranga],s("vision-matauranga"))
    }
    sec([3e. Benefit and Rationale Statement],s("benefit"),new:true)
    bib([3f. References])
    if not (has(s("background")) or has(s("overall-aim")) or has(body) or has(s("vision-matauranga")) or has(s("benefit")) or has(s("bibliography"))) and m("draft_title",d:"no")=="no" and has(m("title")){m("title")}
  }else{
    let body=if has(s("abstract")) and has(s("body")){[ #s("abstract") #parbreak() #s("body") ]}else if has(s("abstract")){s("abstract")}else{s("body")}
    sec([3a. Abstract],body)
    sec([3b. Benefit Statement],s("benefit"),new:true)
    bib([3c. References])
    if not (has(body) or has(s("benefit")) or has(s("bibliography"))) and m("draft_title",d:"no")=="no" and has(m("title")){m("title")}
  }
}
