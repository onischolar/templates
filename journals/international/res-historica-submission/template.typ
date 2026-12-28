#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let m(k, default:"") = { let v=meta.at(k,default:default); if v==none{default}else{v} }
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let blind=m("is_blind",default:false)
  let authors=if blind{()}else{m("authors",default:())}
  let face=("Times New Roman",)+latin-serif
  let row(body,size:12pt,al:left,weight:"regular",style:"normal",gap:6pt,hold:false,just:false,lead:8.7pt)=block(width:100%,below:gap,sticky:hold,{
    set text(size:size,weight:weight,style:style)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:just)
    align(al,body)
  })
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:face,size:12pt,lang:"pl",region:"PL",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12pt,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(indent:12pt,separator:line(length:32mm,stroke:.45pt),clearance:10pt,gap:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt,justify:true)
  if authors.len()>0 {
    row(authors.map(a=>a.at("name",default:"")).join(", "),al:center,gap:12pt)
    let units=authors.map(a=>a.at("affiliation_list",default:())).flatten().map(u=>u.at("name",default:"")).filter(has).dedup()
    for u in units {row(u,al:center,size:10pt,gap:4pt)}
    for a in authors {
      let details=(a.at("orcid",default:""),a.at("email",default:"")).filter(has)
      if details.len()>0{row([#a.at("name",default:"") · #details.join(" · ")],al:center,size:10pt,gap:4pt)}
    }
  }
  row(m("title"),al:center,gap:12pt,hold:true)
  if has(m("title_en")) {row(text(lang:"en",m("title_en")),al:center,style:"italic",gap:12pt,hold:true)}
  if has(m("reviewed_book")) {row(m("reviewed_book"),al:center,gap:12pt,hold:true)}
  if has(s("abstract")) {
    row([Streszczenie],al:center,weight:"bold",gap:6pt,hold:true)
    row(s("abstract"),just:true,gap:6pt)
  }
  let plkw=m("keywords_list",default:())
  if plkw.len()>0 {row([#strong[Słowa kluczowe:] #plkw.join("; ")],gap:12pt)}
  if has(s("abstract-en")) {
    row(text(lang:"en",[Abstract]),al:center,weight:"bold",gap:6pt,hold:true)
    row(text(lang:"en",s("abstract-en")),just:true,gap:6pt)
  }
  let enkw=m("keywords_en_list",default:())
  if enkw.len()>0 {row(text(lang:"en",[#strong[Key words:] #enkw.join("; ")]),gap:12pt)}
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(center)
  show heading.where(level:2):set text(style:"italic")
  set math.equation(numbering:"(1)")
  set figure(numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Ryc.])
  show figure.where(kind:table):set figure(supplement:[Tabela],gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set text(size:10pt)
  show figure:set block(above:8pt,below:8pt)
  show: oni-figures.with(layout:p=>{
    p.words
    if p.kind==table {
      block(width:100%,sticky:true,below:7pt,align(left,p.captions))
      align(left,p.body)
    } else {
      align(center,p.body)
      block(width:100%,above:5pt,align(center,p.captions))
    }
    if p.note!=none{block(width:100%,above:3pt,align(left,p.note))}
    p.footnotes
  })
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  if has(s("body")){s("body")}
  if has(s("appendix")){heading[Załącznik];s("appendix")}
  if not blind and has(s("acknowledgements")){heading[Podziękowania];s("acknowledgements")}
  if not blind and has(m("funding")){heading[Finansowanie];m("funding")}
  if has(s("archival-sources")) or has(s("printed-sources")) or has(s("bibliography")) {
    heading[Bibliografia]
    if has(s("archival-sources")){heading(level:2)[Źródła archiwalne];s("archival-sources")}
    if has(s("printed-sources")){heading(level:2)[Źródła drukowane];s("printed-sources")}
    if has(s("bibliography")){
      if has(s("archival-sources")) or has(s("printed-sources")) {heading(level:2)[Opracowania]}
      {set par(justify:false);render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:18pt)}
    }
  }
}
