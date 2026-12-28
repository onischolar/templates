#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:)) = {
  set footnote(numbering: page-footnotes("①"))
  let other-style=meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6.csl")
  show: oni-academic-defaults
  let val(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: [])
  let has(k) = part(k) not in (none, [])
  let people = if meta.is_blind { () } else { meta.authors }
  let body-size = 10.5pt
  let pitch = 16.5pt
  let lead = pitch - body-size
  let content-width = 41 * body-size
  let content-height = 40 * pitch
  let margin-x = (210mm - content-width) / 2
  let margin-y = (297mm - content-height) / 2
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (x: margin-x, y: margin-y), numbering: "1")
  set text(font: zh-serif, size: body-size, lang: "zh", top-edge: body-size, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead, justify: true)
  let c-title(c, size: 16pt, font: zh-serif, weight: "bold") = block(width: 100%, above: 8pt, below: 8pt, sticky: true, align(center, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 6pt, justify: false)
    c
  }))
  let front(c, font: zh-serif) = block(width: 100%, above: lead, below: lead, {
    set text(font: font, size: body-size)
    set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: true)
    c
  })
  
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), indent: 0pt, gap: 3pt, clearance: 8pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt, top-edge: 9pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt, justify: true)
  let targets = slots.at("bib_entries", default: ()).filter(e => e.at("target", default: none) != none).map(e => label(e.target))
  show link: l => if not other-style and (l.dest in targets) { l.body } else { l }
  c-title(meta.title)
  if has("abstract") { front([#strong[摘　要：]#part("abstract")]) }
  if meta.keywords_list.len() > 0 { front([#strong[关键词：]#meta.keywords_list.join("　")]) }
  if val("title_en") != "" { c-title(val("title_en"), font: latin-serif, size: 12pt) }
  if has("abstract-en") { front([#strong[Abstract: ]#part("abstract-en")], font: latin-serif) }
  if meta.keywords_en_list.len() > 0 { front([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], font: latin-serif) }
  set heading(numbering: (..args) => {
    let ns = args.pos()
    let n = ns.last()
    if ns.len() == 1 { [#numbering("一", n)、] }
    else if ns.len() == 2 { [（#numbering("一", n)）] }
    else if ns.len() == 3 { numbering("1.", n) }
    else { [(#n)] }
  })
  show heading: set text(font: zh-serif, size: body-size, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 1): set align(center)
  show heading: set par(first-line-indent: 0pt, leading: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  set figure(numbering: "1", gap: 6pt)
  show figure.caption: set text(size: 9pt)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set table(align: left + top)
  show table: set text(size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4.5pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
  part("body")
  if has("appendix") { {
      let ap-content=part("appendix")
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
    } }
  let manual=slots.at("bib_manual",default:none)
  let bibliography=slots.at("bibliography",default:none)
  let show-bib=bibliography not in (none,[],[ ]) and (manual not in (none,[],[ ]) or other-style)
  if show-bib {parbreak();bibliography}
  if not meta.is_blind {
    if has("acknowledgements") { front([#strong[致谢：]#part("acknowledgements")]) }
    if people.len() > 0 or val("author_bio") != "" or val("funding") != "" or val("contact") != "" {
      block(width: 100%, above: 12pt, {
        set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
        [#strong[作者信息：]]
        if people.len() > 0 {
          for a in people {
            parbreak()
            a.name
            if a.affiliation_list.len() > 0 { [，#a.affiliation_list.map(u => u.name).dedup().join("；")] }
            if a.at("email", default: "") != "" { [，#a.email] }
          }
        }
        if val("author_bio") != "" { parbreak(); val("author_bio") }
        if val("contact") != "" { parbreak(); val("contact") }
        if val("funding") != "" { parbreak(); [#strong[基金项目：]#val("funding")] }
      })
    }
  }
}
