#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  show: oni-figures
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let title = meta.title
  let mode = get("output_part", default: "complete")
  let named = mode in ("title", "complete", "manuscript",) and not meta.is_blind
  let lead = 15.6pt
  let authors = if named { meta.authors } else { () }
  set document(title: title, author: authors.map(a => a.name))
  set text(font: latin-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "en", region: "GB")
  set page(paper: "a4", margin: (x: 3cm, y: 5cm), numbering: "1", number-align: bottom + center)
  set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(width: 100%, sticky: true, above: lead + 10pt, below: lead)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  show heading.where(level: 5): set text(style: "italic", weight: "regular")
  show heading.where(level: 6): set text(style: "italic", weight: "regular")
  set figure(gap: 5pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set par(first-line-indent: 0pt, leading: lead, spacing: lead)
  show figure: set block(above: 10pt, below: 10pt)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 2.4pt, spacing: 4pt)
  set math.equation(numbering: "(1)")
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
          [#strong[Correspondence:] #a.name]
          for value in (a.at("address", default: ""), a.at("phone", default: ""), email) {
            if has(value) { linebreak(); value }
          }
          parbreak()
        }
        let orcid = a.at("orcid", default: "")
        if has(orcid) { [#a.name — ORCID: #orcid]; parbreak() }
      }
    }
  }
  let refs() = {
    let manual = slot("bib_manual")
    let default-style = "https://cdn.jsdelivr.net/gh/onischolar/templates@main/journals/international/european-journal-of-international-security-submission/european-journal-of-international-security.csl"
    let other-style = meta.at("style", default: none) not in (none, "", default-style)
    if other-style and (has(slot("bibliography")) or has(manual)) {
      heading(numbering: none)[References]
      if has(slot("bibliography")) { render-bib(slot("bibliography"), size:12pt, leading:lead, entry-spacing:lead, hanging-indent:.5in) }
      else { manual }
    } else if not other-style and has(manual) {
      let lang = meta.at("lang", default: "en-GB")
      let code = meta.at("lang_code", default: "en")
      let checking=mode=="complete"
      let notice=if lang in ("zh-TW","zh-HK","zh-Hant") {
        if checking{[手錄參考文獻（僅供核對，不屬於投稿稿）]}else{[本刊採用註釋，不列文末參考文獻表。選擇「核對稿」查看手錄書目，將引用放在相應註釋中。]}
      }else if code=="zh"{
        if checking{[手录参考文献（仅供核对，不属于投稿稿）]}else{[本刊采用注释，不列文末参考文献表。选择「核对稿」查看手录书目，将引用放在相应注释中。]}
      }else{
        if checking{[Manual references — checking copy only; not part of the submission]}else{[This journal uses footnotes, not a reference list. Select Checking copy to view manually entered references and cite the relevant sources in their notes.]}
      }
      block(width:100%,above:8pt,below:8pt,text(style:"italic",notice))
      if checking{manual}
    }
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
  let declarations() = {
    sec("acknowledgements", [Acknowledgements])
    if has(slot("competing-interests")){sec("competing-interests", [Declaration of competing interests])}
    else if get("conflict_status",default:"unspecified")=="none"{
      heading(numbering:none)[Declaration of competing interests]
      [The author(s) declare none.]
      parbreak()
    }
    sec("funding", [Funding])
    sec("ethics", [Ethical approval])
    sec("author-contributions", [Author contributions])
    sec("biography", [Author biographical information])
  }
  let author-info = authors.len() > 0 or ("acknowledgements","competing-interests","funding","ethics","author-contributions","biography").any(k => has(slot(k)))
  if mode == "title" {
    title-page()
    if named { declarations() }
    sec("abstract", [Abstract])
    sec("ai-declaration", [AI use declaration])
    sec("data-availability", [Data availability])
  } else if mode == "supplement" {
    title-page()
    heading(numbering: none)[Supplementary material]
    slot("supplementary")
    appendix()
    refs()
  } else {
    title-page()
    sec("abstract", [Abstract])
    if meta.keywords_list.len() > 0 { [#emph[Keywords:] #meta.keywords_list.join("; ")]; parbreak() }
    slot("body")
    slot("figures")
    slot("tables")
    sec("ai-declaration", [AI use declaration])
    sec("data-availability", [Data availability])
    appendix()
    if named and author-info { declarations() }
    if mode == "complete" { slot("supplementary") }
    else if has(slot("supplementary")) {
      notice("Select “Supplementary material” to export the additional material separately.", "其他补充材料可选择“补充材料”单独导出。", "其他補充資料可選擇「補充資料」單獨匯出。")
    }
    refs()
  }
}
