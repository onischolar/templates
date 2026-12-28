#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let info = authors.map(a => {
    let u = a.at("affiliation_list", default: ()).filter(x => has(x.name)).map(x => x.name)
    let em = a.at("email", default: "")
    [#a.name#if u.len() > 0 { [，#u.join("；")] }#if has(em) { [，#em] }]
  })
  let lead = 8.7pt
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 12pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  let field(label, body, font: zh-serif, lang: "zh") = if has(body) {
    block(width: 100%, {
      set text(font: font, lang: lang)
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
      [#text(weight: "bold", label)#body]
    })
  }
  if named {
    if info.len() > 0 { field([作者及单位：], info.join([；#linebreak()])) }
    field([联系方式：], get("contact"))
  }
  block(width: 100%, above: 12pt, below: 12pt, {
    set text(font: zh-strong, size: 16pt, weight: "bold")
    set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: false)
    align(center, meta.title)
  })
  field([摘　要：], slot("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  if has(meta.at("title_en", default: "")) or has(slot("abstract-en")) {
    block(width: 100%, above: 6pt, below: 6pt, {
      set text(font: latin-serif, size: 12pt, weight: "bold", lang: "en")
      set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
      align(center, meta.at("title_en", default: ""))
    })
    field([Abstract: ], slot("abstract-en"), font: latin-serif, lang: "en")
    if meta.keywords_en_list.len() > 0 { field([Keywords: ], meta.keywords_en_list.join("; "), font: latin-serif, lang: "en") }
  }
  v(6pt)
  let hnum(..ns) = {
    let n = ns.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("（一）", n.last()) }
    else if n.len() == 3 { numbering("1.", n.last()) }
    else { numbering("（1）", n.last()) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 1): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 2): set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading.where(level: 2): set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 2): it => pad(left: 24pt, it)
  show heading.where(level: 3): set text(font: zh-serif, weight: "regular")
  show heading.where(level: 3): it => [#if it.numbering!=none{counter(heading).display(it.numbering)} #it.body。]
  show heading.where(level: 4): set text(font: zh-serif, weight: "regular")
  show heading.where(level: 4): it => [#if it.numbering!=none{counter(heading).display(it.numbering)}#it.body。]
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 10.5pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  show: oni-figures
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 12pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  if has(slot("body")) { oni-run-in-headings(slot("body"), levels: (3, 4)) }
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
        oni-run-in-headings(run.join(), levels: (3, 4))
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
  if named and has(slot("acknowledgements")) { field([致谢：], slot("acknowledgements")) }
  if named { field([基金项目：], get("funding")) }
  let refs = slots.at("bib_entries", default: ())
  let manual = slot("bib_manual")
  if refs.len() > 0 or has(manual) {
    block(width: 100%, above: 12pt, below: lead, sticky: true, text(font: zh-strong, weight: "bold")[主要参考文献])
    set par(first-line-indent: 0pt, leading: lead, spacing: lead)
    if has(manual) { manual }
    let numbered = meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E6%B5%99%E6%B1%9F%E5%A4%A7%E5%AD%A6%EF%BC%88%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6%E7%B1%BB%EF%BC%89/%E6%B5%99%E6%B1%9F%E5%A4%A7%E5%AD%A6%EF%BC%88%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6%E7%B1%BB%EF%BC%89.csl") and refs.any(e=>e.label!=none)
    let sorted = if numbered {refs}else{refs.filter(e => e.lang == "zh").sorted(key: e => e.order) + refs.filter(e => e.lang != "zh").sorted(key: e => e.order)}
    let ordered = sorted.enumerate().map(((i, e)) => {
      if not numbered {e.label = [#str("[" + str(i + 1) + "]")]}
      e
    })
    if ordered.len() > 0 {
      oni-bib-default(mode: "hanging", entries: ordered, leading: lead, entry-spacing: lead, hanging-indent: 24pt)
    }
  }
}
