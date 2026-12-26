#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  set document(title:if has(m("title")){m("title")}else{"Research proposal"})
  set page(paper:"us-letter",margin:25.4mm,numbering:none,number-align:center+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:10pt,below:5pt)
  set figure(gap:7pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:2pt,spacing:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:2pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  let sec(k,label)={if has(s(k)){heading(level:1,label);s(k);parbreak()}}
  let refs()={if has(s("bibliography")){heading(level:1,[References]);render-bib(s("bibliography"),size:12pt,leading:2pt,entry-spacing:3pt,hanging-indent:8mm)}}
  let all()={
    if has(m("title")){heading(level:1,m("title"))}
    sec("abstract",[Summary])
    sec("category-1","Data or Research Product Category 1: category; access and limitations; metadata standard; provenance; archiving; sharing timeline; retention; accountability")
    sec("category-2","Data or Research Product Category 2: category; access and limitations; metadata standard; provenance; archiving; sharing timeline; retention; accountability")
    sec("category-3","Data or Research Product Category 3: category; access and limitations; metadata standard; provenance; archiving; sharing timeline; retention; accountability")
    sec("category-4","Data or Research Product Category 4: category; access and limitations; metadata standard; provenance; archiving; sharing timeline; retention; accountability")
    sec("no-data","Justification if no detailed DMSP is needed")
    if has(s("body")){s("body")}
    refs()
    sec("appendix",[Appendix])
  }
  all()
}
