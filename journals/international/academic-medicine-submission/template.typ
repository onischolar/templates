#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { (("other-disclosures", meta.at("anonymous_other_disclosures", default: "")), ("ethical-approval", meta.at("anonymous_ethical_approval", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  let keyword-values=(meta.keywords_list+meta.keywords_en_list).dedup()
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  show: oni-academic-defaults
  let alt-plain(c)=if c==none {""} else if c.has("text") {c.text} else if c.func() in ([ ].func(),linebreak,parbreak) {" "} else if c.has("children") {c.children.map(alt-plain).join("")} else if c.has("body") {alt-plain(c.body)} else {""}
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
  let alt-line(body,title)=block(width:100%,above:4pt,align(left,[*Alt text:* #let values=meaningful-alt(body,title); #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let noted-table(t, key) = {
    let ncounter = counter("am-note-" + key)
    {
      show footnote: f => {
        ncounter.step()
        context {
          let mark = numbering("a", ncounter.get().first())
          [#super(mark)#metadata((key: key, mark: mark, body: f.body))<am-note>]
        }
      }
      t
    }
    context for note in query(<am-note>).filter(x => x.value.key == key) {
      block(width: 100%, [#super(note.value.mark) #note.value.body])
    }
  }
  let alt-layout(p, key: "default")=if p.kind==table {
    p.words; p.captions
    noted-table(p.body, key)
    if p.note != none { block(above: 0.35em, p.note) }
    p.footnotes
  } else if p.kind!=image {oni-figure-layout(p)} else {
    p.body
    p.captions
    alt-line(p.body,p.title)
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  // Native bare tables are produced inside engine contexts. Capture only the source table,
  // then render the untouched table immediately after its source segment.
  let noted-doc(v, key) = if v != none {
    for (i,e) in v.at("children", default: (v,)).enumerate() {
      let segment = key + "-" + str(i)
      {
        {
          show figure.where(kind: table): f => context {
            let p = oni-parts(f)
            pdf.artifact([#metadata((segment: segment, parts: p, body: f.body))<am-native-table>])
          }
          show table: t => pdf.artifact([#metadata((segment: segment, parts: none, body: t))<am-native-table>])
          e
        }
        context for (j,item) in query(<am-native-table>).filter(x => x.value.segment == segment).enumerate() {
          let v = item.value
          let table-key = segment + "-" + str(j)
          if v.parts == none { noted-table(v.body, table-key) } else { alt-layout(v.parts, key: table-key) }
        }
      }
    }
  }
  show: oni-figures.with(layout:alt-layout)
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default: "review-copy")
  let is-main = mode == "manuscript"
  let named = not meta.is_blind
  let author-list = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en", default: "") != "" { u.name_en } else { u.at("name", default: "") }
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = author-list.map(units).flatten().dedup()
  let degrees = str(get("author_degrees", default: "")).split(";")
  let aff-mark(n) = str(n)
  let part(k, title, level: 1, fresh: false, allow: true) = {
    if allow and has(k) {
      if fresh { pagebreak(weak: true) }
      let item = slot(k)
      let children = item.fields().at("children", default: (item,))
      if not children.any(el => el.func() == heading and el.fields().at("depth", default: 0) == 1) {
        heading(level: level, numbering: none, title)
      }
      noted-doc(item, k)
      parbreak()
    }
  }
  let field(k, title) = {
    let val = get(k, default: "")
    if val not in ("", none, []) {
      [#strong(title) #val]
      parbreak()
    }
  }
  let title-parts = (("author-note", "Author note"),)
  let abstract-parts = (("abstract-purpose", "Purpose"), ("abstract-method", "Method"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"),)
  let has-abstract = has("abstract") or abstract-parts.any(x => has(x.first()))
  let has-main = ("body","introduction","methods","results","discussion","bibliography","figures","tables","appendix").any(has)
  set document(title: meta.title, author: author-list.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: (("Calibri",)+latin-sans), size: 12pt, lang: "en", region: "US", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading:15.6pt, spacing:15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 19pt, below: 12pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level: 4): set text(weight: "regular")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 18pt, below: 18pt)
  set table(align: left + top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 7pt, justify: false)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 16pt, below: 16pt)
  show footnote: f => h(0.25em) + [(#f.body)]
  set footnote.entry(separator: none)
  show footnote.entry: none
  let print-title(details: true) = {
    if meta.title != "" {
      block(width: 100%, below: 12pt, sticky: details and author-list.len() > 0,
        text(size: 14pt, weight: "bold", meta.title))
    }
    if details and author-list.len() > 0 {
      block(width: 100%, below: 12pt, {
        for (i,a) in author-list.enumerate() {
          if i > 0 { [, ] }
          a.name
          let degree = degrees.at(i, default: "")
          if degree != "" { [, #degree] }
          let marks = units(a).map(u => aff-mark(all-units.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i,u) in all-units.enumerate() { [#super(aff-mark(i + 1)) #u]; parbreak() }
      let contacts = author-list.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 {
        let eligible = author-list.filter(a => a.at("email", default: "") not in ("", none))
        if eligible.len() > 0 { contacts = (eligible.first(),) }
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let email = a.at("email", default: "")
        if email not in ("", none) { [, #link("mailto:" + email, email)] }
        parbreak()
      }
    }
    if details and named {
      field("correspondence_address", [Correspondence address:])
      if has("correspondence") { slot("correspondence"); parbreak() }
      field("word_count", [Main text word count:])
      field("abstract_word_count", [Abstract word count:])
      for (k,title) in title-parts { part(k, title) }
    }
  }
  let print-keywords() = {
    if keyword-values.len() > 0 {
      [*Keywords:* #keyword-values.join("; ")]
      parbreak()
    }
  }
  let print-abstract() = {
    if has-abstract {
      heading(numbering: none)[Abstract]
      if has("abstract") { slot("abstract"); parbreak() }
      for (k,title) in abstract-parts {
        if has(k) { [#strong(title + ":") #slot(k)]; parbreak() }
      }
    }
  }
  let print-references(fresh: false) = {
    if has("bibliography") or has("bib_manual") {
      if fresh { pagebreak(weak: true) }
      heading(numbering: none)[References]
      if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading:15.6pt, entry-spacing:15.6pt) }
      else { slot("bib_manual") }
    }
  }
  let print-supplement() = {
    if has("appendix") {
      part("appendix", "Supplementary material")
    }
  }
  if mode == "figures-file" {
    part("figures", "Figures")
  } else if mode == "tables-file" {
    part("tables", "Tables")
  } else if mode == "supplement" {
    if meta.title != "" { block(below: 12pt, text(size: 14pt, weight: "bold", meta.title)) }
    if has("appendix") { print-supplement() }
    else {
      part("introduction", "Introduction")
      part("methods", "Methods")
      part("results", "Results")
      if has("body") { noted-doc(slot("body"), "body"); parbreak() }
      part("discussion", "Discussion")
      part("tables", "Tables")
      part("figure-legends", "Figure legends")
      part("figures", "Figures")
    }
    print-references()
  } else if mode == "title-page" {
    print-title()
  } else {
    print-title()
    if (meta.title != "" or author-list.len() > 0) and (has-abstract or has-main) { pagebreak(weak: true) }
    print-abstract()
    print-keywords()
    part("teaser-text", "Teaser text")
    if has-abstract and has-main { pagebreak(weak: true) }
    part("introduction", "Introduction")
    part("methods", "Method")
    part("results", "Results")
    if has("body") { noted-doc(slot("body"), "body"); parbreak() }
    part("discussion", "Discussion")
    part("acknowledgements", "Acknowledgments", allow: named)
    part("funding", "Funding/Support", allow: named)
    part("other-disclosures", "Other disclosures")
    part("ethical-approval", "Ethical approval")
    part("disclaimers", "Disclaimers")
    part("previous-presentations", "Previous presentations")
    let das = if named { "data-availability" } else { "data-availability-blind" }
    if has(das) { part(das, "Data availability") } else {
      heading(numbering: none)[Data availability]
      if named and get("data_availability_not_applicable", default: false) { [Reported as not applicable.]; parbreak() }
    }
    print-references(fresh: true)
    part("tables", "Tables", fresh: true)
    part("figure-legends", "Figure legends", fresh: true)
    part("figures", if is-main and false { "Figure legends for separately uploaded files" } else { "Figures" }, fresh: true)
    if not is-main { print-supplement() } else if has("appendix") {
      oni-export-notice("Appendix material: Submit this separately.", "附录需另交。", "附錄須另行提交。")
    }
  }
}
