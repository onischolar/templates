#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, d: "") = meta.at(k, default: d)
  let at(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ], ())
  let numbered = get("heading_numbers", d: "plain") == "numbered"
  let name = if not meta.is_blind and meta.authors.len() > 0 { meta.authors.first().name } else { "" }
  set document(title: meta.title, author: if has(name) { (name,) } else { () })
  set page(paper: "us-letter", margin: 1in)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 12pt, bottom-edge: 0pt)
  set par(leading: 15.6pt, spacing: 15.6pt, justify: false, first-line-indent: 0pt)
  set heading(numbering: none, outlined: false)
  show heading: set text(size: 12pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: 18pt, below: 42pt, sticky: true)
  {
    set align(center)
    set par(leading: 2pt, spacing: 2pt)
    v(42pt)
    upper(meta.title)
    v(28pt)
    if has(name) {
      [By]
      v(28pt)
      name
    }
    v(140pt)
    [THESIS]
    v(28pt)
    [Submitted to]
    parbreak()
    [Northern Michigan University]
    parbreak()
    [In partial fulfillment of the requirements]
    parbreak()
    [For the degree of]
    if has(get("degree")) { v(28pt); upper(get("degree")) }
    v(28pt)
    [College of Graduate Studies and Research]
    if has(get("date")) { v(28pt); get("date") }
  }
  if not meta.is_blind {
    pagebreak(weak: true)
    {
      set par(leading: 2pt, spacing: 2pt)
      v(10pt)
      align(center)[SIGNATURE APPROVAL FORM]
      v(28pt)
      align(center, upper(meta.title))
      v(28pt)
      [This thesis#if has(name) { [ by #name] } is recommended for approval by the student’s Thesis Committee and Department Head#if has(get("department")) { [ in the Department of #get("department")] } and by the Dean of Graduate Studies and Research.]
      let sign(role, n) = {
        v(48pt)
        align(center, block(width: 85%, {
          set par(leading: 3pt, spacing: 3pt)
          line(length: 100%)
          grid(columns: (1fr, auto), align: (left, right), [#role#if has(n) { [: #n] }], [Date])
        }))
      }
      sign([Committee Chair], get("advisor"))
      let readers = get("committee").split(";").filter(x => x != "")
      for (i, member) in readers.enumerate() { sign(if i == 0 { [First Reader] } else { [Reader] }, member) }
      if readers.len() == 0 { sign([First Reader], "") }
      sign([Department Head], get("department_head"))
      sign([Dean of Graduate Studies and Research], get("graduate_dean"))
    }
  }
  pagebreak(weak: true)
  counter(page).update(1)
  set page(numbering: "i", footer: context align(center, counter(page).display("i")), footer-descent: 24pt)
  let front(title, body, listed: false) = {
    pagebreak(weak: true)
    heading(numbering: none, outlined: listed, title)
    body
  }
  show heading.where(level: 1): set align(center)
  set par(first-line-indent: (amount: .5in, all: true))
  if has(at("abstract")) {
    show heading: set block(below: 24pt)
    front([ABSTRACT], {
      align(center, {
        set par(first-line-indent: 0pt)
        upper(meta.title)
        if has(name) { parbreak(); [By]; parbreak(); name }
      })
      v(12pt)
      at("abstract")
    })
  }
  if has(get("copyright_year")) {
    pagebreak(weak: true)
    set align(center + horizon)
    [Copyright by]
    parbreak()
    upper(name)
    parbreak()
    get("copyright_year")
  }
  if has(at("dedication")) and not meta.is_blind { front([DEDICATION], align(center, at("dedication"))) }
  if has(at("acknowledgements")) and not meta.is_blind {
    front([ACKNOWLEDGMENTS], {
      at("acknowledgements")
      if has(get("style_manual")) { v(1fr); get("style_manual") }
    })
  }
  if has(at("preface")) and not meta.is_blind {
    front([PREFACE], {
      at("preface")
      if not has(at("acknowledgements")) and has(get("style_manual")) { v(1fr); get("style_manual") }
    })
  }
  context {
    if query(heading.where(outlined: true)).len() > 0 {
      front([TABLE OF CONTENTS], {
        set par(first-line-indent: 0pt, leading: 2pt, spacing: 12pt)
        show outline.entry: set block(above: 12pt, below: 12pt)
        show outline.entry.where(level: 1): e => {
          if e.element.supplement == [Chapter] {
            link(e.element.location(), e.indented(e.prefix(), [#upper(e.body()) #box(width: 1fr, e.fill) #e.page()]))
          } else { e }
        }
        outline(title: none, depth: 4, indent: .4in)
      })
    }
    for (title, kind) in (([LIST OF TABLES], table), ([LIST OF FIGURES], image)) {
      if query(figure.where(kind: kind)).len() > 0 {
        front(title, {
          set par(first-line-indent: 0pt, leading: 2pt, spacing: 12pt)
          show outline.entry: set block(above: 12pt, below: 12pt)
          outline(title: none, target: figure.where(kind: kind))
        }, listed: true)
      }
    }
  }
  if has(at("abbreviations")) { front([LIST OF SYMBOLS AND ABBREVIATIONS], at("abbreviations"), listed: true) }
  pagebreak(weak: true)
  counter(page).update(1)
  set page(numbering: "1", footer: context align(center, counter(page).display("1")), footer-descent: 24pt)
  counter(heading).update(0)
  set heading(numbering: if numbered { "1.1" } else { none }, outlined: true, supplement: [Section])
  show heading.where(level: 1): set heading(numbering: if numbered { "1." } else { none }, supplement: [Chapter])
  show heading: set block(above: 18pt, below: 12pt, sticky: true)
  show heading.where(level: 1): h => {
    if h.supplement == [Appendix] {
      pagebreak(weak: true)
      align(center, block(width: 100%, {
        [APPENDIX #context counter(heading).display("A")]
        v(42pt)
        upper(h.body)
        v(42pt)
      }))
    } else {
      pagebreak(weak: true)
      align(center, block(width: 100%, {
        if h.numbering == none { upper(h.body) } else { upper(h) }
        v(42pt)
      }))
    }
  }
  show heading.where(level: 2): set text(weight: "bold")
  show heading.where(level: 3): set text(weight: "bold")
  show heading.where(level: 4): set text(weight: "bold", style: "italic")
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  show quote.where(block: true): set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set figure(numbering: "1", gap: 6pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show table: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  set table(align: left + top)
  if not has(at("acknowledgements")) and not has(at("preface")) and has(get("style_manual")) {
    show heading.where(level: 1): h => {
      h
      context {
        let chapters = query(heading.where(level: 1, supplement: [Chapter]))
        if chapters.len() > 0 and h.location() == chapters.first().location() {
          set text(weight: "regular")
          align(left)[This thesis follows #get("style_manual").]
          parbreak()
        }
      }
    }
    at("body")
  } else { at("body") }
  if has(at("bibliography")) {
    front([REFERENCES], {
      set par(first-line-indent: 0pt, leading: 2pt, spacing: 12pt)
      render-bib(at("bibliography"), hanging-indent: .5in, leading: 2pt, entry-spacing: 12pt)
    }, listed: true)
  }
  if has(at("appendix")) {
    pagebreak(weak: true)
    counter(heading).update(0)
    show heading.where(level: 1): set heading(numbering: n => [Appendix #numbering("A", n):], supplement: [Appendix])
    show heading.where(level: 2): set heading(numbering: "A.1", supplement: [Section])
    show heading.where(level: 3): set heading(numbering: "A.1.1", supplement: [Section])
    at("appendix")
  }
}
