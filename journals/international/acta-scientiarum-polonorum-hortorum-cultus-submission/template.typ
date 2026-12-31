#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default:none)
  let has(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let au = if named { meta.authors } else { () }
  let mode = meta.at("export_part", default:"Manuscript")
  let kind = meta.at("article_type",default:"Original paper")
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8.7pt,spacing:14.7pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:16pt,below:8.7pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show figure: set block(above:8pt,below:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption: set block(width:100%,sticky:true)
  show figure.caption: set align(left)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:4pt)
  set math.equation(numbering:"(1)")
  let pair(label,content) = if has(content) {block(width:100%,[*#label:* #content])}
  let field(label,content) = if has(content) {heading(numbering:none,label);content}
  let author-name(a) = {
    let w = a.name.split(" ")
    let given = a.at("given_name",default:if w.len()>1 {w.slice(0,-1).join(" ")} else {""})
    let surname = a.at("family_name",default:w.last())
    if has(given) { [#given ] }
    upper(surname)
  }
  let author-info() = if named {
    for a in au {
      block(width:100%,strong(author-name(a)))
      if has(a.at("affiliation",default:"")) {block(width:100%,a.at("affiliation",default:""))}
      pair("E-mail",a.at("email",default:""))
      pair("ORCID",a.at("orcid",default:""))
    }
    s("author-note")
  }
  let flow() = {
    field("Introduction",s("introduction"))
    s("body")
    field("Conclusions",s("conclusion"))
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:(..ns)=>[Appendix #numbering("A.1",..ns.pos())])
      s("appendix")
    }
    s("tables")
    s("figures")
  }
  let references() = if has(s("bibliography")) or has(slots.at("bib_manual",default:none)) {
    heading(numbering:none)[References]
    let manual=slots.at("bib_manual",default:none)
    if has(manual) {manual}
    let entries=slots.at("bib_entries",default:())
    oni-bib-default(mode:"hanging",entries:entries,leading:8.7pt,entry-spacing:8.7pt)
  }
  if mode == "Cover letter" {
    block(width:100%,strong(meta.title))
    author-info()
    field("Cover letter",s("cover-letter"))
  } else {
    block(width:100%,text(weight:"bold",size:14pt,meta.title))
    author-info()
    pair("Abstract",s("abstract"))
    if meta.keywords_list.len()>0 {pair("Key words",meta.keywords_list.join("; "))}
    flow()
    if named {field("Source of research funding",s("funding"))}
    field("Conflict of interest",s("competing-interests"))
    field("Declaration of the use of genAI tools",s("ai-declaration"))
    if named {
      field("Authors contribution",s("author-contributions"))
      field("Acknowledgements",s("acknowledgements"))
      if has(s("cover-letter")) {block(above:6pt)[The cover letter is available from Export part → Cover letter.]}
    }
    references()
    field("Figure legends",s("figure-legends"))
  }
}
