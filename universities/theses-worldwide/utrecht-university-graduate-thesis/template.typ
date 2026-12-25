#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [], [ ])
  let val(k) = {
    let x = meta.at(k, default: "")
    if x == none { "" } else { x }
  }
  let nl = meta.at("lang_code", default: "nl") == "nl"
  let tr(n, e) = if nl { n } else { e }
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name).filter(x => x != "") } else { () }
  let a4 = val("paper") == "a4"
  let f = if a4 { 1.24 } else { 1 }
  let body-size = 9.5pt * f
  let lead = 4.67pt * f
  let work = ("dedication", "preface", "abstract", "body", "appendix", "bibliography", "abstract-en", "abstract-nl", "acknowledgements", "vita").any(has)
  let split-names(k) = val(k).split(";").filter(it => it != "")
  let show-names(k, one, many) = {
    let values = split-names(k)
    if values.len() > 0 {
      block({
        text(font: latin-serif, weight: "bold", size: 10.8pt * f, if values.len() == 1 { one } else { many })
        for person in values { linebreak(); person }
      })
    }
  }
  show: oni-academic-defaults
  show: oni-figures
  set document(title: if meta.title in (none,"",[]) { [Utrecht University doctoral thesis] } else { meta.title }, author: names)
  set text(font: latin-sans, size: body-size, lang: tr("nl", "en"), top-edge: 1em, bottom-edge: 0pt)
  set page(width: if a4 { 210mm } else { 170mm }, height: if a4 { 297mm } else { 240mm }, margin: (inside: 24mm * f, outside: 22mm * f, top: 24mm * f, bottom: 22mm * f), binding: left, numbering: none)
  set par(justify: true, leading: lead, spacing: lead)
  show link: set text(fill: black)
  // The institutional title page is mandatory; use only candidate-supplied approved wording.
  {
    set par(justify: false, leading: 3pt * f)
    align(center, {
      v(17mm * f)
      block(text(size: 18.9pt * f, weight: "bold", meta.title))
      if val("translated_title") != "" {
        v(7mm * f)
        block(text(size: 11.1pt * f, weight: "bold", val("translated_title")))
        text(size: 8.7pt * f, tr([(with a summary in English)], [(met een samenvatting in het Nederlands)]))
      }
      v(1fr)
      text(font: latin-serif, size: 12pt * f, weight: "bold", [Proefschrift])
      v(1fr)
      text(size: 8.2pt * f, [
        ter verkrijging van de graad van doctor aan de\
        Universiteit Utrecht\
        op gezag van de\
        rector magnificus#if val("rector") != "" [, #val("rector"),]\
        ingevolge het besluit van het College voor Promoties\
        in het openbaar te verdedigen#if val("defence_date") != "" [ op]
      ])
      if val("defence_date") != "" {
        v(3mm * f)
        text(size: 8.2pt * f, val("defence_date"))
      }
      v(1fr)
      if names.len() > 0 {
        text(size: 8.2pt * f, [door])
        v(8mm * f)
        text(font: latin-serif, weight: "bold", size: 12pt * f, names.join(", "))
      }
      if named and val("birth_date") != "" { linebreak(); text(size: 8.2pt * f, [geboren op #val("birth_date")]) }
      if named and val("birth_place") != "" { linebreak(); text(size: 8.2pt * f, [te #val("birth_place")]) }
      v(15mm * f)
    })
  }
  if work {
    pagebreak(weak: true)
    if named and (val("supervisors") != "" or val("cosupervisors") != "" or val("committee") != "" or val("funding") != "" or val("joint_degree") != "") {
      {
        set par(justify: false, leading: 2pt * f, spacing: 3pt * f)
        set text(size: 8pt * f)
        show-names("supervisors", [Promotor:], [Promotoren:])
        show-names("cosupervisors", [Copromotor:], [Copromotoren:])
        if val("committee_placement") != "separate" { show-names("committee", [Beoordelingscommissie:], [Beoordelingscommissie:]) }
        if val("joint_degree") != "" {
          v(8mm * f)
          block([#tr([De graad wordt verleend als Joint Doctorate met], [The degree is awarded as part of a Joint Doctorate with]) #val("joint_degree").])
        }
        if val("funding") != "" { v(10mm * f); block(val("funding")) }
      }
      pagebreak(weak: true)
    }
    if named and (val("isbn") != "" or val("doi") != "") {
      {
        set text(size: 8pt * f)
        v(1fr)
        if val("isbn") != "" { block([ISBN: #val("isbn")]) }
        if val("doi") != "" { block([DOI: #val("doi")]) }
      }
      pagebreak(weak: true)
    }
    if named and val("committee_placement") == "separate" and val("committee") != "" {
      show-names("committee", [Beoordelingscommissie:], [Beoordelingscommissie:])
      pagebreak(weak: true)
    }
    if named and has("dedication") {
      v(1fr)
      align(right, s("dedication"))
      v(2fr)
      pagebreak(weak: true)
    }
    set page(numbering: "1", footer: context {
      set text(size: 7pt * f, weight: "bold")
      align(if calc.odd(here().page()) { right } else { left }, counter(page).display())
    })
    set heading(numbering: "1.1")
    show heading: set text(weight: "bold")
    show heading.where(level: 1): set text(size: 16pt * f)
    show heading.where(level: 1): set block(above: 0pt, below: 15pt * f)
    show heading.where(level: 1): h => {
      pagebreak(weak: true)
      if h.numbering != none {
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    show heading.where(level: 2): set text(size: 10pt * f)
    show heading.where(level: 2): set block(above: 23pt * f, below: 12pt * f)
    show heading.where(level: 3): set text(size: 9.5pt * f)
    show heading.where(level: 3): set block(above: 22pt * f, below: 9pt * f)
    let sec(k,t) = if has(k) {
      heading(level: 1, numbering: none, t)
      s(k)
    }
    sec("preface", tr([Voorwoord], [Preface]))
    if has("abstract") {
      heading(level: 1, numbering: none, tr([Samenvatting], [Abstract]))
      s("abstract")
      if meta.keywords_list.len() > 0 { block([*#tr([Trefwoorden:], [Keywords:])* #meta.keywords_list.join(", ")]) }
    }
    context if query(heading.where(outlined: true)).len() > 0 {
      heading(level: 1, numbering: none, outlined: false, tr([Inhoudsopgave], [Table of Contents]))
      outline(title: none, depth: 3)
    }
    if has("body") or has("appendix") {
      set par(spacing: lead + 14.17pt * f)
      show table.cell: set par(spacing: lead)
      set figure(numbering: n => [#counter(heading).get().first().#n], gap: 6pt * f)
      show figure.where(kind: image): set figure(supplement: tr([Figuur], [Figure]))
      show figure.where(kind: table): set figure(supplement: tr([Tabel], [Table]))
      show figure.where(kind: image): set figure.caption(position: bottom)
      show figure.where(kind: table): set figure.caption(position: top)
      show figure.caption: set text(size: 8.5pt * f)
      show figure.caption: set par(justify: false, leading: 3pt * f)
      show figure: set block(above: 9pt * f, below: 9pt * f)
      set table(inset: 4pt * f, align: left + top)
      set math.equation(numbering: n => [(#counter(heading).get().first().#n)], number-align: right)
      if has("body") { s("body") }
      if has("appendix") {
        counter(heading).update(0)
        set heading(numbering: "A.1", supplement: tr([Bijlage], [Appendix]))
        set figure(numbering: n => [#numbering("A", counter(heading).get().first()).#n])
        set math.equation(numbering: n => [(#numbering("A", counter(heading).get().first()).#n)])
        s("appendix")
      }
    }
    if has("bibliography") {
      heading(level: 1, numbering: none, tr([Referenties], [References]))
      render-bib(s("bibliography"), size: body-size, leading: lead, entry-spacing: 5pt * f, hanging-indent: 5mm * f)
    }
    sec("abstract-en", [Summary])
    sec("abstract-nl", [Nederlandse wetenschappelijke samenvatting])
    if named {
      sec("acknowledgements", tr([Dankwoord], [Acknowledgements]))
      sec("vita", tr([Curriculum vitae], [About the Author]))
    }
  }
}
