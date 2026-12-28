#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let german = g("cover_language") == "de"
  let t(a, b) = if german { b } else { a }
  let electronic = "electronic-deposit" in slots
  let number = if named { g("dissertation_number") } else { "" }
  let next() = pagebreak(weak: true)
  let section(label, c, listed: true) = {
    next()
    heading(numbering: none, outlined: listed)[#label]
    c
  }
  let opt(label, k) = {
    if named and k in slots { section(label, s(k)) }
  }
  let plain(c) = if c.has("text") { c.text }
    else if c.has("children") { c.children.map(plain).join() }
    else if c.has("body") { plain(c.body) } else { "" }
  show link: it => {
    if not electronic { it }
    else {
      it.body
      if repr(it.dest).starts-with("\"http") and not plain(it.body).contains(it.dest) {
        [ (#it.dest)]
      }
    }
  }
  set document(title: meta.title, author: names)
  set page(paper: "a4", margin: 25mm, numbering: none, number-align: center + bottom)
  set text(font: latin-serif + zh-serif, lang: meta.lang_code, size: 11pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 4pt, spacing: 6pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(leading: 1pt)
  if "separate-cover" in slots and "title-as-cover" not in slots {
    align(center + horizon, {
      if number != "" { block[#t("DISS. ETH NO.", "DISS. ETH Nr.") #number] }
      block(text(size: 17pt, weight: "bold", meta.title))
      if named { block(names.join(", ")) }
    })
    next()
  }
  {
    set text(lang: t("en", "de"), size: 10pt)
    set par(leading: 3.2pt, spacing: 3pt)
    align(center, {
      v(20pt)
      block[#t("DISS. ETH NO.", "DISS. ETH Nr.") #number]
      v(1fr)
      block(text(weight: "bold", meta.title))
      v(.8fr)
      block(t("A thesis submitted to attain the degree of", "Abhandlung zur Erlangung des Titels"))
      v(12pt)
      let form = if g("german_degree_form") == "Doktorin" { "DOKTORIN" } else { "DOKTOR" }
      stack(dir: ttb, spacing: 3.2pt,
        t("DOCTOR OF SCIENCES", form + " DER WISSENSCHAFTEN"),
        t("(Dr. sc. ETH Zurich)", "(Dr. sc. ETH Zürich)"))
      v(.6fr)
      block(t("presented by", "vorgelegt von"))
      v(.6fr)
      if named { block(names.join(", ")) }
      if named and g("birth_date") != "" {
        v(.6fr)
        block[#t("born on", "geboren am") #g("birth_date")]
      }
      if named and "examiners" in slots {
        v(.75fr)
        block(t("accepted on the recommendation of", "angenommen auf Antrag von"))
        s("examiners")
      }
      if g("acceptance_year") != "" { v(.9fr); block(g("acceptance_year")) }
      v(1.1fr)
    })
  }
  next()
  set page(numbering: "1")
  counter(page).update(if "title-as-cover" in slots { 1 } else { 2 })
  if "acknowledgements-at-end" not in slots {
    opt(t("Dedication", "Widmung"), "dedication")
    opt(t("Acknowledgements", "Dank"), "acknowledgements")
  }
  section(t("Table of Contents", "Inhaltsverzeichnis"),
    outline(title: none, indent: 16pt, depth: 3), listed: false)
  let abstract-notice(lang, tab:false) = block(width:100%,above:4pt,below:4pt,
    if lang=="de" {
      if tab{[Tabelle in dieser Zusammenfassung nicht enthalten. Bitte in den Haupttext verschieben.]}else{[Abbildung in dieser Zusammenfassung nicht enthalten. Bitte in den Haupttext verschieben.]}
    }else if lang=="fr" {
      if tab{[Tableau exclu du résumé dans ce format. Déplacez-le dans le texte principal.]}else{[Figure exclue du résumé dans ce format. Déplacez-la dans le texte principal.]}
    }else if lang=="it" {
      if tab{[Tabella non inclusa nel riassunto in questo formato. Spostarla nel testo principale.]}else{[Figura non inclusa nel riassunto in questo formato. Spostarla nel testo principale.]}
    }else{
      if tab{[Table omitted from the abstract in this format. Move it to the main text.]}else{[Figure omitted from the abstract in this format. Move it to the main text.]}
    }
  )
  section("Abstract", {
    set text(lang: "en")
    show figure.where(kind: image): set figure(alt:"Figure omitted from the abstract.")
    show figure.where(kind: table): set figure(alt:"Table omitted from the abstract.")
    show figure.where(kind: image): _ => abstract-notice("en"); show figure.where(kind: table): _ => abstract-notice("en", tab:true)
    show image: _ => abstract-notice("en")
    let omitted-raw-table=label("oni-abstract-raw-en")
    show table: _ => [#metadata(none)#omitted-raw-table]
    s("abstract")
    context if query(omitted-raw-table).len()>0 {abstract-notice("en",tab:true)}
  })
  for (k, heading-label, lang) in (("abstract-de", "Zusammenfassung", "de"),
      ("abstract-fr", "Résumé", "fr"), ("abstract-it", "Riassunto", "it")) {
    if k in slots {
      section(heading-label, {
        set text(lang: lang)
        show figure.where(kind: image): set figure(alt:if lang=="de" {"Abbildung in dieser Zusammenfassung nicht enthalten."} else if lang=="fr" {"Figure exclue du résumé."} else if lang=="it" {"Figura non inclusa nel riassunto."} else {"Figure omitted from the abstract."})
        show figure.where(kind: table): set figure(alt:if lang=="de" {"Tabelle in dieser Zusammenfassung nicht enthalten."} else if lang=="fr" {"Tableau exclu du résumé."} else if lang=="it" {"Tabella non inclusa nel riassunto."} else {"Table omitted from the abstract."})
        show figure.where(kind: image): _ => abstract-notice(lang); show figure.where(kind: table): _ => abstract-notice(lang, tab:true)
        show image: _ => abstract-notice(lang)
        let omitted-raw-table=label("oni-abstract-raw-"+lang)
        show table: _ => [#metadata(none)#omitted-raw-table]
        s(k)
        context if query(omitted-raw-table).len()>0 {abstract-notice(lang,tab:true)}
      })
    }
  }
  next()
  {
    set heading(numbering: "1.1")
    show heading.where(level: 1): h => { next(); h }
    slots.body
  }
  if "appendix" in slots {
    section(t("Appendix", "Anhang"), s("appendix"))
  }
  if slots.bibliography != none {
    section(t("Bibliography", "Literaturverzeichnis"), render-bib(slots.bibliography))
  }
  if named and (not electronic or "omit-cv" not in slots) {
    opt(t("Curriculum Vitae", "Lebenslauf"), "curriculum-vitae")
  }
  if "acknowledgements-at-end" in slots {
    opt(t("Dedication", "Widmung"), "dedication")
    opt(t("Acknowledgements", "Dank"), "acknowledgements")
  }
}
