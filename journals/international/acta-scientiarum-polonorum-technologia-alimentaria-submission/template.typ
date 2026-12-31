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
  set par.line(numbering:"1",numbering-scope:"document") if mode=="Manuscript" and meta.at("line_numbers",default:true)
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
    let entries=slots.at("bib_entries",default:()).map(e=> if e.lang=="pl" {e+(body:[#e.body \[in Polish\]])} else {e})
    oni-bib-default(mode:"hanging",entries:entries,leading:8.7pt,entry-spacing:8.7pt)
  }
  let capture(content, prompt: true) = {
    show figure: f => context {
      if f.kind in (table,image) {
        let p = oni-parts(f)
        let n = counter(figure.where(kind:f.kind)).at(f.location()).first()
        let nr = if f.numbering == none { none } else { numbering(f.numbering,n) }
        pdf.artifact([#metadata((kind:f.kind,nr:nr,
          body:if p==none {f.body}else{p.body},
          title:if p==none {if f.caption==none {none}else{f.caption.body}}else{p.title},
          translated:if p==none{none}else{p.translated},
          note:if p==none{none}else{p.note}))<ta-object>])
        if prompt {
          block(above:6pt,below:6pt, [#if f.kind == table { [Insert Table] } else { [Insert Figure] } #nr here — #[see end of manuscript.]])
        }
      } else if prompt { f }
    }
    show table: t => pdf.artifact([
      #metadata((kind:table,nr:none,body:t,title:none,translated:none,note:none))<ta-object>
      #if prompt {
        block(above:6pt,below:6pt,[Unnumbered table — #[see end of manuscript.]])
      }
    ])
    if prompt { content } else {
      show selector(text).or(raw).or(quote): none
      show heading: none
      show ref: none
      show math.equation: none
      show footnote: f => context { pdf.artifact([#metadata(f.location())<ta-source-note>]) }
      show list: none
      show enum: none
      show parbreak: none
      pdf.artifact(content)
    }
  }
  if mode == "Cover letter" {
    block(width:100%,text(weight:"bold",size:14pt,meta.title))
    author-info()
    field("Cover letter",s("cover-letter"))
  } else if mode == "Author information" {
    block(width:100%,text(weight:"bold",size:14pt,meta.title))
    author-info()
    pair("Corresponding address",meta.at("correspondence_address",default:""))
    field("Funding Source Declaration",s("funding"))
    field("Acknowledgements",s("acknowledgements"))
    field("Authors contribution",s("author-contributions"))
    field("Conflict of interest",s("competing-interests"))
    field("AI declaration",s("ai-declaration"))
  } else {
    block(width:100%,text(weight:"bold",size:14pt,meta.title))
    author-info()
    if named {pair("Corresponding address",meta.at("correspondence_address",default:""))}
    if meta.keywords_list.len()>0 {pair("Key words",meta.keywords_list.join("; "))}
    let groups=(("Background","abstract-introduction"),("Material and methods","abstract-methods"),("Results","abstract-results"),("Conclusion","abstract-conclusion"))
    if has(s("abstract")) or groups.any(g=>has(s(g.at(1)))) {
      heading(numbering:none)[Summary]
      s("abstract")
      if has(s("abstract")) {parbreak()}
      for (label,key) in groups {
        if kind=="Original paper" {pair(label,s(key))}
        else if has(s(key)) {s(key);parbreak()}
      }
      parbreak()
    }
    capture(flow())
    field("Conflict of interest",s("competing-interests"))
    field("AI declaration",s("ai-declaration"))
    if named {
      field("Funding Source Declaration",s("funding"))
      field("Acknowledgements",s("acknowledgements"))
      field("Authors contribution",s("author-contributions"))
      if has(s("cover-letter")) {block(above:6pt)[The cover letter is available from Export part → Cover letter.]}
    }
    references()
    context {
      for p in query(<ta-object>).map(x=>x.value) {
        pagebreak(weak:true)
        let cap=if p.nr!=none or p.title!=none { [#if p.nr!=none {if p.kind==table {[Table]}else{[Figure]};[ #p.nr.]} #if p.title!=none {p.title}] }else{none}
        figure(p.body,kind:p.kind,numbering:none,supplement:[],caption:cap,outlined:false)
        if p.note!=none {p.note}
        if p.translated!=none {p.translated}
      }
    }
    field("Figure legends",s("figure-legends"))
  }
}
