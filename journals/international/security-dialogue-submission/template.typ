#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  let alt-required(values,title)={
    let cap=number-text(title)
    let missing(x)=x==none or x=="" or x==cap
    let a=values.filter(x=>not missing(x)).dedup()
    if a.len()>0{block(width:100%,above:3pt,below:3pt,[#strong[Alt text:] #a.join("; ")])}
    if values.len()==0 or values.any(missing){block(width:100%,above:3pt,below:3pt,[#strong[Alt text:] Add a description of this image for accessibility.])}
  }

  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let title = meta.title
  let mode = get("output_part", default: "manuscript")
  let named = mode in ("details", "complete", "manuscript",) and not meta.is_blind
  let lead = if get("line_spacing", default: "one-half") == "double" { 15.6pt } else { 8.7pt }
  let authors = if named { meta.authors } else { () }
  set document(title: title, author: authors.map(a => a.name))
  set text(font: latin-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "en")
  set page(paper: "a4", margin: (left: 1.25in, right: 1in, top: 1in, bottom: 1in), numbering: none)
  set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(width: 100%, sticky: true, above: lead + 10pt, below: lead)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  show heading.where(level: 5): set text(style: "italic", weight: "regular")
  show heading.where(level: 6): set text(style: "italic", weight: "regular")
  set figure(gap: 5pt)
  show figure.where(kind: table): set figure.caption(position: bottom)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set par(first-line-indent: 0pt, leading: lead, spacing: lead)
  show figure: set block(above: 10pt, below: 10pt)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 2.4pt, spacing: 4pt)
  set math.equation(numbering: "(1)")
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let out=c.at("children",default:()).map(graphic-alt).flatten()
    if c.has("body"){out+=graphic-alt(c.body)}
    out
  }
  show: oni-figures.with(layout:p=>{
    let alt-line()=if p.kind==image{alt-required(graphic-alt(p.body),p.title)}
    if p.above{p.captions;alt-line();v(4pt);p.body}else{p.body;v(4pt);p.captions;alt-line()}
    if p.note!=none{block(above:4pt,p.note)}
    p.footnotes
  })
  let sec(k, label) = if has(slot(k)) {
    heading(numbering: none, label)
    slot(k)
    parbreak()
  }
  let title-page() = {
    if has(title) { align(center, text(size: 14pt, weight: "bold", title)) }
    if authors.len() > 0 {
      align(center, authors.map(a => a.name).join(", "))
      for a in authors {
        let units = a.affiliation_list.map(u => u.at("name", default: "")).filter(has).dedup()
        if units.len() > 0 { align(center, [#a.name — #units.join("; ")]) }
      }
      for a in authors {
        if a.at("corresponding", default: false) {
          let email = a.at("email", default: "")
          if has(email) { [#strong[Correspondence:] #a.name — #email]; parbreak() }
        }
        let orcid = a.at("orcid", default: "")
        if has(orcid) { [#a.name — ORCID: #orcid]; parbreak() }
      }
    }
  }
  let print-bib() = if has(slot("bibliography")) {
    heading(numbering: none)[References]
    render-bib(slot("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in)
  }
  let appendix() = if has(slot("appendix")) {
      counter(heading).update(0)
      set heading(supplement: [Appendix], numbering: (..args) => {
        let ns = args.pos()
        if ns.len() == 1 { "Appendix " + numbering("A", ns.first()) } else { numbering("A.1", ..ns) }
      })
      let doc = slot("appendix")
      let nodes = doc.fields().at("children", default: (doc,))
      let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
      let part(body, letter) = {
        for k in (image, table) { counter(figure.where(kind: k)).update(0) }
        counter(math.equation).update(0)
        show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: n => letter + str(n))
        set math.equation(numbering: n => "(" + letter + str(n) + ")")
        body
      }
      if cuts.len() == 0 {
        heading(numbering: none)[Appendix A]
        counter(heading).update((1,))
        part(doc, "A")
      } else {
        for (i, start) in cuts.enumerate() {
          let stop = cuts.at(i + 1, default: nodes.len())
          nodes.at(start)
          let prefix = if i == 0 { nodes.slice(0, start) } else { () }
          part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
        }
      }
  }
  let notice(en, zh, tw) = {
    let lan = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    block(width: 100%, above: 8pt, below: 8pt, text(style: "italic", if lan in ("zh-TW","zh-HK","zh-Hant") { tw } else if code == "zh" { zh } else { en }))
  }
  let print-abstract() = {
    sec("abstract", [Abstract])
    if meta.keywords_list.len() > 0 { [#emph[Keywords:] #meta.keywords_list.join("; ")]; parbreak() }
  }
  let declarations() = {
    if named {
      sec("biography", [Biographical statements])
      sec("acknowledgements", [Acknowledgements])
      sec("author-contributions", [Author contributions])
      sec("funding", [Funding])
      sec("competing-interests", [Conflicts of interest])
      sec("ethics-statement", [Ethics approval])
    }
    sec("ai-declaration", [AI use statement])
    sec("data-availability", [Data availability])
  }
  if mode == "details" {
    title-page()
    print-abstract()
    declarations()
  } else if mode == "supplement" {
    title-page()
    heading(numbering: none)[Supplementary material]
    slot("supplementary")
    appendix()
    print-bib()
  } else {
    title-page()
    print-abstract()
    slot("body")
    slot("figures")
    slot("tables")
    if mode == "complete" { declarations() }
    else {
      if has(slot("ai-declaration")) { sec("ai-declaration", [AI use statement]) }
      sec("data-availability", [Data availability])
    }
    if mode == "complete" {
      slot("supplementary")
      appendix()
    } else {
    if has(slot("appendix")) or has(slot("supplementary")) {
      notice("Supplementary material is submitted separately. Select “Supplementary material” to export it.",
        "补充材料需另交，请选择“补充材料”导出。","補充資料須另交，請選擇「補充資料」匯出。")
    }
    }
    if mode == "manuscript" and named and ("biography", "acknowledgements", "author-contributions", "funding", "competing-interests", "ethics-statement").any(k => has(slot(k))) {
      notice("Acknowledgements and author declarations are in the separate author information file. Select “Submission information” to export them.", "致谢和作者声明在独立作者信息文件中，请选择“投稿信息”导出。", "致謝和作者聲明在獨立作者資訊檔案中，請選擇「投稿資訊」匯出。")
    }
    print-bib()
    sec("interviews", [Interviews cited])
  }
}
