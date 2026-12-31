#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:))={
  show: oni-academic-defaults.with(quote-inset:(x:.5cm))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let article=g("article_type",d:"article")
  let size=if article=="article"{12pt}else{10pt}
  let lead=size*.15
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:size,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5cm,all:false),leading:lead,spacing:lead,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:size)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular")
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show quote.where(block:true):set block(above:8pt,below:8pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set footnote.entry(gap:3pt,indent:0pt)
  set figure(gap:5pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  if has(meta.title){block(width:100%,below:12pt,sticky:true,text(weight:if article=="article"{"bold"}else{"regular"},style:if article=="article"{"normal"}else{"italic"},meta.title))}
  if authors.len()>0{
    let bio=authors.map(a=>{
      let u=a.affiliation_list.map(x=>x.at("name",default:"")).filter(has).join("; ")
      (a.name,u,a.at("present_address",default:""),a.at("email",default:""),a.at("orcid",default:"")).filter(has).join(", ")
    }).join("; ")
    block(width:100%,below:12pt,[
      #authors.map(a=>a.name).join(", ")
      #if has(bio) or present("author-note") or present("acknowledgements"){
        footnote([#bio. #if present("author-note"){s("author-note")} #if present("acknowledgements"){s("acknowledgements")}])
      }
    ])
  }
  if has(g("word_count")){block([Word count (including footnotes): #g("word_count")])}
  if present("abstract") or meta.keywords_list.len()>0{
    pad(x:.5cm,{
      set text(size:12pt)
      set par(first-line-indent:0pt,leading:1.8pt,spacing:3pt)
      if present("abstract"){block(sticky:true,strong([Abstract]));s("abstract");parbreak()}
      if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    })
  }
  s("body")
  s("figures")
  s("tables")
  if present("appendix"){{
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:"Appendix")
    show heading.where(level:1):h=>block(width:100%,[Appendix #counter(heading).display("A") #h.body])
    s("appendix")
  }}
  if named{section("Funding","funding")}
  section("Conflicts of interest",safe("conflicts"))
  section("Ethics",safe("ethics"))
  section("Data availability",safe("data-availability"))
  let changed-style=has(g("style")) and g("style") not in ("https://cdn.jsdelivr.net/gh/onischolar/templates@main/journals/international/asia-pacific-journal-of-ocean-law-and-policy-submission/citation.csl","asia-pacific-journal-of-ocean-law-and-policy-submission")
  if changed-style and present("bibliography"){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:0pt)
  }else if present("bib_manual"){
    heading(numbering:none)[Additional source notes]
    s("bib_manual")
  }
}
