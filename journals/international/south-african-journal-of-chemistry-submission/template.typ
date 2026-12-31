#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let meta = if meta.is_blind { meta + (ai_declaration: meta.at("ai_declaration_blind", default: "")) } else { meta }
  show: oni-academic-defaults.with(table-align:left)
  let m(k, default:"") = { let x=meta.at(k,default:default); if x==none {default}else{x} }
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none,"",[],[ ])
  let blind=m("is_blind",default:false)
  let authors=if blind{()}else{m("authors",default:())}
  let orgs=authors.map(a=>a.at("affiliation_list",default:())).flatten().map(u=>u.at("name",default:"")).filter(has).dedup()
  let row(body,size:12pt,weight:"regular",style:"normal",gap:6pt,lead:6pt,al:left,just:false,hold:false)=block(width:100%,below:gap,sticky:hold,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:just)
    align(al,text(size:size,weight:weight,style:style,body))
  })
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"ZA",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
  set par.line(numbering:if m("line_numbers",default:false) {n=>text(size:8pt,str(n))} else {none},numbering-scope:"document",number-margin:left,number-clearance:10pt)
  show table.cell:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  row(m("title"),size:14pt,weight:"bold",al:center,gap:6pt,hold:true)
  if authors.len()>0 {
    let correspondence=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
    let author-line=authors.map(a=>{
      let u=a.at("affiliation_list",default:()).map(x=>x.at("name",default:"")).filter(n=>n in orgs).dedup()
      [#a.at("name",default:"")#if u.len()>0 {super(u.map(n=>str(orgs.position(x=>x==n)+1)).join(","))}#if a in correspondence {
        footnote(numbering:n=>text("*"),[To whom correspondence should be addressed: Email: #a.email])
      }]
    }).join([, ])
    row(author-line,al:center,hold:true)
    for (i,u) in orgs.enumerate() {
      row([#super(str(i+1)) #u],style:"italic",al:center,gap:6pt)
    }
    if correspondence.len()>0 {counter(footnote).update(0)}
  }
  if has(s("abstract")) {
    row([ABSTRACT],weight:"bold",gap:6pt,hold:true)
    row(s("abstract"),just:true,gap:6pt)
  }
  let kw=m("keywords_list",default:())
  if kw.len()>0 {row([#strong[KEYWORDS:] #kw.join("; ")],gap:10pt)}
  set heading(numbering:none)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):it=>block(width:100%,sticky:true,above:12pt,below:6pt,upper(it.body))
  show heading.where(level:2):set text(style:"italic")
  set figure(numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table],gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show figure.caption:set text(size:12pt)
  show figure.caption:c=>context [#if c.numbering!=none {strong[#c.supplement #c.counter.display(c.numbering). ]}#c.body]
  show figure:set block(above:8pt,below:8pt)
  show: oni-figures.with(layout:p=>{
    p.words
    if p.kind==table {
      block(width:100%,sticky:true,below:7pt,align(left,p.captions))
      align(left,p.body)
    } else {
      align(center,p.body)
      block(width:100%,above:5pt,align(left,p.captions))
    }
    if p.note!=none {block(width:100%,above:3pt,align(left,p.note))}
    p.footnotes
  })
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)")
  if has(s("body")) {set par(spacing:12pt);s("body")}
  if has(s("appendix")) {heading[Supplementary information];{set par(spacing:12pt);s("appendix")}}
  if not blind and (has(s("acknowledgements")) or has(m("funding"))) {
    heading[Acknowledgements]
    if has(s("acknowledgements")) {s("acknowledgements")}
    if has(m("funding")) {m("funding")}
  }
  if not blind and has(s("author-contributions")) {heading[Author contributions];s("author-contributions")}
  if has(m("competing_interests")) {heading[Declaration of competing/financial interests];m("competing_interests")}
  if has(m("ai_declaration")) {heading[Declaration of generative AI and AI-assisted technologies];m("ai_declaration")}
  let orcids=authors.filter(a=>has(a.at("orcid",default:"")))
  if orcids.len()>0 {
    heading[Author ORCID IDs]
    for a in orcids {[#a.name: #a.orcid];parbreak()}
  }
  if has(s("bibliography")) {
    heading[References]
    render-bib(s("bibliography"),size:12pt,leading:4pt,hanging-indent:18pt,entry-spacing:6pt)
  }
}
