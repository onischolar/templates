#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { ("ai-disclosure","ethics","consent","consent-publication","data-availability").fold(slots, (out, key) => out + ((key): slots.at(key + "-blind", default: none))) } else { slots }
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
  set text(font: latin-serif, lang: "en", size: 12pt)
  set par(justify: false, first-line-indent: 0pt, leading: 14.4pt, spacing: 14.4pt)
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
  show table.cell: set par(justify: false, leading: 5pt, first-line-indent: 0pt)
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
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 14.4pt, entry-spacing: 14.4pt) }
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
    }
  }
  let abstract-block() = {
    let parts = (
      (("abstract-background",), [Introduction]),
      (("abstract-methods",), [Methods]),
      (("abstract-results",), [Results]),
      (("abstract-conclusions","abstract-conclusion",), [Conclusion]),
    )
    let consumed = parts.map(p => p.first()).flatten()
    let fallback = ("abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions").filter(k => k not in consumed and has(s(k)))
    if has(s("abstract")) or parts.any(((keys,label)) => keys.any(k=>has(s(k)))) or fallback.len()>0 {
      heading(numbering:none,outlined:false)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for k in fallback { s(k); parbreak() }
      for (keys,label) in parts {
        let vals=keys.filter(k=>has(s(k))).map(s)
        if vals.len()>0 { pair(label, vals.join([ ])) }
      }
    }
    pair([Trial registration], meta.at("trial_registration", default:""))
    if meta.keywords_list.len() > 0 { pair([Keywords], meta.keywords_list.join("; ")) }
  }
  let method-notes(level: 2) = {
    field([Ethical considerations],s("ethics"),level:level)
    field([Informed consent],s("consent"),level:level)
  }
  let print-body() = {
    let contents = s("body")
    let has-disc=has(contents) and contents.at("children",default:(contents,)).any(el=>el.func()==heading and el.body in ([Discussion],[DISCUSSION]))
    show heading.where(level:1): el => if has-disc and el.body in ([Conclusion],[Conclusions],[CONCLUSION],[CONCLUSIONS]) {
      field([Implications for Emergency Nursing],s("practice-implications"),level:2)
      el
    } else { el }
    let titles = ([Methods], [METHODS], [Method], [Materials and Methods], [Materials and methods], [Design and methods], [Methods/Methodology], [Methodology])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in titles
    let in-body = has(contents) and contents.at("children", default: (contents,)).any(is-method)
    field([Introduction], s("introduction"))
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
    if not has-disc or not contents.at("children",default:(contents,)).any(el=>el.func()==heading and el.body in ([Conclusion],[Conclusions],[CONCLUSION],[CONCLUSIONS])) { field([Implications for Emergency Nursing],s("practice-implications")) }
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
    if has(meta.title) {strong(meta.title);parbreak()}
    set footnote.entry(separator:none)
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak): none
      show footnote: f=>context {pdf.artifact([#metadata(f.location())<proof-hidden-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
        let p=oni-parts(f)
        let n=if f.numbering==none {none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        let item=(kind:f.kind,num:n,supplement:f.supplement,body:if p==none {f.body}else{p.body},title:if p!=none {p.title}else if f.caption!=none {f.caption.body},translated:if p!=none {p.translated},note:if p!=none {p.note})
        pdf.artifact([#metadata(item)<artwork-proof>])
      }
      show table:t=>pdf.artifact([#metadata((kind:table,num:none,supplement:none,body:t,title:none,translated:none,note:none))<artwork-proof>])
      pdf.artifact({
        print-body()
        s("tables")
        s("figures")
      })
    }
    show footnote.entry:e=>context if not query(<proof-hidden-note>).any(m=>m.value==e.note.location()) {e}
    context for (i,x) in query(<artwork-proof>).map(m=>m.value).enumerate() {
      if i>0 {pagebreak(weak:true)}
      let caption=if has(x.num) or has(x.title) {block(width:100%,sticky:x.kind==table,below:5pt)[#if has(x.supplement) {x.supplement;[ ]}#if has(x.num) {x.num;[. ]}#x.title]}
      if x.kind==table {caption;x.body}else{align(center,x.body);caption}
      if has(x.translated) {x.translated}
      if has(x.note) {x.note}
    }
    if has(s("figure-legends")) {parbreak();s("figure-legends")}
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
    let contribution=(("contribution-known",[What is already known about this topic?]),("contribution-adds",[What does this paper add to the published literature?]),("contribution-implication",[What is the most important implication for clinical emergency nursing practice?]))
    if contribution.any(((k,l))=>has(s(k))) {
      heading(numbering:none,outlined:false)[Contribution to Emergency Nursing Practice]
      for (k,l) in contribution { pair(l,s(k)) }
    }
    print-body()
    field([Consent for publication],s("consent-publication"))
    field([Data availability],s("data-availability"))
    field([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],s("ai-disclosure"))
    
    refs()
    if has(s("tables")) {
      s("tables")
      parbreak()
    }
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
    if named and has(s("cover-letter")) {
      if complete { field([Cover letter], s("cover-letter")) }
      else { block(above:8pt)[The cover letter is supplied separately.] }
    }
  }
}
