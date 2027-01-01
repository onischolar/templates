#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let venue=if g("target_journal",d:"mia")=="jmi"{[Journal of Mathematical Inequalities]}else{[Mathematical Inequalities & Applications]}
  set document(title:meta.title,author:authors.map(a=>a.name))
  // Optional estimated printed extent in the official initial-manuscript guide.
  set page(width:150mm,height:225mm,margin:(x:14.1mm,y:17.75mm),numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:3pt,spacing:5pt,justify:true,first-line-indent:0.7em)
  set par.line(numbering:"1",numbering-scope:"document") if g("line_numbers",d:false) and mode in ("main","complete")
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  set math.equation(numbering:"(1)")
  show figure:set par.line(numbering:none)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set par(first-line-indent:0pt)
  let field(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let title()=block(width:100%,below:11pt,align(center,text(size:14pt,weight:"bold",meta.title)))
  let identities()=if named{
    let marked=authors.filter(a=>a.at("corresponding",default:false))
    let fallback=authors.find(a=>has(a.at("email",default:"")))
    let contacts=if marked.len()==0 and fallback!=none{(fallback,)}else{marked}
    set par(first-line-indent:0pt,justify:false)
    for a in authors{
      [#a.name#if a in contacts{super("*")}]
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let address=("department","location","address","country").map(k=>a.at(k,default:"")).filter(has).dedup()
      if units.len()>0 or address.len()>0{[, #(units+address).dedup().join(", ")]}
      if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}
      if has(a.at("orcid",default:"")){[, ORCID: #a.orcid]}
      parbreak()
    }
  }
  let abstract()={
    if has(s("abstract")){block(width:100%,above:8pt,below:8pt)[*Abstract.* #s("abstract")]}
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join("; ")];parbreak()}
    if has(g("msc")){[*Mathematics Subject Classification (2020):* #g("msc")];parbreak()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:3pt,entry-spacing:4pt,hanging-indent:12pt)}else{s("bib_manual")}
  }
  let extra(k,t)={
    heading(numbering:none,t)
    title()
    venue;parbreak()
    identities()
    s(k)
  }
  let supplement()={
    set par.line(numbering:none)
    heading(numbering:none)[Supplementary material]
    title();venue;parbreak();identities()
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplement")
  }
  if mode=="cover"{if named{extra("cover-letter",[Cover letter])}}
  else if mode=="reply"{if named{extra("reply-to-reviewers",[Reply to reviewers])}}
  else if mode=="supplement"{supplement();refs()}
  else{
    title();identities();abstract()
    s("body");s("figures");s("tables")
    if has(s("appendix")){heading(numbering:none)[Appendix];s("appendix")}
    if named and (has(s("acknowledgements")) or has(s("funding"))){
      heading(numbering:none)[Acknowledgements]
      for k in ("acknowledgements","funding"){if has(s(k)){s(k);parbreak()}}
    }
    field(if named{"ai-declaration"}else{"ai-declaration-blind"},[Use of AI tools])
    refs()
    if mode=="complete"{
      if has(s("supplement")){pagebreak(weak:true);supplement()}
      if named and has(s("cover-letter")){pagebreak(weak:true);extra("cover-letter",[Cover letter])}
      if named and has(s("reply-to-reviewers")){pagebreak(weak:true);extra("reply-to-reviewers",[Reply to reviewers])}
    }
  }
}
