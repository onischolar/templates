#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let p(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ])
  let named = not meta.is_blind
  let author = if named and meta.authors.len() > 0 {meta.authors.first().name} else {""}
  let code = p("degree", default: "phd")
  let degree = ("phd": "Doctor of Philosophy", "mtech": "Master of Technology", "mphil": "Master of Philosophy", "mdes": "Master of Design", "ms": "Master of Science", "diit": "DIIT", "btech": "Bachelor of Technology", "msc": "Master of Science", "dual": "Bachelor of Technology and Master of Technology").at(code)
  let is-report = code in ("diit", "btech", "msc")
  let doc = if code == "phd" {"Thesis"} else if is-report {"Report"} else {"Dissertation"}
  let double = p("printing", default: "single") == "double"
  let final = p("stage", default: "evaluation") == "final"
  let use-header = p("folio", default: "footer") == "header"
  let ai = p("ai_declaration", default: "choose")
  let chapter-num(..ns) = if ns.pos().len() == 1 {[Chapter #ns.pos().first() #linebreak() #linebreak() #linebreak()]} else {numbering("1.1.1", ..ns.pos())}
  let app-num(..ns) = if ns.pos().len() == 1 {[Appendix #numbering("I", ns.pos().first()) #linebreak() #linebreak() #linebreak()]} else {numbering("I.1.1", ..ns.pos())}
  set document(title: if has(meta.title) {meta.title} else {[Thesis]}, author: if has(author) {(author,)} else {()})
  set text(font: latin-serif,size: 12pt,lang: "en",top-edge: 1em,bottom-edge: 0pt)
  set page(paper: "a4", margin: if double {(inside: 30mm, outside: 20mm, top: 30mm, bottom: 22mm)} else {(left: 30mm,right: 20mm,top: 30mm,bottom: 22mm)}, numbering: none, header: none, footer: none, footer-descent: 10mm)
  set par(first-line-indent: 12mm, leading: 8.7pt, spacing: 18pt, justify: true)
  let c(content, size: 12pt, weight: "regular") = align(center, text(size: size, weight: weight, content))
  let signature(caption, n: "") = block(width: 65mm, {
    if has(n) {n; parbreak()}
    line(length: 100%, stroke: .5pt)
    caption
  })
  // Bound outer jacket is separate from the inner title sheet.
  if final {
    {
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
      c(meta.title, size: 22pt, weight: "bold")
      v(1fr)
      if has(author) {c(author, size: 15pt, weight: "bold")}
      v(1fr)
      if named and p("cover_logo", default: "yes") == "yes" and has(s("cover-logo")) {
        show figure: f => f.body
        align(center, block(width: 40mm, s("cover-logo")))
      } else {box(height: 40mm)}
      if has(p("department")) {c(p("department"))}
      c([INDIAN INSTITUTE OF TECHNOLOGY BOMBAY])
      if has(p("year")) {c(p("year"))}
    }
    pagebreak()
  }
  {
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 8pt, justify: false)
    v(18mm)
    c(meta.title, size: 16pt, weight: "bold")
    v(8mm)
    c([Submitted in partial fulfillment of the requirements of the degree of])
    v(6mm)
    c([#degree by])
    if has(author) {c(author, size: 14pt)}
    if named and has(p("student_id")) {c([Roll No. #p("student_id")])}
    v(5mm)
    c([Supervisor(s):])
    if named and has(p("supervisor")) {c(p("supervisor"))}
    v(1fr)
    if named and p("cover_logo", default: "yes") == "yes" and has(s("cover-logo")) {
      show figure: f => f.body
      align(center, block(width: 40mm, s("cover-logo")))
    } else {box(height: 40mm)}
    v(1fr)
    if has(p("department")) {c(p("department"))}
    v(8mm)
    c([INDIAN INSTITUTE OF TECHNOLOGY BOMBAY])
    if has(p("year")) {c(p("year"))}
    v(25mm)
  }
  pagebreak()
  set page(numbering: "i", footer: context {
    if counter(page).get().first() != 1 {align(center, counter(page).display("i"))}
  })
  counter(page).update(1)
  if named and has(s("dedication")) {
    align(center+horizon, s("dedication"))
    pagebreak()
  }
  if final {
    {
      set par(first-line-indent: 0pt, leading: 6pt, spacing: 8pt, justify: false)
      c([#doc Approval], weight: "bold")
      v(8mm)
      [This #lower(doc) entitled #strong(meta.title)#if has(author){[ by #author]} is approved for the degree of #degree.]
      v(16mm)
      align(right, {
        c([Examiners], weight: "bold")
        v(8mm); signature([]); v(10mm); signature([]); v(10mm); signature([])
        v(8mm); c([Supervisor(s)], weight: "bold")
        v(8mm); signature([]); v(10mm); signature([])
        v(8mm); c([Chairperson], weight: "bold"); v(8mm); signature([])
      })
      [Date: #p("signed_date")]
      parbreak()
      [Place: #p("place")]
    }
    pagebreak()
  }
  {
    set par(first-line-indent: 0pt,leading: 6pt,spacing: 12pt,justify: true)
    c([Declaration], weight: "bold")
    v(4mm)
    if named {
      [I declare that this submission is my own work; contributions and wording of others have been properly acknowledged and referenced.]
      parbreak()
      [I affirm academic honesty and integrity, and confirm that I have not misrepresented or fabricated or falsified material in this submission.]
      parbreak()
      [I understand violations may result in institutional disciplinary action or action by rights holders.]
      parbreak()
      if ai == "used" {
        [I declare that I have used the following AI or similar tools:]
        if has(p("ai_tools")) {parbreak(); p("ai_tools")} else {v(4mm); line(length: 100%, stroke: .4pt)}
        parbreak()
        [for the purpose of #p("ai_purpose")]
        if not has(p("ai_purpose")) {v(4mm); line(length: 100%, stroke: .4pt)}
      } else if ai == "no" {
        strong([I declare that I have not used any modern AI tools or similar tools for writing this thesis.])
      } else {
        [AI tools declaration:]
        v(4mm)
        line(length: 100%,stroke: .4pt)
      }
      v(14mm)
      signature([Signature])
      v(6mm)
      signature([Name of the student], n: author)
      v(6mm)
      signature([Roll No.], n: p("student_id"))
      [Date: #p("signed_date")]
    }
  }
  set heading(numbering: none)
  show heading: set text(size: 16pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
  show heading: set block(above: 15mm,below: 15mm,sticky: true)
  show heading.where(level: 1): set text(size: 18pt)
  show heading.where(level: 1): set block(below: 25mm)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set heading(hanging-indent: 0pt)
  show heading.where(level: 2): set align(left)
  show heading.where(level: 3): set text(size: 14pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size: 12pt)
  let front(title, body, listed: true) = {
    pagebreak(weak: true)
    show heading: set block(above: 6pt, below: 12pt)
    heading(numbering: none, outlined: listed, title)
    body
  }
  if has(s("abstract")) {
    front([Abstract], {
      s("abstract")
      if has(s("thesis-layout")) {parbreak(); strong([Layout of the thesis]); parbreak(); s("thesis-layout")}
      if has(meta.keywords) {parbreak(); [*Keywords:* #meta.keywords]}
    })
  }
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      front([Contents], {
        set par(first-line-indent: 0pt,leading: 3pt,spacing: 7pt,justify: false)
        show outline.entry.where(level: 1): e => {
          let h = e.element
          if h.func() == heading and h.numbering in (chapter-num, app-num) {
            let n = counter(heading).at(h.location()).first()
            let label = if h.numbering == chapter-num {[#n]} else {[Appendix #numbering("I", n)]}
            link(h.location(), block(width: 100%, [#strong([#label #h.body]) #box(width: 1fr,repeat[.]) #e.page()]))
          } else {e}
        }
        outline(title: none, target: heading.where(outlined: true), depth: 3, indent: 1.2em)
      }, listed: false)
    }
  }
  context {
    if query(figure.where(kind: image)).len() > 0 {
      front([List of Figures], {set par(first-line-indent: 0pt,leading: 3pt,spacing: 7pt); outline(title: none,target: figure.where(kind: image))})
    }
  }
  context {
    if query(figure.where(kind: table)).len() > 0 {
      front([List of Tables], {set par(first-line-indent: 0pt,leading: 3pt,spacing: 7pt); outline(title: none,target: figure.where(kind: table))})
    }
  }
  if has(s("abbreviations")) {front([Abbreviations], s("abbreviations"))}
  if has(s("nomenclature")) {front([Notation and Nomenclature], s("nomenclature"))}
  if has(s("body")) or has(s("appendix")) or has(s("bibliography")) {
    pagebreak(weak: true)
    counter(page).update(1)
  }
  let blank-page() = {
    let pg = here().page()
    query(metadata.where(value: "bombay-duplex-blank")).any(m => m.location().page() == pg) and not query(heading.where(level: 1)).any(h => h.location().page() == pg)
  }
  let current-chapter = context {
    let pg = here().page()
    let hs = query(heading.where(level: 1)).filter(h => h.location().page() <= pg)
    if not blank-page() and hs.len() > 0 and hs.last().location().page() < pg {
      let hh = hs.last()
      let n = counter(page).get().first()
      let seq = counter(heading).at(hh.location()).first()
      let chap = if hh.numbering == chapter-num {[Chapter #seq]} else if hh.numbering == app-num {[Appendix #numbering("I", seq)]} else {hh.body}
      if calc.odd(n) {align(right, [#hh.body #h(12pt) #n])}
      else {align(left, [#n #h(12pt) #chap])}
    }
  }
  set page(numbering: "1", header: if use-header {current-chapter} else {none}, footer: context {
    let n = counter(page).get().first()
    let pg = here().page()
    let starts = query(heading.where(level: 1)).filter(h=>h.location().page()==pg)
    if not blank-page() and n != 1 and (not use-header or starts.len()>0) {
      align(center, counter(page).display("1"))
    }
  })
  set figure(numbering: n=>[#counter(heading).get().first().#n],gap: 7pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set text(size: 12pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt, justify: false)
  set table(align: left+top,inset: (x: 5pt,y: 4pt))
  show table: set text(size: 11pt)
  show table: set par(first-line-indent: 0pt,leading: 3pt,spacing: 3pt,justify: false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let startchapter(h) = {
    pagebreak(weak: true)
    if double {metadata("bombay-duplex-blank"); pagebreak(weak: true, to: "odd")}
    counter(figure.where(kind: table)).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(math.equation).update(0)
    v(75mm)
    h
  }
  if has(s("body")) {
    counter(heading).update(0)
    set heading(numbering: chapter-num)
    show heading.where(level: 1): h => startchapter(h)
    s("body")
  }
  if has(s("appendix")) {
    pagebreak(weak: true)
    counter(heading).update(0)
    set heading(numbering: app-num, supplement: [Appendix])
    set figure(numbering:n=>[#numbering("I",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("I",counter(heading).get().first()).#n)])
    show heading.where(level: 1): h => startchapter(h)
    s("appendix")
  }
  if has(s("bibliography")) {
    front([Literature Cited], {set par(first-line-indent:0pt,leading:6pt,spacing:8pt);render-bib(s("bibliography"))})
  }
  if named and has(s("publications")) {front([Publications by the Candidate],s("publications"))}
  if named and has(s("acknowledgements")) {front([Acknowledgments],s("acknowledgements"))}
}
