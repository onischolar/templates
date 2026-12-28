#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]), layout: p => {
    let caps = block(width: 100%, sticky: p.above, above: if p.above {0pt} else {5pt}, below: if p.above {5pt} else {0pt}, {
      set text(font: zh-strong, size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: false)
      align(center, p.captions)
    })
    let note = if p.note != none {
      block(width: 100%, above: 3pt, below: 3pt, {
        set text(font: zh-serif, size: 9pt)
        set par(first-line-indent: 0pt, leading: 5pt, justify: false)
        align(left, p.note)
      })
    }
    if p.above { p.words; caps; align(center, p.body); note }
    else { align(center, p.body); caps; note }
    p.footnotes
  })
  let f(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ], ())
  let people = if meta.is_blind {()} else {meta.authors}
  let raw = people.map(a => a.affiliation_list).flatten().filter(u => has(u.name))
  let units = raw.dedup(key: u => u.name)
  let en-unit(u) = raw.find(x => x.name == u.name and has(x.at("name_en", default: "")))
  let corresponding(a) = a.at("corresponding", default: false)
  let names(en: false) = people.map(a => {
    let name = a.at(if en {"name_en"} else {"name"}, default: "")
    let ids = a.affiliation_list.filter(u => has(u.name) and (not en or en-unit(u) != none))
      .map(u => str(units.position(x => x.name == u.name)+1)).dedup()
    if has(name) {
      [#name#if ids.len() > 0 or corresponding(a) {super(ids.join(",") + if corresponding(a) {"*"} else {""})}]
    }
  }).filter(has).join(if en {[, ]} else {[，]})
  let addresses(en: false) = units.enumerate().filter(((i,u)) => not en or en-unit(u) != none)
    .map(((i,u)) => [#(i+1). #if en {en-unit(u).name_en} else {u.name}])
    .join(if en {[; ]} else {[；]})
  let hdr = context {
    if counter(page).get().first() == 1 {
      set text(font: zh-serif, size: 9pt)
      set par(first-line-indent: 0pt)
      pad(left: 30mm, [半导体技术])
      line(length: 100%, stroke: .6pt)
      v(1pt)
      line(length: 100%, stroke: .4pt)
    } else { line(length: 100%, stroke: .5pt) }
  }
  let frame = (paper: "a4", margin: (x: 20mm, top: 70.9pt, bottom: 62.35pt), header: hdr, header-ascent: 22pt)
  set document(title: meta.title, author: people.map(a => a.name))
  set page(..frame, columns: if has(s("body")) {2} else {1})
  set columns(gutter: 21.2pt)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.05pt, spacing: 5.05pt, justify: true)
  let row(c, fs: 10.5pt, font: zh-serif, pitch: 15.55pt, weight: "regular", where: left, above: 0pt, below: 0pt, sticky: false) = if has(c) {
    block(width: 100%, above: above, below: below, sticky: sticky, {
      set text(font: font, size: fs, weight: weight, top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: calc.max(1pt, pitch - fs), spacing: calc.max(1pt, pitch - fs), justify: where == left)
      align(where, c)
    })
  }
  let first(note: none) = {
    row([#meta.title#note], fs: 18pt, font: zh-strong, pitch: 25pt, where: center, above: 15.55pt, below: 8pt, weight: "regular", sticky: true)
    row(names(), fs: 12pt, font: zh-kai, pitch: 17pt, where: center, below: 3pt)
    if has(addresses()) { row([（#addresses()）], fs: 9pt, font: zh-kai, pitch: 10pt, where: center, below: 6pt) }
    if has(s("abstract")) { row([#h(21pt)#text(font: zh-strong)[摘要：]#s("abstract")]) }
    if meta.keywords_list.len() > 0 { row([#h(21pt)#text(font: zh-strong)[关键词：]#text(font: zh-kai, meta.keywords_list.join("；"))]) }
    if has(f("clc")) or has(f("document_code")) or has(f("article_number")) {
      row([#h(21pt)#if has(f("clc")) {[#text(font: zh-strong)[中图分类号：]#f("clc")　]}#if has(f("document_code")) {[#strong[文献标识码：]#f("document_code")　]}#if not meta.is_blind and has(f("article_number")) {[#strong[文章编号：]#f("article_number")]}])
    }
    row(f("title_en"), fs: 15pt, font: latin-serif, pitch: 21pt, where: center, weight: "bold", above: 6pt, below: 5pt, sticky: true)
    row(names(en: true), fs: 12pt, font: latin-serif, pitch: 17pt, where: center)
    if has(addresses(en: true)) { row([(#addresses(en: true))], fs: 9pt, font: latin-serif, pitch: 12pt, where: center, below: 5pt) }
    if has(s("abstract-en")) { row([#h(21pt)#strong[Abstract: ]#s("abstract-en")], font: latin-serif, pitch: 13pt) }
    if meta.keywords_en_list.len() > 0 { row([#h(21pt)#strong[Keywords: ]#meta.keywords_en_list.join("; ")], font: latin-serif, pitch: 13pt) }
    if has(f("eeacc")) { row([#h(21pt)#strong[EEACC: ]#f("eeacc")], font: latin-serif, pitch: 13pt) }
  }
  let notes = ()
  if not meta.is_blind {
    if has(f("received")) { notes.push([#strong[收稿日期：]#f("received")]) }
    if has(f("revised")) { notes.push([#strong[修回日期：]#f("revised")]) }
    if has(f("funding")) { notes.push([#strong[基金项目：]#f("funding")]) }
  }
  let first-note = if notes.len() > 0 {
    footnote(numbering: _ => [], {
      set text(font: zh-serif, size: 9pt)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
      for n in notes { n; parbreak() }
    })
  }
  context {
    if not has(s("body")) {
      first(note: first-note)
      if notes.len() > 0 { counter(footnote).update(0) }
    } else if measure(first(), width: 170mm).height > 620pt {
      set page(..frame, columns: 1)
      first(note: first-note)
      if notes.len() > 0 { counter(footnote).update(0) }
    } else {
      place(top, scope: "parent", float: true, clearance: 8pt, first())
      if notes.len() > 0 { first-note; counter(footnote).update(0) }
    }
  }
  set footnote.entry(separator: line(length: 32%, stroke: .4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set heading(numbering: "1.1")
  show heading: set text(font: zh-serif, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
  show heading.where(level: 1): set text(font: zh-fangsong, size: 14pt, top-edge: 14pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 5.05pt, justify: false)
  show heading: set block(above: 6pt, below: 6pt, sticky: true)
  show heading.where(level: 1): h => {
    if h.numbering != none and h.body in ([引言], [前言], [绪论]) {
      block(sticky: true, width: 100%, [0 #h.body])
      counter(heading).update(0)
    } else { h }
  }
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure: set block(above: 6pt, below: 6pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 7.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", number-align: end)

  if has(s("body")) { s("body") }
  if has(s("appendix")) {
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not meta.is_blind and has(s("acknowledgements")) { row([#strong[致谢：]#s("acknowledgements")]) }
  let manual = s("bib_manual")
  if has(manual) or has(s("bibliography")) {
    row([参考文献：], font: zh-strong, weight: "bold", above: 6pt, below: 5pt, sticky: true)
    render-bib(s("bibliography"), size: 9pt, leading: 5pt, hanging-indent: 2em)
  }
  if not meta.is_blind {
    let photo = s("author-photo-1")
    let mail = people.map(a => a.at("email", default: "")).filter(has).dedup()
    let contact = (f("contact"), mail.join("；")).filter(has).join("；")
    let bio = {
      if has(f("author_bio")) { [#f("author_bio")]; parbreak() }
      if has(f("correspondence")) { [#strong[通信作者：]#f("correspondence")]; parbreak() }
      if has(f("advisor_bio")) { [#strong[导师简介：]#f("advisor_bio")]; parbreak() }
      if has(contact) { [#strong[联系信息：]#contact] }
    }
    if has(photo) or has(bio) {
      row([作者简介：], font: zh-strong, weight: "bold", above: 10pt, below: 5pt, sticky: true)
      set text(font: zh-serif, size: 9pt)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
      if has(photo) {
        let raw-photo = {
          show figure.where(kind: image): it => it.body
          photo
        }
        let fitted = context {
          let intrinsic = measure(raw-photo)
          let factor = calc.min(20mm / intrinsic.width, 30mm / intrinsic.height)
          scale(x: factor * 100%, y: factor * 100%, reflow: true, raw-photo)
        }
        grid(columns: (20mm, 1fr), gutter: 5pt, align: left + top, fitted, bio)
      } else { bio }
    }
  }
}
