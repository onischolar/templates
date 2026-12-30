#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let section(t,k)=if has(s(k)){heading(numbering:none,t);s(k)}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1.25in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:false),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(sticky:true,above:24pt,below:15.6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
  show figure.caption:set text(size:11pt)
  set table(inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  let proof-page()={
    heading(numbering:none)[Proof contact]
    if has(g("short_title")){block([#strong[Running title:] #g("short_title")])}
    if named{
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0 and authors.len()==1{contacts=authors}
      for a in contacts{
        block(strong(a.name))
        for v in units(a)+(a.at("address",default:""),a.at("email",default:"")).filter(has){block(v)}
      }
      s("proof-contact")
    }
  }
  if mode=="proof-contact"{proof-page();return}
  block(width:100%,above:6pt,below:10pt,align(center,text(size:16pt,weight:"bold",meta.title)))
  if has(g("msc")){footnote(numbering:n=>[],[#strong[AMS subject classifications:] #g("msc")]);counter(footnote).update(0)}
  if named{
    for a in authors{
      block(width:100%,above:4pt,below:4pt,align(center,{
        a.name
        if a.at("corresponding",default:false){[ (corresponding author)]}
        for v in units(a)+(a.at("address",default:""),a.at("email",default:""),a.at("present_address",default:""),a.at("orcid",default:"")).filter(has){linebreak();text(size:11pt,v)}
        if has(a.at("note",default:"")){footnote(a.note)}
      }))
    }
    if has(s("author-note")){footnote(s("author-note"))}
    if has(s("funding")){footnote(s("funding"))}
  }
  if has(s("abstract")){block(above:6pt,below:6pt,[#strong[Abstract.] #s("abstract")])}
  if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
  s("body")
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:[Appendix])
    show heading.where(level:1):h=>context{block(sticky:true,above:24pt,below:15.6pt,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))}
    s("appendix")
  }
  if named{section([Acknowledgements],"acknowledgements")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:8pt)}else{s("bib_manual")}
  }
  if has(s("supplementary")){section([Supplementary material],"supplementary")}
  if has(g("short_title")) or (named and (has(s("proof-contact")) or authors.any(a=>a.at("corresponding",default:false)))){
    pagebreak(weak:true)
    proof-page()
  }
}
