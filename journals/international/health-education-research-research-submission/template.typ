#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let alt-plain(c)=if c==none {""} else if c.has("text") {c.text} else if c.func() in ([ ].func(),linebreak,parbreak) {" "} else if c.has("children") {c.children.map(alt-plain).join("")} else if c.has("body") {alt-plain(c.body)} else {""}
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
  let alt-line(body,title)=block(width:100%,above:4pt,align(left,[*Alt text:* #let values=meaningful-alt(body,title); #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    p.body
    p.captions
    alt-line(p.body,p.title)
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  show footnote.entry:e=>context{if mode!="artwork" or not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
  set footnote.entry(separator:none) if mode in ("artwork",)
  let main = mode in ("manuscript", "revision")
  let complete = mode == "complete"
  let named = not meta.is_blind and mode not in ("supplement", "artwork")
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: top + right)
  set text(font: latin-serif, lang: "en", size: 12pt)
  set par(justify: false, first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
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
        let details=("department","location","address","email","phone","note").map(k=>a.at(k,default:"")).filter(has)
        if details.len()>0{[ — #details.join("; ")]}
        if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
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
    if meta.keywords_list.len()>0 { pair([Keywords],meta.keywords_list.join("; ")) }
    if named {
      for (k,l) in (("correspondence_address",[Address]),("correspondence_phone",[Telephone]),("running_title",[Running title]),("abstract_word_count",[Abstract word count]),("figure_table_count",[Figures and tables]),("word_count",[Word count])) {
        pair(l, meta.at(k, default:""))
      }
      if mode=="title-page" { pair([Acknowledgments], s("acknowledgements")) }
      pair([Author contributions], s("author-contributions"))
      pair([CRediT], s("credit"))
      pair([Declaration of competing interests], s("conflict-of-interest"))
      if mode=="title-page" { pair([Funding],s("funding"));pair([Data availability],s("data-availability"));pair([AI disclosure],s("ai-disclosure"));pair([Ethical considerations],s("ethics"));pair([Informed consent],s("consent"));pair([Consent for publication],s("consent-publication")) }
    }
  }
  let abstract-block() = {
    let abstracts = ("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions")
    if abstracts.any(k=>has(s(k))) {
      heading(numbering:none,outlined:false)[Abstract]
      for k in abstracts { if has(s(k)) { s(k); parbreak() } }
    }
    pair([Trial registration], meta.at("trial_registration", default:""))

  }
  let method-notes(level: 2) = {
    field([Ethical considerations],s(if not meta.is_blind {"ethics"} else {"anonymous-ethics"}),level:level)
    field([Informed consent],s(if named{"consent"}else{"consent-blind"}),level:level)
  }
  let print-body() = {
    let contents = s("body")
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
    if has(meta.title) { strong(meta.title); parbreak() }
    context{for p in query(<alt-artwork>).map(m=>m.value){if p.kind==table{p.caption;p.body}else{p.body;p.caption;alt-line(p.body,p.title)};if p.note!=none{p.note}}}
    {
      set figure(alt:"Figure or table in separate artwork.")
      show figure:f=>context {let p=oni-parts(f);if p!=none and f.kind in (image,table){pdf.artifact([#metadata((kind:f.kind,body:p.body,title:p.title,caption:p.captions,note:p.note))<alt-artwork>])}}
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
      show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,caption:none,note:none))<alt-artwork>])
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact({print-body()})
    }
    for k in ("tables","figures","figure-legends") { if has(s(k)) {s(k);parbreak()} }
  } else if mode == "cover" {
    if named {field([Cover letter], s("cover-letter"));field([AI disclosure],s("ai-disclosure"))}
  } else if mode == "title-page" {
    title-page()
  } else {
    if named { 
      title-page()
      if has(s("abstract")) or has(s("body")) or has(s("abstract-background")) or has(s("abstract-objective")) { pagebreak(weak:true) }
    } else if has(meta.title) { block(width:100%, sticky:true, below:12pt,text(size:16pt, weight:"bold", meta.title)) }
    if not named and meta.keywords_list.len()>0 { pair([Keywords],meta.keywords_list.join("; ")) }
    if not named and has(meta.at("running_title",default:"")){pair([Running title],meta.running_title)}
    if not named and has(meta.title) and (has(s("body")) or has(s("abstract")) or has(s("abstract-background"))) { pagebreak(weak:true) }
    abstract-block()
    if has(s("body")) { pagebreak(weak:true) }
    print-body()
    field([Consent for publication],s(if named{"consent-publication"}else{"consent-publication-blind"}))
    heading(numbering:none,outlined:false)[Data availability]
    if named{s("data-availability")}else{s("data-availability-blind")}
    parbreak()
    field([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],s(if named{"ai-disclosure"}else{"ai-disclosure-blind"}))
    
    if named and (has(s("acknowledgements")) or has(s("funding"))) { pagebreak(weak:true); field([Funding],s("funding")); field([Acknowledgements],s("acknowledgements")) }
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
    field([Alt text],s("figure-alt-text"))
    if supplement-present {
      if complete {
        heading(numbering:none, outlined:false)[Supplementary material]
        supplement-content()
      } else { block(above:8pt)[Supplementary material is supplied separately.] }
    }
    if named and has(s("cover-letter")) { if complete {field([Cover letter],s("cover-letter"))} else{block(above:8pt)[The cover letter is supplied separately.]} }
  }
}
