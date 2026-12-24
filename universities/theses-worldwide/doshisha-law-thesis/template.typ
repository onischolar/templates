#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let ja = meta.lang_code != "en"
  let tr(a, b) = if ja { a } else { b }
  let doc = g("degree", default: "master")
  let doctoral = doc == "doctor"
  let synopsis = doc == "master-summary"
  let named = not meta.is_blind
  let names = meta.authors.map(a => a.name).filter(a => a != "" and a != none)
  let author = if named and names.len() > 0 { names.first() } else { "" }
  let j(t) = oni-passage("ja", t)
  let c(t) = block(width: 100%, align(center, t))
  let next() = pagebreak(weak: true)
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  let size = tr(10.5pt, 12pt)
  let baseline = if doctoral and ja {20.4pt} else {tr(21.9pt, 26.28pt)}
  let lead = baseline - size
  set document(title: meta.title, author: if author != "" { (author,) } else { () })
  set page(paper: "a4", margin: (top: 35mm, bottom: 30mm, left: 30mm, right: 30mm), numbering: none)
  set text(font: tr(zh-serif, latin-serif), size: size, lang: tr("ja", "en"), region: tr("JP", "US"), top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: lead, first-line-indent: (amount: size, all: true))
  {
    set par(justify: false, leading: lead, spacing: 0pt, first-line-indent: 0pt)
    if doctoral {
      v(77pt)
      c(text(size: 12pt, tr([博士論文], [Doctoral Dissertation])))
      v(35pt)
      c(text(size: 12pt, meta.title))
      v(1fr)
      c(text(size: 12pt, tr([同志社大学大学院法学研究科博士課程], [Graduate School of Law, Doshisha University])))
      c(text(size: 12pt, tr([後期課程], [Doctoral Program])))
      v(35pt)
      c(text(size: 12pt, [#g("major") #if g("entry_year") != "" { [#g("entry_year") #tr([年度], [])] } #if named { g("student_id") }]))
      v(1fr)
      if named { c(text(size: 12pt, [#tr([氏名], [Name])　#author])) }
      v(67pt)
    } else {
      v(6pt)
      c(if synopsis { tr([修士論文梗概], [Master’s Thesis Synopsis]) } else { tr([修士論文], [Master’s Thesis]) })
      v(if synopsis {207pt} else {185pt})
      align(left, meta.title)
      v(1fr)
      align(left, tr([同志社大学大学院法学研究科博士課程], [Graduate School of Law, Doshisha University]))
      v(lead)
      align(left, tr([前期課程], [Master’s Program]))
      v(lead)
      align(left, pad(left: size, g("major")))
      v(lead)
      if named {
        align(left, pad(left: size, [#tr([学生ＩＤ：], [Student ID: ])#g("student_id")]))
        v(baseline + lead)
        align(left, pad(left: size, [#tr([氏名], [Name])　#author]))
      }
      v(93pt)
    }
  }
  next()
  if not doctoral and not synopsis and named and g("photo_page", default: "yes") == "yes" {
    v(165pt)
    if has("photo") { align(center, s("photo")) }
    else {
      align(center, block(width: 40mm, height: 53mm, stroke: .6pt, align(center + horizon, text(size: 12pt, j([写真 \ (Glossy Photo) \ タテ 5.3 cm \ ヨコ 4 cm])))))
    }
    next()
  }
  set heading(numbering: (..n) => {
    let p = n.pos()
    if doctoral and ja and p.len() == 1 { "第" + numbering("一", p.first()) + "章" }
    else if doctoral and ja and p.len() == 2 { "第" + numbering("一", p.last()) + "節" }
    else if p.len() == 1 { numbering("I", p.first()) }
    else if doctoral and ja and p.len() == 3 { numbering("1", p.last()) }
    else if doctoral and ja and p.len() == 4 { numbering("(1)", p.last()) }
    else if doctoral and ja and p.len() >= 5 { numbering("(a)", p.last()) }
    else if p.len() == 2 { numbering("1", p.last()) }
    else if p.len() == 3 { numbering("(1)", p.last()) }
    else if p.len() == 4 { numbering("(a)", p.last()) }
    else { numbering("(i)", p.last()) }
  }, supplement: tr([節], [Section]))
  show heading: set text(weight: "bold", size: size)
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(sticky: true, above: lead, below: lead)
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 1): set block(above: baseline - 12pt, below: lead)
  if synopsis {
    counter(page).update(1)
    set page(numbering: "1", footer: context align(center, counter(page).display("1")), footer-descent: 5mm)
    if has("abstract") { s("abstract") } else { s("body") }
    if has("bibliography") or has("bib_manual") {
      h0(tr([参考文献], [References]))
      render-bib(s("bibliography"), size: size, leading: lead, hanging-indent: size)
    }
  } else {
    if has("abstract") {
      h0(tr([要旨], [Abstract]), listed: false)
      s("abstract")
      if meta.keywords != "" { parbreak(); [#tr([キーワード], [Keywords]): #meta.keywords] }
      next()
    }
    if ja and has("abstract-en") {
      h0([Abstract], listed: false)
      text(font: latin-serif, lang: "en", s("abstract-en"))
      next()
    }
    if not ja and has("abstract-ja") {
      h0(j([要旨]), listed: false)
      j(s("abstract-ja"))
      next()
    }
    if has("symbols") {
      h0(tr([記号一覧], [List of Symbols]), listed: false)
      s("symbols")
      next()
    }
    context {
      if query(heading.where(outlined: true)).len() > 0 {
        outline(title: tr([目次], [Contents]), depth: 5)
        if has("appendix") and g("back_numbering", default: "no") == "no" { tr([付録], [Appendix]) }
        if has("bibliography") or has("bib_manual") { parbreak(); tr([参考文献], [References]) }
        next()
      }
    }
    counter(page).update(1)
    set page(numbering: "1", footer: context align(center, counter(page).display("1")), footer-descent: 5mm)
    counter(heading).update(0)
    let ap = state("doshisha-law-appendix", "")
    let num(n) = {
      let a = ap.get()
      if a != "" { a + "." + str(n) } else { str(n) }
    }
    show figure.where(kind: image): set figure(supplement: tr([図], [Figure]), numbering: num)
    show figure.where(kind: table): set figure(supplement: tr([表], [Table]), numbering: num)
    show figure.where(kind: image): set figure.caption(position: bottom)
    show figure.where(kind: table): set figure.caption(position: top)
    show figure.caption: cap => block(width: 100%, sticky: cap.position == top, align(center, cap))
    show figure: set block(above: lead, below: lead)
    set table(align: left + top)
    show table.cell: set align(left + top)
    show table.cell: set par(justify: false, first-line-indent: 0pt)
    set math.equation(numbering: n => [(#num(n))], supplement: tr([式], [Equation]))
    show footnote.entry: set text(size: 9.5pt)
    show footnote.entry: set par(leading: 4.5pt, first-line-indent: 0pt)
    show heading.where(level: 1): h => {
      if doctoral and h.numbering != none { next() }
      if doctoral and ja and h.numbering != none { align(center, h) } else { h }
    }
    s("body")
    if has("appendix") or has("bibliography") or has("bib_manual") or (named and has("acknowledgements")) {
      next()
      let back = g("back_numbering", default: "no") == "yes"
      if back { counter(page).update(1) }
      set page(numbering: if back { "i" } else { none }, footer: if back { context align(center, counter(page).display("i")) } else { none })
      if has("appendix") {
        counter(heading).update(0)
        {
          set heading(numbering: (..n) => if n.pos().len() == 1 { tr([付録 #numbering("A", n.pos().first())], [Appendix #numbering("A", n.pos().first())]) } else { numbering("A.1", ..n.pos()) }, outlined: back, supplement: tr([付録], [Appendix]))
          show heading.where(level: 1): h => context {
            ap.update(numbering("A", counter(heading).get().first()))
            counter(figure.where(kind: image)).update(0)
            counter(figure.where(kind: table)).update(0)
            counter(math.equation).update(0)
            h
          }
          s("appendix")
        }
        next()
      }
      if has("bibliography") or has("bib_manual") {
        h0(tr([参考文献], [References]), listed: false)
        render-bib(s("bibliography"), size: size, leading: lead, hanging-indent: size)
        next()
      }
      if named and has("acknowledgements") {
        h0(tr([謝辞], [Acknowledgments]), listed: false)
        s("acknowledgements")
      }
    }
  }
}
