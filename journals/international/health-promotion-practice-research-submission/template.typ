#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  let main = mode in ("manuscript", "revision")
  let complete = mode == "complete"
  let named = not meta.is_blind and mode not in ("supplement", "artwork")
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: top + right)
  set text(font: ("Times New Roman",)+latin-serif, lang: "en", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document") if main and meta.at("line_numbers",default:true)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 17pt, below: 10pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  set figure(gap: 6pt)
  show figure: set block(above: 10pt, below: 10pt)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%)
  show figure.caption.where(position: top): set block(sticky: true, below: 5pt)
  set table(align: left + top, inset: (x: 5pt, y: 4pt))
  show table.cell: set par(justify: false, leading: 15.6pt, first-line-indent: 0pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 4pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let field(label, value, level: 1) = {
    if has(value) {
      heading(level: level, numbering: none, outlined: false, label)
      value
      parbreak()
    }
  }
  let pair(label, value) = {
    if has(value) { [*#label:* #value]; parbreak() }
  }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering: none, outlined: false)[References]
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
      else { s("bib_manual") }
    }
  }
  let title-page() = {
    if has(meta.title) { block(width: 100%, sticky: true, below: 12pt, text(size: 16pt, weight: "bold", meta.title)) }
    let degrees = meta.at("author_degrees", default: "").split(";")
    let jobtitles = meta.at("author_titles", default: "").split(";")
    if authors.len() > 0 {
      for (i, a) in authors.enumerate() {
        let tags = units(a).map(u => str(orgs.position(v => v == u) + 1)).join(",")
        let degree = degrees.at(i, default: "")
        [#a.name#if has(degree) { [, #degree] }#if has(tags) { super(tags) }]
        let job = jobtitles.at(i, default: "")
        if has(job) { [, #job] }
        parbreak()
      }
      for (i,u) in orgs.enumerate() { [#super(str(i + 1)) #u]; parbreak() }
      for a in authors.filter(a => a.at("corresponding", default:false)) {
        pair([Correspondence], [#a.name#if has(a.at("email", default:"")) { [, #a.email] }])
      }
      if authors.any(a => has(a.at("orcid", default:""))) {
        pair([ORCID], authors.filter(a => has(a.at("orcid", default:""))).map(a => [#a.name: #a.orcid]).join([; ]))
      }
    }
    if named {
      for (k,l) in (("correspondence_address",[Address]),("correspondence_phone",[Telephone]),("running_title",[Running title]),("word_count",[Word count]),("abstract_word_count",[Abstract word count]),("figure_table_count",[Figures and tables])) {
        pair(l, meta.at(k, default:""))
      }
      pair([Acknowledgments], s("acknowledgements"))
      pair([Author contributions], s("author-contributions"))
      pair([CRediT], s("credit"))
      pair([Declaration of competing interests], s("conflict-of-interest"))
      pair([Funding], s("funding"))
      pair([Author biographies],s("author-biographies"))
      if meta.keywords_list.len()>0 { pair([Keywords],meta.keywords_list.join("; ")) }
    }
  }
  let abstract-block() = {
    let abstracts = ("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions")
    if abstracts.any(k=>has(s(k))) {
      heading(numbering:none,outlined:false)[Abstract]
      for k in abstracts { if has(s(k)) { s(k); parbreak() } }
    }
    pair([Trial registration], meta.at("trial_registration", default:""))
    if meta.keywords_list.len() > 0 { pair([Keywords], meta.keywords_list.join("; ")) }
  }
  let method-notes(level: 2) = {
    field([Ethical considerations],s(if not meta.is_blind {"ethics"} else {"anonymous-ethics"}),level:level)
    field([Informed consent],s("consent"),level:level)
  }
  let art-number(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let art-anchor(kind,n)=label("submission-art-" + (if kind==table {"table"} else {"figure"}) + "-" + str(n))
  let record-art(f)=context {
    let p=oni-parts(f)
    if p==none { return f }
    pdf.artifact([#metadata((kind:f.kind,n:art-number(f),numbering:f.numbering,supplement:f.supplement,origin:f.location(),body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if mode!="artwork" and f.numbering!=none {
      let label=if f.kind==table {[Table]}else{[Figure]}
      block(width:100%,above:8pt,below:8pt,align(center,[Insert #label #numbering(f.numbering,art-number(f)) here]))
    } else if mode!="artwork" {
      block(width:100%,above:8pt,below:8pt,align(center,[Insert this unnumbered item here; add a numbered caption for submission.]))
    }
  }
  show ref:r=>context {
    let f=r.element
    if f!=none and f.func()==figure and query(<submission-art>).any(m=>m.value.origin==f.location()) {
      let tag=if r.supplement==auto {f.supplement} else {r.supplement}
      link(art-anchor(f.kind,art-number(f)), [#if tag!=none { [#tag ] }#numbering(f.numbering,art-number(f))])
    } else { r }
  }
  let deferred-art(kind)=context {
    for item in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind) {
      if item.n!=none {pdf.artifact([#metadata(none)#art-anchor(kind,item.n)])}
      let title=if item.n!=none {block(width:100%,above:8pt,below:5pt,sticky:kind==table,[
        #strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none { item.title }
      ])}
      if kind==table { title; item.body } else { align(center,item.body); title }
      if item.translated!=none { block(item.translated) }
      if item.note!=none { block(item.note) }
      item.footnotes
    }
  }
  let print-body() = {
    show figure.where(kind:image): record-art
    show figure.where(kind:table): record-art
    let contents = s("body")
    let titles = ([Methods], [METHODS], [Method], [Materials and Methods], [Materials and methods], [Design and methods], [Methods/Methodology], [Methodology])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in titles
    let in-body = has(contents) and contents.at("children", default: (contents,)).any(is-method)
    field([Introduction], s("introduction"))
    field([Conceptual framework],s("conceptual-framework"))
    field([Methods], s("methods"))
    if has(s("methods")) { method-notes() }
    if has(contents) {
      if in-body and not has(s("methods")) {
        let level = none
        let inserted = false
        for el in contents.at("children", default: (contents,)) {
          if level != none and el.func() == heading and el.depth <= level and not inserted {
            method-notes(level: level + 1)
            inserted = true
          }
          el
          if is-method(el) and level == none { level = el.depth }
        }
        if level != none and not inserted { method-notes(level: level + 1) }
      } else { contents }
      parbreak()
    }
    if not has(s("methods")) and not in-body { method-notes(level:1) }
    field([Results], s("results"))
    field([Discussion], s("discussion"))
    field([Conclusion], s("conclusions"))
  }
  let supplement-content() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:image): set figure(numbering:"S1")
    show figure.where(kind:table): set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Appendix], s("appendix"))
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field([Supplementary references], s("supplementary-references"))
  }
  let supplement-present = ("appendix","supplementary","supplementary-references").any(k => has(s(k)))
  if mode == "supplement" {
    heading(numbering: none, outlined:false)[Supplementary material]
    if has(meta.title) { strong(meta.title); parbreak() }
    supplement-content()
    refs()
  } else if mode == "artwork" {
    set footnote.entry(separator:none)
    show footnote.entry: entry=>context {if not query(<submission-source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
    if has(meta.title) { strong(meta.title); parbreak() }
    deferred-art(table)
    deferred-art(image)
    {
      show figure:f=>if f.kind in (image,table){record-art(f)}
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],origin:none,body:t,title:none,translated:none,note:none,footnotes:none))<submission-art>])
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact({for k in ("introduction","methods","body","results","discussion","conclusions") {s(k)}})
    }
    for k in ("tables", "figures", "figure-legends") {
      if has(s(k)) { s(k); parbreak() }
    }
  } else if mode == "cover" {
    field([Cover letter], s("cover-letter"))
  } else if mode == "title-page" {
    title-page()
  } else {
    if named { 
      title-page()
      if has(s("abstract")) or has(s("body")) or has(s("abstract-background")) or has(s("abstract-objective")) { pagebreak(weak:true) }
    } else if has(meta.title) { block(width:100%, sticky:true, below:12pt,text(size:16pt, weight:"bold", meta.title)) }
    abstract-block()
    print-body()
    field([Consent for publication],s("consent-publication"))
    field([Data availability],s("data-availability"))
    field([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],s("ai-disclosure"))
    field([Implications for Practice],s("implications-practice"))
    field([Implications for Policy],s("implications-policy"))
    field([Implications for Research],s("implications-research"))
    refs()
    deferred-art(table)
    if has(s("tables")) {
      s("tables")
      parbreak()
    }
    deferred-art(image)
    if has(s("figures")) {
      s("figures")
      parbreak()
    }
    field([Figure legends],s("figure-legends"))
    if supplement-present {
      if complete {
        heading(numbering:none, outlined:false)[Supplementary material]
        supplement-content()
      } else { block(above:8pt)[Supplementary material is supplied separately.] }
    }
    if named and has(s("cover-letter")) { block(above:8pt)[The cover letter is supplied separately.] }
  }
}
