#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset: (left:10mm,right:10mm))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))

  let face=("Charter",)+latin-serif
  let sans=("Fira Sans",)+latin-sans
  let pub=g("publication")
  let yr=g("publication_year")
  let lic=g("license")
  let doi=g("article_doi")
  let conf=g("conference_name")
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:30mm),numbering:none,
    footer:context {
      if counter(page).get().first()==1{
        if named and (has(pub) or has(conf) or has(lic) or has(doi)){
          set text(font:sans,size:8pt)
          set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
          line(length:100%,stroke:.7pt)
          let details=(if authors.len()>0{authors.map(a=>a.name).join(", ")}else{""},yr,meta.title,conf,pub,doi).filter(has)
          details.join(". ")
          if has(lic){parbreak();lic}
          parbreak()
          [EUSSET Digital Library: #text("https://dl.eusset.eu/")]
        }
      }else{align(center,text(font:face,size:12pt,counter(page).display("1")))}
    })
  set text(font:face,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:5mm,justify:true,leading:3pt,spacing:3pt)
  set heading(numbering:"1.1")
  show heading:set text(font:face,size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:18pt)
  show heading.where(level:1):set block(above:24pt,below:12pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:2):set block(above:18pt,below:9pt)
  set figure(gap:12pt)
  set figure.caption(separator:[. ])
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set text(font:face,size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:bottom)
  show table:set text(font:face,size:10pt)
  set table(inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show quote.where(block:true):set block(above:2mm,below:2mm)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:1pt)
  block(width:100%,text(font:sans,size:22pt,weight:"bold",meta.title))
  if has(g("subtitle")){v(6pt);block(width:100%,text(font:sans,size:18pt,g("subtitle")))}
  if authors.len()>0{
    v(6pt)
    set text(font:sans,size:10pt)
    set par(first-line-indent:(amount:0pt,all:true),leading:3pt,spacing:3pt,hanging-indent:5mm)
    for a in authors{
      text(size:12pt,a.name)
      if has(a.at("affiliation",default:"")){[ · #a.affiliation]}
      if has(a.at("email",default:"")){[ · #emph(a.email)]}
      parbreak()
    }
  }
  if has(s("teaser")){
    v(8pt)
    s("teaser")
  }
  if has(s("abstract")) or meta.keywords_list.len()>0{
    v(24pt)
    set text(font:sans,size:10pt)
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:4pt)
    if has(s("abstract")){[*Abstract.* #s("abstract")];parbreak()}
    if meta.keywords_list.len()>0{[*Keywords.* #meta.keywords_list.join(", ")];parbreak()}
  }
  v(24pt)

  slots.body
  if named and has(s("acknowledgements")){heading(numbering:none)[Acknowledgments];s("acknowledgements")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:3pt,entry-spacing:3pt)}
    else if has(s("bib_manual")){render-bib(s("bib_manual"),size:10pt,leading:3pt,entry-spacing:3pt)}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
}

