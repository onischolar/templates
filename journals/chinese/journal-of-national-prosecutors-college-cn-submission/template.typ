#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let notes = slots.at("bib_entries", default: ()).filter(e => e.at("target", default: none) != none).map(e => label(e.target))
  show link: it => if it.dest in notes { it.body } else { it }
  set document(title: meta.title, author: authors.map(a=>a.name))
  set page(paper: "a4", margin: 25mm)
  set text(font: zh-serif, size: 12pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  let lead = 6pt
  set par(first-line-indent: (amount: 24pt, all: true), leading: lead, spacing: lead, justify: true)
  let centerline(c, size: 12pt, bold: false, en: false, below: 10pt) = if has(c) {
    block(width: 100%, sticky: true, below: below, {
      set text(font: if en { latin-serif } else if bold { zh-strong } else { zh-serif }, size: size, lang: if en { "en" } else { "zh" }, weight: if bold { "bold" } else { "regular" })
      set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
      align(center, c)
    })
  }
  let field(label, c, en: false, size: 10.5pt) = if has(c) {
    block(width: 100%, {
      set text(font: if en { latin-serif } else { zh-serif }, lang: if en { "en" } else { "zh" }, size: size)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: true)
      [#strong(label)#c]
    })
  }
  set page(numbering: "1", number-align: bottom + center)
  counter(page).update(1)
  set footnote(numbering: "〔1〕")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 8pt, gap: 4pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  centerline(meta.title, size: 20pt, bold: true)
  if authors.len()>0{centerline(authors.map(a=>a.name).join("　"),size:12pt,below:6pt)}
  if has(get("subtitle")) { centerline([——#get("subtitle")], size: 14pt) }
  field([〔摘 要〕　], s("abstract"))
  if meta.keywords_list.len() > 0 { field([〔关键词〕　], meta.keywords_list.join("；")) }
  let hnum(..args) = {
    let ns = args.pos()
    let n = ns.last()
    if ns.len() == 1 { numbering("一、", n) }
    else if ns.len() == 2 { numbering("（一）", n) }
    else if ns.len() == 3 { numbering("1.", n) }
    else { numbering("（1）", n) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-strong, size: 12pt, weight: "bold")
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 1): set align(center)
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  show: oni-caption-en-above
  set figure(numbering: "1", gap: 4pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: left + top, inset: (x: 4pt, top:3pt,bottom:6pt))
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  s("body")
  if has(s("appendix")) {
    {
      let ap-content=s("appendix")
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
  if has(s("bib_manual")) { footnote(s("bib_manual")) }
  if named and has(s("acknowledgements")) { field([致谢：],s("acknowledgements")) }
  if has(get("title_en")) { centerline(get("title_en"), size: 14pt, en: true, bold: true, below: 6pt) }
  let en-auth=authors.map(a=>a.at("name_en",default:"")).filter(has)
  if en-auth.len()>0{centerline(en-auth.join(", "),en:true,below:5pt)}
  field([Abstract: ], s("abstract-en"), en: true)
  if meta.keywords_en_list.len() > 0 { field([Key words: ], meta.keywords_en_list.join("; "), en: true) }
  if named {
    for a in authors {
      let units=a.affiliation_list.map(u=>u.name).filter(has)
      let en-units=a.affiliation_list.map(u=>u.at("name_en",default:"")).filter(has)
      if units.len()>0{field([作者单位：],[#a.name　#units.join("；")])}
      if en-units.len()>0{field([Affiliation: ],en-units.join("; "),en:true)}
      if has(a.at("email",default:"")){field([电子邮箱：],a.email)}
    }
    field([作者简介：],get("author_info"))
    field([通信地址：],get("contact"))
    field([联系电话：],get("phone"))
    field([电子邮箱：],get("correspondence_en"))
    field([基金项目：],get("funding"))
  }
}
