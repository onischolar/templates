#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named { meta.authors.map(a => a.name) } else { () }
  let nm = names.join(", ")
  let ko = meta.lang_code == "ko" or "korean-edition" in slots
  let t(a, b) = if ko { b } else { a }
  let major-level = "masters-edition" in slots
  let degree = if major-level { t("Master’s Thesis", "석사 학위논문") } else { t("Ph.D. Dissertation", "박사 학위논문") }
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let degree-label = if g("degree_field") == "" { [#degree] }
    else if ko { [#(g("degree_field") + degree)] } else { [#degree of #g("degree_field")] }
  let ko-text(c) = oni-passage("ko", c)
  let next() = pagebreak(weak: true)
  let line(c, sz: 14pt) = block(text(size: sz, c))
  let title() = {
    line(meta.title, sz: 22pt)
    if g("subtitle") != "" { line([– #g("subtitle") –], sz: 16pt) }
  }
  let dept() = {
    if not ko and g("school_name") != "" { line[Graduate School of #g("school_name")] }
    line(t("Seoul National University", "서울대학교 대학원"), sz: 16pt)
    if g("major") != "" { line(g("major")) }
  }
  let body-head(t, c, listed: true, size: 16pt) = {
    next()
    align(center, heading(numbering: none, outlined: listed, text(size: size, t)))
    c
  }
  let toc-list(t, k) = context {
    let target = figure.where(kind: k)
    if query(target).any(x => x.outlined) {
      body-head(t, outline(title: none, target: target))
    }
  }
  let words(label, list, identifier: true) = {
    if list.len() > 0 { block[#label: #list.slice(0, calc.min(6, list.len())).join(", ")] }
    if identifier and named and g("student_number") != "" { block[#t("Student Number", "학번"): #g("student_number")] }
  }
  let folio(fmt) = context align(center, text(size: 10pt, counter(page).display(fmt)))
  let dims = (width: 190mm, height: 260mm)
  let m = (left: 30mm, right: 30mm, top: 20mm, bottom: 30mm)
  set document(title: meta.title, author: names)
  set page(..dims, margin: m, numbering: none, number-align: center + bottom, footer-descent: 30pt)
  set text(font: latin-serif + zh-serif, lang: t("en", "ko"), size: 11pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 7.7pt, spacing: 7.7pt)
  show heading: set text(size: 14pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 2pt)
  set footnote.entry(gap: 8pt)
  show figure.caption: set text(size: 10pt)
  show figure.where(kind: table): set figure.caption(position: top)
  let contents = {
  if "signed-approval-only" in slots and named and "signed-approval-image" in slots {
    set page(margin: 0pt)
    show figure: f => f.body
    align(center + horizon, s("signed-approval-image"))
  } else if "spine-only" in slots {
    let vert(c) = stack(dir: ttb, spacing: 1pt, ..c.clusters().map(x => ko-text(x)))
    let horizontal(c) = rotate(90deg, reflow: true, block(width: 95mm, align(center, c)))
    align(center + horizon, block(breakable: false, stack(dir: ttb, spacing: 9mm,
      if ko { vert(meta.title) } else { horizontal(meta.title) },
      vert(g("publication_year")),
      if named { if ko { vert(nm) } else { rotate(90deg, reflow: true, block(width: 38mm, nm)) } } else { [] })))
  } else {
    if "book-cover-only" in slots {
      set page(fill: rgb("#151a25"))
      set text(fill: if major-level { rgb("#d9d9dd") } else { rgb("#dcbc73") })
      align(center, {
        v(39pt)
        line(degree-label)
        v(1fr); title()
        if not ko and g("translation_title") != "" { line(ko-text(g("translation_title")), sz: 16pt) }
        v(1fr)
        if g("publication_date") != "" { line(g("publication_date")) }
        v(.5fr); dept()
        if named { line(nm, sz: 16pt) }
        v(1fr)
      })
    } else {
      align(center, {
        v(34pt)
        line(degree-label)
        v(1fr); title()
        if not ko and g("translation_title") != "" { line(ko-text(g("translation_title")), sz: 16pt) }
        v(1fr)
        if g("publication_date") != "" { line(g("publication_date")) }
        v(.65fr); dept()
        if named and nm != "" { line(nm, sz: 16pt) }
        v(.6fr)
      })
      next()
      align(center, {
        set par(leading: 4pt, spacing: 5pt)
        let name-size = if names.len() > 8 { 11pt } else { 16pt }
        let approval-name() = {
          set par(leading: 1pt, spacing: 5pt)
          line(nm, sz: name-size)
        }
        v(20pt); title()
        if not ko and g("translation_title") != "" { line(ko-text(g("translation_title")), sz: 16pt) }
        v(.6fr)
        if named and g("supervisor") != "" { line[#t("Supervisor", "지도 교수") #g("supervisor")] }
        line(if ko { [이 논문을 #degree-label#text("으로 제출함")] }
          else { [Submitting a #degree-label] }, sz: 16pt)
        if g("submission_date") != "" { line(g("submission_date")) }
        dept()
        if named and nm != "" { approval-name() }
        v(.6fr)
        if named {
          if ko { line([#(nm + "의") #degree-label#text("을 인준함")], sz: 16pt) }
          else {
            line([Confirming the #degree written by], sz: 16pt)
            if nm != "" { approval-name() }
          }
          if g("approval_date") != "" { line(g("approval_date")) }
          let ck = (t("Chair", "위원장"), t("Vice Chair", "부위원장"))
          let ex = t("Examiner", "위원")
          let side = if major-level { () } else { ((ex, g("committee_member_a")), (ex, g("committee_member_b"))) }
          let roles = ((ck.first(), g("committee_chair")), (ck.last(), g("committee_vice"))) + side + ((ex, g("supervisor")),)
          grid(columns: (30mm, 58mm), row-gutter: 6pt, column-gutter: 6pt,
            ..roles.filter(x => x.last() != "").map(x => (align(left, x.first()), align(left, x.last()))).flatten())
        }
        v(.4fr)
      })
      next()
      set page(numbering: "i", footer: folio("i"))
      counter(page).update(1)
      body-head(t("Abstract", "초록"), { s("abstract"); v(10pt); words(t("Keyword", "주요어"), meta.keywords_list) },
        listed: false, size: t(20pt, 16pt))
      body-head(t("Table of Contents", "목차"), {
        set par(leading: 12pt, spacing: 8pt)
        outline(title: none, indent: 12pt)
      }, listed: false)
      if ko or "include-figure-lists" in slots {
        toc-list(t("List of Tables", "표 목차"), table)
        toc-list(t("List of Figures", "그림 목차"), image)
      }
      next()
      set page(numbering: "1", footer: folio("1"))
      counter(page).update(1)
      {
        set par(first-line-indent:(amount:20pt,all:true))
        show figure.caption:set par(first-line-indent:0pt)
        show table.cell:set par(first-line-indent:0pt)
        show footnote.entry:set par(first-line-indent:0pt)
        show heading:set par(first-line-indent:0pt)
        set heading(numbering: (..ns) => {
          let n = ns.pos()
          if n.len() == 1 { if ko { [제#n.first()장 #h(4pt)] } else { [Chapter #n.first().] } }
          else if ko { [제#n.last()절] } else { numbering("1.1.", ..n) }
        })
        show heading.where(level: 1): h => { next(); align(center, text(size: 16pt, h)) }
        slots.body
      }
      if slots.bibliography != none {
        body-head(t("Bibliography", "참고문헌"), render-bib(slots.bibliography, leading: 2pt, entry-spacing: 5pt))
      }
      if "appendix" in slots { body-head(t("Appendix", "부록"), slots.appendix) }
      if "index" in slots { body-head(t("Index", "색인"), s("index")) }
      let (alt, alt-lang, label, keyword) = if not ko { ("abstract-ko", "ko", "Abstract in Korean", "주요어") }
        else if "abstract-fr" in slots { ("abstract-fr", "fr", "Résumé", "Mots-clés") }
        else if "abstract-de" in slots { ("abstract-de", "de", "Zusammenfassung", "Schlüsselwörter") }
        else if "abstract-ja" in slots { ("abstract-ja", "ja", "要旨", "キーワード") }
        else { ("foreign-abstract", "en", "Abstract", "Keywords") }
      if alt in slots {
        let alternate = {
          set text(lang: alt-lang)
          align(center, {
            if g("translation_title") != "" { line(g("translation_title"), sz: 22pt) }
            if g("subtitle") != "" { line(g("subtitle"), sz: 16pt) }
            if named and nm != "" { line(nm) }
            if g("major") != "" { line(g("major")) }
            if g("school_name") != "" { line(g("school_name")) }
            line(if alt-lang == "ko" { "서울대학교 대학원" } else { "Seoul National University" })
          })
          s(alt)
          words(keyword, meta.keywords_en_list, identifier: false)
        }
        body-head(label, if alt-lang in ("ko", "ja") {oni-passage(alt-lang, alternate)} else {alternate})
      }
      if named and "acknowledgements" in slots {
        body-head(t("Acknowledgements", "감사의 글"), slots.acknowledgements)
      }
    }
  }
  }
  if ko { oni-passage("ko", contents) } else { contents }
}
