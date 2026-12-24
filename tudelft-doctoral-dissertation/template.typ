#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name) } else { () }
  let names = if authors.len()>0 { authors.join(", ") } else { "" }
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let dutch = "dutch-title-page" in slots or meta.lang_code == "nl"
  let t(a, b) = if dutch { b } else { a }
  let final = named and "final-edition" in slots
  let co = "has-copromotor" in slots
  let suffix = ("2": 2, "3": 3, "4": 4, "5": 5).at(g("surname_word_count"), default: 1)
  let author-line(a) = {
    let words = a.split(" ")
    let i = calc.max(0, words.len() - suffix)
    (..words.slice(0, i), ..words.slice(i).map(upper)).join(" ")
  }
  let next() = pagebreak(weak: true)
  let one(c) = {
    set par(leading: 2pt, spacing: 4pt, first-line-indent: 0pt)
    c
  }
  let front(name, c, listed: true) = {
    next()
    heading(numbering: none, outlined: listed)[#name]
    c
  }
  let opt(title, k) = {
    if k in slots { front(title, s(k)) }
  }
  let detail(label, k) = {
    if g(k) != "" { block[#label: #g(k)] }
  }
  let index(title, k) = context {
    let target = figure.where(kind: k)
    if query(target).any(x => x.outlined) { front(title, one(outline(title: none, target: target))) }
  }
  set document(title: meta.title, author: authors)
  set page(paper: "a4", margin: 27mm, numbering: none, number-align: center + bottom)
  set text(font: latin-serif + zh-serif, lang: meta.lang_code, size: 11pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 5pt, spacing: 8pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10pt)
  show footnote.entry: set text(size: 9pt)
  set footnote.entry(gap: 9pt)
  if "separate-propositions" in slots {
    set text(lang: t("en", "nl"))
    align(center, one({
      block(text(size: 16pt, weight: "bold", t("Propositions", "Stellingen")))
      block(t("accompanying the dissertation", "begeleidend bij het proefschrift"))
      block(meta.title)
      if g("subtitle") != "" { block(g("subtitle")) }
      if named and names != "" { block(t("by", "door")); block(names) }
    }))
    v(12pt)
    slots.body
    if final and "propositions-approval" in slots { v(9pt); s("propositions-approval") }
  } else {
    align(center + horizon, {
      if named and "cover-art" in slots { s("cover-art") }
      block(text(size: 23pt, weight: "bold", meta.title))
      if g("subtitle") != "" { block(text(size: 15pt, g("subtitle"))) }
      if named and names != "" { v(16pt); block(names) }
    })
    next()
    {
      set text(lang: t("en", "nl"))
      align(center, one({
        v(1fr)
        block(text(size: 19pt, weight: "bold", meta.title))
        if g("subtitle") != "" { block(text(size: 14pt, g("subtitle"))) }
        v(.7fr)
        block(text(weight: "bold", t("Dissertation", "Proefschrift")))
        v(8pt)
        for line in (if dutch { (
          "ter verkrijging van de graad van doctor",
          "aan de Technische Universiteit Delft,",
          "op gezag van de Rector Magnificus,",
          "Prof.dr.ir. H. Bijl,",
          "voorzitter van het College voor Promoties,",
          "in het openbaar te verdedigen op",
        ) } else { (
          "for the purpose of obtaining the degree of doctor",
          "at Delft University of Technology",
          "by the authority of the Rector Magnificus,",
          "Prof.dr.ir. H. Bijl,",
          "chair of the Board for Doctorates",
          "to be defended publicly on",
        ) }) { block(line) }
        if final and g("defence_datetime") != "" { block(g("defence_datetime")) }
        if named and names != "" {
          v(.65fr)
          block(t("by", "door"))
          block(authors.map(author-line).join(", "))
          if "decree-extra-details" in slots {
            if g("prior_qualification") != "" { block(g("prior_qualification")) }
            if g("birth_place") != "" { block[#t("born in", "geboren te") #g("birth_place")] }
          }
        }
        v(1fr)
      }))
    }
    next()
    {
      set text(lang: t("en", "nl"))
      set table(stroke: none, inset: (x: 0pt, y: 2pt))
      show table: f => align(left, f)
      one({
        if named and (final or "form-b-approved" in slots) {
          let approved = if co {
            t("This dissertation has been approved by the (co)promotors.", "Dit proefschrift is goedgekeurd door de (co)promotoren.")
          } else {
            t("This dissertation has been approved by the promotors.", "Dit proefschrift is goedgekeurd door de promotoren.")
          }
          block(approved)
        }
        if final {
          v(10pt)
          block(t("Composition of the doctoral committee:", "Samenstelling promotiecommissie:"))
          grid(columns: (48mm, 1fr), [Rector Magnificus,], t("chairperson", "voorzitter"))
          s("promotors")
          if "independent-members" in slots {
            v(8pt)
            block(t("Independent Members:", "Onafhankelijke leden:"))
            s("independent-members")
          }
          if "reserve-member" in slots { s("reserve-member") }
          if "other-member" in slots {
            block(t("Other Member:", "Overig lid:"))
            s("other-member")
          }
        }
        if g("joint_institution") != "" {
          v(8pt)
          text(lang: "en")[The doctoral research has been carried out in the context of an agreement on joint doctoral supervision between #g("joint_institution"), and Delft University of Technology, the Netherlands.]
        }
        if named {
          if "supervision-credit" in slots { v(7pt); s("supervision-credit") }
          if "funding-credit" in slots { v(7pt); s("funding-credit") }
          v(1fr)
          if meta.keywords != "" { block[#t("Key words", "Kernwoorden"): #meta.keywords] }
          detail(t("Printed by", "Druk"), "printer")
          detail(t("Cover by", "Omslag"), "cover_credit")
          if g("copyright_year") != "" { block[Copyright: #g("copyright_year") #names] }
          detail(t("Series", "Reeks"), "series")
          detail("ISBN", "isbn")
        } else { v(1fr) }
        let repository = "http://repository.tudelft.nl"
        block[#t("An electronic version of this dissertation is available at:", "Een elektronische versie van dit proefschrift is verkrijgbaar op:") #link(repository)]
      })
    }
    next()
    set page(numbering: "i")
    counter(page).update(1)
    front(t("Table of Contents", "Inhoudsopgave"), one(outline(title: none, depth: 3, indent: 15pt)), listed: false)
    opt(t("List of Abbreviations", "Afkortingenlijst"), "abbreviations")
    opt(t("List of Symbols", "Symbolenlijst"), "symbols")
    if "include-figure-lists" in slots {
      index(t("List of Figures", "Lijst van figuren"), image)
      index(t("List of Tables", "Lijst van tabellen"), table)
    }
    if meta.lang_code == "nl" {
      front("Samenvatting", { set text(lang: "nl"); s("abstract") })
      if "abstract-en" in slots { front("Summary", { set text(lang: "en"); slots.at("abstract-en") }) }
    } else {
      front("Summary", { set text(lang: "en"); s("abstract") })
      if "abstract-nl" in slots { front("Samenvatting", { set text(lang: "nl"); slots.at("abstract-nl") }) }
    }
    opt(t("Foreword", "Voorwoord"), "foreword")
    next()
    set page(numbering: "1")
    counter(page).update(1)
    {
      set heading(numbering: "1.1")
      show heading.where(level: 1): h => { next(); h }
      slots.body
    }
    opt(t("Appendix", "Bijlage"), "appendix")
    if slots.bibliography != none { front(t("References", "Referenties"), render-bib(slots.bibliography)) }
    opt(t("Epilogue", "Nawoord"), "epilogue")
    if named {
      opt(t("Acknowledgements", "Dankwoord"), "acknowledgements")
      opt("Curriculum Vitae", "curriculum-vitae")
      opt(t("List of Publications", "Publicatielijst"), "publication-record")
    }
  }
}
