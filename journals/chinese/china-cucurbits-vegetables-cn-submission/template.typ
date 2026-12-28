#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  let val(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: [])
  let present(k) = slot(k) not in ([], none)
  let people = if meta.is_blind { () } else { meta.authors }
  let affiliations = people.map(a => a.affiliation_list).flatten()
  let units = affiliations.map(u => u.name).dedup()
  let translated(n) = affiliations.find(u => u.name == n and u.at("name_en", default: "") != "")
  let frame = (paper: "a4", margin: (x: 23mm, top: 30mm, bottom: 20mm), numbering: "1", header: none)
  set document(title: meta.title, author: people.map(a => a.name))
  set page(..frame, columns: 2)
  set columns(gutter: 14pt)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.25pt, spacing: 5.25pt, justify: true)
  let line(c, size: 9pt, font: zh-serif, where: left, weight: "regular", pitch: 13pt, gap: 2pt) = block(width: 100%, above: gap, below: gap, align(where, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: pitch - size, spacing: pitch - size, justify: where == left)
    c
  }))
  let names(en: false) = people.filter(a => not en or a.at("name_en", default: "") != "").map(a => [
    #if en { a.name_en } else { a.name }
    #if units.len() > 1 and a.affiliation_list.len() > 0 { super(a.affiliation_list.map(u => str(units.position(n => n == u.name) + 1)).dedup().join(",")) }
  ]).join(if en { [, ] } else { [，] })
  let orgs(en: false) = units.enumerate().filter(((i,n)) => not en or translated(n) != none).map(((i,n)) => [
    #if units.len() > 1 { [#(i+1). ] }#if en { translated(n).name_en } else { n }
  ]).join(if en { [; ] } else { [；] })
  let front = block(width: 100%, {
    line(meta.title, font: zh-sans, size: 21pt, pitch: 31.5pt, where: center, weight: "bold", gap: 8pt)
    if people.len() > 0 { line(names(), font: zh-fangsong, size: 14pt, pitch: 21pt, where: center) }
    if units.len() > 0 { line([（#orgs()）], where: center, pitch: 13pt) }
    if present("abstract") { line([#text(font: zh-sans, weight: "bold")[摘　要：]#slot("abstract")], pitch: 13pt) }
    if meta.keywords_list.len() > 0 { line([#text(font: zh-sans, weight: "bold")[关键词：]#meta.keywords_list.join("；")]) }
    if val("classification") != "" or val("document_code") != "" or val("article_number") != "" {
      line([#if val("classification") != "" { [#strong[中图分类号：]#val("classification")　] }#if val("document_code") != "" { [#strong[文献标志码：]#val("document_code")　] }#if val("article_number") != "" { [#strong[文章编号：]#val("article_number")] }])
    }
    if val("title_en") != "" { line(val("title_en"), size: 14pt, font: latin-serif, pitch: 20pt, weight: "bold", gap: 8pt) }
    if people.any(a => a.at("name_en", default: "") != "") { line(names(en: true), font: latin-serif, size: 10.5pt, pitch: 15pt) }
    if units.any(n => translated(n) != none) { line([(#orgs(en: true))], font: latin-serif, pitch: 13pt) }
    if present("abstract-en") { line([#strong[Abstract: ]#slot("abstract-en")], font: latin-serif, pitch: 13pt) }
    if meta.keywords_en_list.len() > 0 { line([#strong[Key words: ]#meta.keywords_en_list.join("; ")], font: latin-serif) }
  })
  let notes = if not meta.is_blind {
    block(width: 100%, {
      for (k, lab) in (("received_date", "收稿日期："), ("funding", "基金项目："), ("author_bio", "作者简介："), ("corresponding_bio", "通信作者：")) {
        if val(k) != "" { line([#strong(lab)#val(k)], size: 8pt, pitch: 13.2pt, gap: 0pt) }
      }
    })
  } else { [] }
  let has-notes = not meta.is_blind and ("received_date", "funding", "author_bio", "corresponding_bio").any(k => val(k) != "")
  context {
    let body-width = 164mm
    if measure(front, width: body-width).height + measure(notes, width: body-width).height > 605pt {
      set page(..frame, columns: 1)
      front
      if has-notes { notes }
    } else {
      place(top, scope: "parent", float: true, clearance: 15pt, front)
      if has-notes { place(bottom, scope: "parent", float: true, clearance: 8pt, notes) }
    }
  }
  set heading(numbering: "1.1")
  show heading: set text(font: zh-sans, size: 10.5pt, weight: "bold")
  show heading.where(level: 3): set text(font: zh-serif, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 5.25pt)
  show heading: set block(above: 5.25pt, below: 5.25pt, sticky: true)
  set figure(gap: 5.25pt, numbering: "1")
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: h(0.6em))
  show figure.caption: set text(size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  show figure.caption: set block(width: 100%, sticky: true)
  show figure: set block(above: 5.25pt, below: 5.25pt)
  show table: set text(size: 9pt)
  set table(align: left + top, inset: (x: 3pt, y: 3pt))
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 4pt)
  set math.equation(numbering: "(1)", supplement: [式])
  slot("body")
  if present("appendix") { {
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
    } }
  if not meta.is_blind and present("acknowledgements") { heading(numbering: none)[致谢]; slot("acknowledgements") }
  if present("bibliography") or present("bib_manual") {
    block(sticky: true, text(font: zh-sans, size: 9pt, weight: "bold")[参考文献：])
    if present("bibliography") { render-bib(slot("bibliography"), size: 8pt, leading: 4.5pt, entry-spacing: 4.5pt) }
    else {
      set text(size: 8pt)
      set par(first-line-indent: 0pt, leading: 4.5pt, spacing: 4.5pt)
      slot("bib_manual")
    }
  }
}
