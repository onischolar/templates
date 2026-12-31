#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  set footnote.entry(separator:none) if mode in ("artwork",)
  let main = mode in ("manuscript", "revision")
  let complete = mode == "complete"
  let named = not meta.is_blind and mode not in ("supplement", "artwork")
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: top + right)
  set text(font: ("Times New Roman",) + latin-serif, lang: "en", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, first-line-indent: .5in, leading: 15.6pt, spacing: 15.6pt)
  set par.line(numbering: n => text(size: 8pt, str(n)), numbering-scope: "document") if main and meta.at("line_numbers", default: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level:1): set align(center)
  show heading: set block(above: 17pt, below: 10pt, sticky: true)
  show heading.where(level: 2): set text(style: "normal")
  show heading.where(level: 3): set text(style: "italic", weight: "bold")
  show heading.where(level: 4): set text(style: "italic", weight: "bold")
  set figure(gap: 6pt)
  show figure: set block(above: 10pt, below: 10pt)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%)
  show figure.caption.where(position: top): set block(sticky: true, below: 5pt)
  set table(align: left + top, inset: (x: 5pt, y: 4pt))
  show table.cell: set par(justify: false, leading: 15.6pt, first-line-indent: 0pt)
  show footnote.entry: set text(size: 10pt, top-edge:1em,bottom-edge:0pt)
  show footnote.entry: set par(leading: 13pt,spacing:13pt,first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let capture-art(body, source-only: false) = {
    show figure: f => context {
      let p = oni-parts(f)
      if f.kind not in (image, table) { if not source-only {f} }
      else {
        let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
        pdf.artifact([#metadata((kind: f.kind, body: if p==none {f.body}else{p.body}, title: if p==none {if f.caption==none {none}else{f.caption.body}}else{p.title}, translated: if p==none {none}else{p.translated}, note: if p==none {none}else{p.note}, alt: f.body.at("alt",default:none), n: n, numbering: f.numbering, supplement: f.supplement))<oni-submission-art>])
        if not source-only {
          block(width: 100%, above: 6pt, below: 6pt)[
            #if f.kind == table {[Insert Table]} else {[Insert Figure]} #n here.
          ]
        }
      }
    }
    show table: t => {
      pdf.artifact([#metadata((kind: table, body: t, title: none, translated: none, note: none, alt: none, n: none, numbering: none, supplement: [Table]))<oni-submission-art>#if not source-only {block(above:6pt,below:6pt)[Insert unnumbered table here.]}])
    }
    if source-only {
      show selector(text).or(raw).or(quote):none
      show heading: none
      show ref: none
      show math.equation: none
      show footnote: f => context {pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
      show list: none
      show enum: none
      show parbreak: none
      pdf.artifact(body)
    } else {body}
  }
  let print-deferred(kind:none) = context {
    for (i,item) in query(<oni-submission-art>).map(m=>m.value).filter(x=>kind==none or x.kind==kind).enumerate() {
      let caption = if item.n != none {block(width:100%,above:8pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])}
      if mode!="artwork" or i>0 {pagebreak(weak:true)}
      if item.kind==table {caption;item.body} else {if not main {align(center,item.body)};caption;block[Alt text: #if item.alt==none or item.alt=="" or item.alt==item.title{[Not provided]}else{item.alt}]}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
    }
  }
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
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt, hanging-indent: .5in) }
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
        if has(a.at("present_address",default:"")){[, Present address: #a.present_address]}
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
      field([Author note],s("author-note"))
      field([AI grammar-check disclosure],s("ai-disclosure"))
      field([Acknowledgments],s("acknowledgements"))
      field([Conflicts of interest],s("conflict-of-interest"))
      field([Funding],s("funding"))
      field([Ethics statement],s("ethics"))
      field([Consent],s("consent"))
      field([Consent for publication],s("consent-publication"))
      field([Author contributions],s("author-contributions"))
      field([Data availability],s("data-availability"))
    }
  }
  let abstract-block()={
    let parts=(("abstract-background",[Background]),("abstract-objective",[Objective]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or parts.any(p=>has(s(p.first()))){
      heading(numbering:none)[Abstract]
      set par(first-line-indent:0pt)
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in parts{if has(s(k)){s(k);parbreak()}}
    }
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
  }
  let method-notes()={
    field([Ethics statement],s(if named{"ethics"}else{"anonymous-ethics"}),level:2)
    field([Consent],s(if named{"consent"}else{"anonymous-consent"}),level:2)
    field([Analytic Plan],s("analytic-plan"),level:2)
  }
  let print-body()={
    let contents=s("body")
    let kids=if has(contents){contents.at("children",default:(contents,))}else{()}
    let parts=(("introduction",[Introduction]),("methods",[Method]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusion]))
    let used=()
    let active=none
    let finish(k)={
      if k=="methods"{method-notes()}
      if k=="discussion"{field([Implications for Practice],s("implications-practice"),level:2)}
    }
    let needs(k)=has(s(k)) or (k=="methods" and (has(s("analytic-plan")) or has(s(if named{"ethics"}else{"anonymous-ethics"})) or has(s(if named{"consent"}else{"anonymous-consent"})))) or (k=="discussion" and has(s("implications-practice")))
    for el in kids {
      if el.func()==heading and el.depth==1{
        finish(active)
        active=none
        let key=lower(number-text(el.body))
        if key=="method"{key="methods"}
        if key=="conclusion"{key="conclusions"}
        if key in parts.map(x=>x.first()){
          active=key
          if active not in used{used.push(active)}
          el
          if has(s(active)){s(active);parbreak()}
        }else{el}
      }else{el}
    }
    finish(active)
    for (k,l) in parts{
      if k not in used and needs(k){
        heading(numbering:none,l)
        if has(s(k)){s(k);parbreak()}
        finish(k)
      }
    }
    field([Appendix],s("appendix"))
  }
  let supplement-content() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:image): set figure(numbering:"1", supplement:[eFigure])
    show figure.where(kind:table): set figure(numbering:"1", supplement:[eTable])
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field([Supplementary references], s("supplementary-references"))
  }
  let supplement-present = ("supplementary","supplementary-references").any(k => has(s(k)))
  if mode == "supplement" {
    heading(numbering: none, outlined:false)[Supplementary material]
    if has(meta.title) { strong(meta.title); parbreak() }
    supplement-content()
    refs()
  } else if mode == "artwork" {
    show footnote.entry: entry => context {if not query(<submission-source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
    if has(meta.title) { strong(meta.title); parbreak() }
    capture-art({print-body();s("tables");s("figures")}, source-only:true)
    print-deferred()
    field([Figure legends],s("figure-legends"))
  } else if mode == "cover" {
    if named{title-page();field([Cover letter],s("cover-letter"));field([Recommended reviewers],s("recommended-reviewers"));field([Opposed reviewers],s("opposed-reviewers"))}
  } else if mode=="reviewer-response" {
    field([Response to reviewers],s("reviewer-response"))
  } else if mode == "title-page" {
    title-page()
  } else {
    if named {title-page();pagebreak(weak:true)}
    else if has(meta.title){align(center,strong(meta.title))}
    abstract-block()
    if has(s("body")) or has(s("methods")) or has(s("introduction")) {pagebreak(weak:true)}
    if has(meta.title){align(center,strong(meta.title))}
    capture-art({print-body();s("tables");s("figures")})
    if named {field([Funding],s("funding"))}
    else {field([Funding],s("anonymous-funding"));field([Consent for publication],s("anonymous-consent-publication"));field([Data availability],s("anonymous-data-availability"))}
    refs()
    print-deferred(kind:table)
    print-deferred(kind:image)
    field([Figure legends],s("figure-legends"))
    if supplement-present{
      if complete{heading(numbering:none,outlined:false)[Supplementary material];supplement-content()}
      else{[Supplementary material is supplied separately.];parbreak()}
    }
    if named and (has(s("cover-letter")) or has(s("recommended-reviewers")) or has(s("opposed-reviewers"))){
      if complete{field([Cover letter],s("cover-letter"));field([Recommended reviewers],s("recommended-reviewers"));field([Opposed reviewers],s("opposed-reviewers"))}
      else{[Cover letter and reviewer suggestions are supplied separately.];parbreak()}
    }
    if has(s("reviewer-response")){if complete{field([Response to reviewers],s("reviewer-response"))}else{[Response to reviewers is supplied separately.];parbreak()}}
  }
}
