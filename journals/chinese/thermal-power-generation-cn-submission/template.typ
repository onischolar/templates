#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let all-units = authors.map(units).flatten()
  let unit-names = all-units.map(u => u.name).dedup()
  let author-line(en: false) = {
    let key = if en { "name_en" } else { "name" }
    authors.filter(a => has(a.at(key, default: ""))).map(a => {
      let numbers = units(a).map(u => unit-names.position(x => x == u.name) + 1).dedup()
      [#a.at(key)#if numbers.len() > 0 { super(numbers.map(str).join(",")) }]
    }).join(if en { [, ] } else { [，] })
  }
  let addresses(en: false) = {
    let output = ()
    for (index, name) in unit-names.enumerate() {
      let u = if en { all-units.find(a => a.name == name and has(a.at("name_en", default: ""))) } else { none }
      let value = if en { if u != none { u.name_en } else { "" } } else { name }
      if has(value) { output.push([#(index + 1). #value]) }
    }
    output.join(if en { [; ] } else { [；] })
  }
  let blue = rgb("#004CA0")
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(
    paper: "a4",
    margin: 20mm,
    columns: 2,
    number-align: right + top,
    numbering: "1",
    header-ascent: 0%,
    header: context {
      set text(font: zh-serif, size: 9pt)
      set par(first-line-indent: 0pt)
      if counter(page).get().first() == 1 {
        align(center, [
          #text(font: zh-kai, size: 12pt)[热力发电] \
          #text(font: latin-sans, size: 9pt)[THERMAL POWER GENERATION]
        ])
        line(length: 100%, stroke: 1.3pt)
        v(-2pt)
        line(length: 100%, stroke: 0.4pt)
      } else {
        grid(columns: (1fr, 4fr, 1fr),
          align(left, if calc.even(counter(page).get().first()) { counter(page).display() }),
          align(center, [热力发电]),
          align(right, if calc.odd(counter(page).get().first()) { counter(page).display() }),
        )
        line(length: 100%, stroke: 0.4pt)
      }
    },
    footer: context if counter(page).get().first() > 1 {
      align(center, text(font: latin-serif, size: 8pt,text("https://rlfd.cbpt.cnki.net")))
    },
  )
  set columns(gutter: 21pt)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: 5.35pt, spacing: 5.35pt, justify: true)
  let front-row(body, font: zh-serif, size: 10.5pt, weight: "regular", language: "zh", gap: 5pt, sticky: false, alignment: center, color: black) = if has(body) {
    block(width: 100%, below: gap, sticky: sticky, {
      set text(font: font, size: size, lang: language, weight: weight, fill: color)
      set par(first-line-indent: 0pt, leading: 0.51 * size, spacing: 0.51 * size, justify: alignment == left)
      align(alignment, body)
    })
  }
  let hanging(label, value, indent) = if has(value) {
    block(width: 100%, below: 4pt, {
      set text(font: zh-kai, size: 10.5pt)
      set par(first-line-indent: 0pt, leading: 5.35pt, spacing: 5.35pt, justify: true)
      grid(columns: (indent, 1fr), align: left + top, label, value)
    })
  }
  let front = {
    v(15.6pt)
    front-row(meta.title, font: zh-kai, size: 26pt, color: blue, gap: 15.6pt, sticky: true)
    if authors.len() > 0 {
      front-row(author-line(), font: zh-fangsong, size: 14pt, gap: 4pt, sticky: true)
      let addr = addresses()
      if has(addr) { front-row([（#addr）], font: zh-kai, gap: 15.6pt) }
    }
    hanging([［摘　　要］], slot("abstract"), 73.5pt)
    if meta.keywords_list.len() > 0 { hanging([［关 键 词］], meta.keywords_list.join("；"), 63pt) }
    if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
      v(15.6pt)
      front-row(meta.at("title_en", default: ""), font: latin-sans, size: 14pt, weight: "bold", language: "en", color: blue, gap: 15.6pt, sticky: true)
      if authors.len() > 0 {
        front-row(author-line(en: true), font: latin-serif, size: 12pt, language: "en", gap: 3pt, sticky: true)
        let addr = addresses(en: true)
        if has(addr) { front-row([(#addr)], font: latin-serif, size: 7.5pt, language: "en", gap: 8pt) }
      }
      if has(slot("abstract-en")) { front-row([*Abstract:* #slot("abstract-en")], font: latin-serif, language: "en", alignment: left) }
      if meta.keywords_en_list.len() > 0 { front-row([*Key words:* #meta.keywords_en_list.join("; ")], font: latin-serif, language: "en", alignment: left) }
    }
  }
  let notes = if named {
    (
      if has(get("funding")) { [*基金项目：* #get("funding")] },
      if has(get("funding_en")) { [Supported by: #get("funding_en")] },
      if has(get("first_author_bio")) { [*第一作者简介：* #get("first_author_bio")] },
      if has(get("corresponding_bio")) { [*通信作者简介：* #get("corresponding_bio")] },
    ).filter(has)
  } else { () }
  let notes-block = if notes.len() > 0 {
    block(width: 100%, {
      line(length: 34%, stroke: 0.6pt)
      for note in notes {
        front-row(note, size: 7.5pt, gap: 1.5pt, alignment: left)
      }
    })
  } else { [] }
  context {
    if oni-exceeds-page(front + notes-block, share: 0.9) {
      set page(columns: 1)
      if notes.len() > 0 { place(bottom, float: true, clearance: 8pt, notes-block) }
      front
    } else {
      place(top, scope: "parent", float: true, clearance: 10pt, front)
      if notes.len() > 0 { place(bottom, scope: "parent", float: true, clearance: 8pt, notes-block) }
    }
  }
  set heading(numbering: "1.1.1", supplement: [节])
  show heading: set par(first-line-indent: 0pt, leading: 5.35pt, spacing: 5.35pt, justify: false)
  show heading: set block(above: 2.5pt, below: 2.5pt, sticky: true)
  show heading.where(level: 1): set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level: 1): set text(font: zh-strong, size: 14pt, weight: "bold")
  show heading.where(level: 2): set text(font: zh-strong, size: 10.5pt, weight: "bold")
  show heading.where(level: 3): set text(font: zh-kai, size: 10.5pt, weight: "regular")
  show heading.where(level: 4): set text(font: zh-serif, size: 10.5pt, weight: "regular")
  show: oni-figures.with(translated: (image: [Fig.], table: [Tab.]))
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: 5.35pt, below: 5.35pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  show table.cell: set text(font: zh-serif, size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 3.75pt, spacing: 3.75pt, justify: false)
  set table(align: left + top, inset: (x: 3pt, y: 2pt))
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  {
    show heading.where(level: 1, numbering: "1.1.1"): h => context {
      let following = query(selector(heading).after(h.location(), inclusive: false))
      let has-subsections = following.len() > 0 and following.first().level > 1
      if h.body == [引言] and not has-subsections { counter(heading).update(0) } else { h }
    }
    slot("body")
  }
  if has(slot("appendix")) {
    {
      let ap-content=slot("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }
  }
  if named and has(slot("acknowledgements")) {
    heading(numbering: none)[致谢]
    slot("acknowledgements")
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    block(width: 100%, above: 5.35pt, below: 5.35pt, sticky: true, align(center, text(font: zh-strong, size: 10.5pt)[［参 考 文 献］]))
    render-bib(slot("bibliography"), size: 9pt, leading: 4pt, entry-spacing: 4pt, hanging-indent: 22.7pt)
  }
}
