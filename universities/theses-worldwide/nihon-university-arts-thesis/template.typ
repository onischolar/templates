#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: none)
  let has(k) = s(k) not in (none, [])
  let ja = meta.lang_code != "en"
  let tr(a, b) = if ja { a } else { b }
  let named = not meta.is_blind
  let degree = g("degree", default: "master")
  let doctoral = degree in ("doctor", "doctor-summary")
  let synopsis = degree == "doctor-summary"
  let names = meta.authors.map(a => a.name).filter(x => x != "" and x != none)
  let author = if named and names.len() > 0 { names.first() } else { "" }
  let major = (literary: "文芸学", image: "映像芸術", fine: "造形芸術", music: "音楽芸術", performing: "舞台芸術").at(g("major", default: "literary"), default: "文芸学")
  let j(t) = oni-passage("ja", t)
  let size = 12pt
  let baseline = 18.75pt
  let lead = baseline - size
  let c(t) = block(width: 100%, align(center, t))
  let next() = pagebreak(weak: true)
  let h0(t, listed: true) = heading(level: 1, numbering: none, outlined: listed, t)
  set document(title: meta.title, author: if author != "" { (author,) } else { () })
  set page(paper: "a4", margin: (top: 30mm, bottom: 25mm, left: 30mm, right: 30mm), numbering: none)
  set text(font: tr(zh-serif, latin-serif), size: size, lang: tr("ja", "en"), region: tr("JP", "GB"), top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: lead, spacing: lead, first-line-indent: (amount: size, all: true))
  if synopsis {
    set page(margin: (top: 20mm, bottom: 20mm, left: 25mm, right: 25mm), numbering: "1", footer: context align(center, counter(page).display("1")), footer-descent: 5mm)
    set text(font: ("MS Mincho",)+zh-serif, lang: "ja", region: "JP", size: 10pt)
    set par(justify: true, leading: 4.55pt, spacing: 4.55pt, first-line-indent: (amount: 10pt, all: true))
    set heading(numbering: none)
    show heading: set text(size: 12pt)
    show heading: set par(first-line-indent: 0pt)
    show heading: set block(sticky: true, above: 2.55pt, below: 4.55pt)
    v(34pt)
    c(text(size: 12pt, [論文の内容の要旨]))
    v(15pt)
    {
      set par(justify: false, first-line-indent: 0pt)
      if author != "" { [氏名：#author]; parbreak() }
      [博士の専攻分野の名称：博士（芸術学）]
      parbreak()
      [論文題名：#meta.title]
      if g("subtitle") != "" { [—#g("subtitle")—] }
      if g("japanese_title") != "" { [（#g("japanese_title")）] }
    }
    v(14pt)
    if ja and has("abstract") { j(s("abstract")) }
    else if not ja and has("abstract-ja") { j(s("abstract-ja")) }
    else { s("body") }
    if has("bibliography") or has("bib_manual") {
      h0([参考文献])
      render-bib(s("bibliography"), size: 10pt, leading: 4.55pt, hanging-indent: 10pt)
    }
  } else {
    {
      set par(justify: false, first-line-indent: 0pt, leading: 8pt, spacing: 0pt)
      v(35pt)
      if doctoral {
        c(text(size: 14pt, j([#g("academic_year")　学位請求論文])))
      } else {
        c(text(size: 14pt, j(g("academic_year"))))
        c(text(size: 14pt, j(if degree == "master-work" { [修士作品] } else if degree == "master-production" { [修士制作] } else { [修士論文] })))
      }
      v(145pt)
      c(text(size: 22pt, meta.title))
      if g("subtitle") != "" { v(12pt); c(text(size: 14pt, [—#g("subtitle")—])) }
      v(1fr)
      c(text(size: 14pt, j([日本大学大学院芸術学研究科])))
      v(10pt)
      c(text(size: 14pt, j(if doctoral { [博士後期課程芸術専攻] } else { [博士前期課程 #major 専攻] })))
      v(21pt)
      if author != "" {
        if not doctoral and g("student_id") != "" {
          c(text(size: 14pt, j([#g("student_id") 番　#author])))
        } else { c(text(size: 14pt, author)) }
      }
      v(80pt)
    }
    next()
    counter(page).update(1)
    set page(numbering: "1", footer: context align(center, counter(page).display("1")), footer-descent: 6mm)
    set heading(numbering: (..n) => if n.pos().len() == 1 { tr([第 #n.pos().first() 章], [Chapter #n.pos().first()]) } else { numbering("1-1", ..n.pos()) }, supplement: tr([節], [Section]))
    show heading: set par(first-line-indent: 0pt)
    show heading: set text(size: size, weight: "bold")
    show heading: set block(sticky: true, above: lead, below: lead)
    show heading.where(level: 1): set text(size: 14pt)
    show heading.where(level: 1): set block(above: baseline - 14pt, below: lead)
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
      h0([要旨], listed: false)
      j(s("abstract-ja"))
      next()
    }
    if has("symbols") { h0(tr([記号一覧], [List of Symbols]), listed: false); s("symbols"); next() }
    context {
      if query(heading.where(outlined: true)).len() > 0 {
        outline(title: tr([目次], [Contents]), depth: 3)
        next()
      }
    }
    if g("figure_lists", default: "no") == "yes" {
      context {
        if query(figure.where(kind: image)).len() > 0 {
          outline(title: tr([図目次], [List of Figures]), target: figure.where(kind: image))
          next()
        }
        if query(figure.where(kind: table)).len() > 0 {
          outline(title: tr([表目次], [List of Tables]), target: figure.where(kind: table))
          next()
        }
      }
    }
    counter(page).update(1)
    counter(heading).update(0)
    let ap = state("nihon-arts-appendix", "")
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
    show footnote.entry: set text(size: 10pt)
    show footnote.entry: set par(leading: 3pt, first-line-indent: 0pt)
    s("body")
    if has("appendix") {
      next()
      h0(tr([付録], [Appendix]))
      counter(heading).update(0)
      {
        set heading(numbering: "A.1", supplement: tr([付録], [Appendix]))
        show heading.where(level: 1): h => context {
          ap.update(numbering("A", counter(heading).get().first()))
          counter(figure.where(kind: image)).update(0)
          counter(figure.where(kind: table)).update(0)
          counter(math.equation).update(0)
          h
        }
        s("appendix")
      }
    }
    if has("bibliography") or has("bib_manual") {
      next()
      h0(tr([参考文献], [References]))
      render-bib(s("bibliography"), size: size, leading: lead, hanging-indent: 18pt)
    }
    if named and has("acknowledgements") {
      next()
      h0(tr([謝辞], [Acknowledgments]))
      s("acknowledgements")
    }
  }
}
