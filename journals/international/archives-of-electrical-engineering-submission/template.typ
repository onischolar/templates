#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode=meta.at("export_part",default:"Manuscript")
  let named=not meta.is_blind
  let au=if named {meta.authors}else{()}
  let short=meta.at("short_title",default:"")
  let doi=meta.at("doi",default:"")
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:38mm)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:3pt,spacing:3pt,first-line-indent:(amount:5mm,all:true))
  set heading(numbering:"1.1.")
  show heading:set block(above:14pt,below:13pt,sticky:true)
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(width:100%)
  show heading.where(level:2):set text(size:10pt,weight:"bold")
  show heading.where(level:3):set text(size:10pt,weight:"bold",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular",style:"italic")
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:set text(size:9pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(center)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:4pt,stroke:0.5pt)
  show table:set text(size:9pt)
  set math.equation(numbering:"(1)")
  let field(label,content)=if has(content) {heading(level:2,numbering:none,label);content}
  let authors()=if named and au.len()>0 {
    for a in au {
      block(width:100%,align(center,[*#a.name* #a.at("affiliation",default:"")]))
      if has(a.at("email",default:"")) {block(width:100%,align(center,a.email))}
      if has(a.at("orcid",default:"")) {
        let oid=if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid}
        block(width:100%,align(center,link(oid,oid)))
      }
    }
    s("author-note")
  }
  block(width:100%,align(center,text(size:8pt,weight:"bold",font:latin-sans,[ARCHIVES OF ELECTRICAL ENGINEERING])))
  if has(doi) {block(width:100%,align(center,text(size:9pt,[DOI #doi])))}
  block(above:20pt,below:20pt,width:100%,align(center,par(justify: false, first-line-indent: 0pt, text(size:16pt,weight:"bold",hyphenate:false,meta.title))))
  if mode=="Title page" or mode=="Complete" {authors()}
  if mode=="Title page" {
    if has(short) {block([*Short title:* #short])}
  } else {
    if mode=="Manuscript" and named {authors()}
    if has(short) {block(align(center,text(size:9pt,short)))}
    block(width:100%,inset:(left:10mm,right:10mm),{
      set text(size:9pt)
      set par(leading:1.35pt,spacing:1.35pt,first-line-indent:0pt)
      if has(s("abstract")) {[*Abstract:* #s("abstract")];parbreak()}
      if meta.keywords_list.len()>0 {[*Key words:* #meta.keywords_list.sorted().join(", ")]}
    })
    if has(s("introduction")) {heading([Introduction]);s("introduction")}
    s("body")
    if has(s("conclusion")) {heading([Conclusions]);s("conclusion")}
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>[Appendix #numbering("A.1",..ns.pos())])
      s("appendix")
    }
    s("tables");s("figures")
    field("Figure legends",s("figure-legends"))
    if named {field("Acknowledgements",s("acknowledgements"));field("Funding",s("funding"));field("Author contributions",s("author-contributions"))}
    field("Competing interests",s("competing-interests"))
    field("Ethical approval",s("ethics-statement"))
    field("AI declaration",s("ai-declaration"))
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(level:2,numbering:none,[References])
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
      s("bib_manual")
      oni-bib-default(mode:"grid",entries:s("bib_entries"),leading:1.35pt,entry-spacing:1.35pt)
    }
  }
}
