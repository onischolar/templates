#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability",) {k+"-blind"} else {k}, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let title = meta.title
  let mode = get("output_part", default: "manuscript")
  let named = mode in ("title","complete","manuscript") and not meta.is_blind
  let lead = 15.6pt
  let short = get("article_type", default: "research") == "short"
  let authors = if named { meta.authors } else { () }
  set document(title: title, author: authors.map(a => a.name))
  set text(font: latin-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "en")
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + center)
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
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  show footnote.entry: set par(leading:2pt,spacing:2pt)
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
  let print-bib() = if has(slot("bibliography")) or has(slot("bib_manual")) {
    heading(numbering: none)[References]
    if has(slot("bibliography")) {
      render-bib(slot("bibliography"), size: 12pt, leading: 2pt, entry-spacing: 4pt, hanging-indent: .5in)
    } else { slot("bib_manual") }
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
  let details() = {
    if has(get("word_count")) {
      [#strong[Word count:] #get("word_count")]
      parbreak()
    }
    sec("author-information", [Institutional positions, countries and author profiles])
    sec("acknowledgements", [Acknowledgements])
    sec("funding", [Funding])
    sec("competing-interests", [Competing interests])
    sec("ethics-approval", [Institutional or Human Subjects Review Board approval])
    sec("author-contributions", [Author contributions])
    sec("preregistration-editor", [Preregistration URL for editors])
  }
  let abstract() = {
    sec("abstract", [Abstract])
    if meta.keywords_list.len()>0 { [#emph[Keywords:] #meta.keywords_list.join("; ")]; parbreak() }
  }
  if mode=="title" {
    title-page()
    if named { details() }
  } else if mode=="abstract" {
    set page(numbering: none)
    if has(slot("abstract")) { slot("abstract"); parbreak() }
    if meta.keywords_list.len()>0 { block([#emph[Keywords:] #meta.keywords_list.join("; ")]) }
    if has(slot("bibliography")) or has(slot("bib_manual")) {
      notice("The JEPS abstract must not include references. Your bibliography remains in the manuscript; select “Main manuscript” or “Named checking copy” to export it.", "投稿摘要不得列参考文献。请选择“投稿主稿”或“具名核对稿”导出书目。", "投稿摘要不得列參考文獻。請選擇「投稿主稿」或「具名核對稿」匯出書目。")
    }
    if ("body","appendix","supplementary","figures","tables","reporting-information","preregistration","human-subjects","data-availability","ai-declaration").any(k=>has(slot(k))) {
      notice("The portal abstract does not contain the other manuscript sections. Select “Main manuscript”, “Supplementary Appendix”, or “Named checking copy” to export them.", "系统摘要不含其他稿件栏目，请选择“投稿主稿”、“补充附录”或“具名核对稿”导出。", "系統摘要不含其他稿件欄目，請選擇「投稿主稿」、「補充附錄」或「具名核對稿」匯出。")
    }
  } else if mode=="supplement" {
    title-page()
    heading(numbering:none)[Supplementary Appendix]
    slot("supplementary")
    appendix()
    sec("reporting-information", [Reporting information])
    sec("preregistration", [Preregistration])
    print-bib()
  } else {
    title-page()
    if named { details() }
    if mode=="complete" { abstract() }
    else if has(slot("abstract")) or meta.keywords_list.len()>0 {
      if short {
        notice("Short Reports do not require an abstract. Your abstract and keywords remain available in “Abstract” or the named checking copy.", "短报告不要求摘要。已填写的摘要及关键词可选择“摘要”或具名核对稿导出。","短報告不要求摘要。已填寫的摘要及關鍵詞可選擇「摘要」或具名核對稿匯出。")
      } else {
        notice("Submit the abstract separately. Select “Abstract” to export the 150-word abstract and keywords.", "摘要需另交，请选择“摘要”导出摘要及关键词。","摘要須另交，請選擇「摘要」匯出摘要及關鍵詞。")
      }
    }
    slot("body")
    slot("figures")
    slot("tables")
    sec("human-subjects", [Human subjects research])
    sec("data-availability", [Data Availability Statement])
    sec("ai-declaration", [AI use declaration])
    if mode=="complete" {
      slot("supplementary")
      appendix()
      sec("reporting-information", [Reporting information])
      sec("preregistration", [Preregistration])
    } else if has(slot("supplementary")) or has(slot("appendix")) or has(slot("reporting-information")) or has(slot("preregistration")) {
      notice("Select “Supplementary Appendix” for separately submitted appendix and reporting material.", "附录和报告材料另交，请选择“补充附录”导出。","附錄及報告資料另交，請選擇「補充附錄」匯出。")
    }
    print-bib()
  }
}
