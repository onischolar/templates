#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    let caption = block(width: 100%, sticky: p.above, above: if p.above {0pt} else {5pt}, below: if p.above {5pt} else {0pt}, {
      set text(font: zh-serif, size: 10.5pt, weight: "bold", top-edge: 10.5pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 5.5pt, justify: false)
      align(center, p.captions)
    })
    let note = if p.note != none {
      block(width: 100%, above: 4pt, below: 4pt, {
        set text(font: zh-fangsong, size: 10pt)
        set par(first-line-indent: 0pt, leading: 5pt, justify: false)
        align(left, p.note)
      })
    }
    if p.above { p.words; caption; align(center, p.body); note } else { align(center, p.body); caption; note }
    p.footnotes
  })
  let has(v) = v not in (none, "", [], [ ], ())
  let f(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let authors = if meta.is_blind {()} else {meta.authors}
  let units = authors.map(a => a.affiliation_list).flatten()
  let cn-units = units.map(u => u.name).filter(has).dedup()
  let en-units = units.map(u => u.at("name_en", default: "")).filter(has).dedup()
  let cn-names = authors.map(a => a.name).filter(has).join("　")
  let en-names = authors.map(a => a.at("name_en", default: "")).filter(has).join(", ")
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (left: 90pt, right: 90pt, top: 76pt, bottom: 76pt), numbering: "1", number-align: center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 10.5pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.25pt, spacing: 5.25pt, justify: true)
  set footnote(numbering: "①")
  set footnote.entry(separator: line(length: 36%, stroke: .5pt), clearance: 9pt, gap: 4pt, indent: 0pt)
  show footnote.entry: set text(font: zh-fangsong, size: 10.5pt, top-edge: 10.5pt, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5.5pt, spacing: 5.5pt, justify: true)
  show footnote.entry: it => { show super: sub => sub.body; it }
  let blockrow(c, face: zh-serif, fs: 10.5pt, pitch: 15.75pt, where: left, top: 0pt, bottom: 0pt, inside: 0pt, wt: "regular", sticky: false) = if has(c) {
    block(width: 100%, above: top, below: bottom, inset: (x: inside), sticky: sticky, {
      set text(font: face, size: fs, weight: wt, top-edge: fs, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: pitch - fs, spacing: pitch - fs, justify: where == left)
      align(where, c)
    })
  }
  let info = ()
  if not meta.is_blind {
    if has(f("funding")) { info.push([#strong[基金项目：]#f("funding")]) }
    if has(f("author_bio")) { info.push([#strong[作者简介：]#f("author_bio")]) }
    let contact=(f("correspondence"),f("contact"),authors.map(a=>a.at("email",default:"")).filter(has).dedup().join("；")).filter(has).join("；")
    if has(contact){info.push([#strong[联系信息：]#contact])}
  }
  let separate=not meta.is_blind and f("author_sheet")!="inline" and (authors.len()>0 or info.len()>0)
  let front(title-note:none,identities:true)={
    blockrow([#meta.title#title-note],face:zh-sans,fs:18pt,pitch:26pt,where:center,top:12pt,bottom:15pt,sticky:true)
    if identities{
      blockrow(cn-names,face:zh-serif,fs:12pt,pitch:18pt,where:center,bottom:5pt)
      if cn-units.len()>0{blockrow([（#cn-units.join("；")）],fs:10.5pt,pitch:15.75pt,where:center,bottom:8pt)}
    }
    if has(s("abstract")){blockrow([#strong[［摘　要］]#s("abstract")],fs:10.5pt,pitch:15.75pt,inside:14pt)}
    if meta.keywords_list.len()>0{blockrow([#strong[［关键词］]#meta.keywords_list.join("　")],fs:10.5pt,pitch:15.75pt,inside:14pt,top:3pt)}
    if has(f("clc")) or has(f("document_code")){
      blockrow([#if has(f("clc")){[#strong[［中图分类号］]#f("clc")　]}#if has(f("document_code")){[#strong[［文献标识码］]#f("document_code")]}],fs:10.5pt,pitch:15.75pt,inside:14pt)
    }
  }
  if separate{
    front()
    if has(en-names) { blockrow(en-names, face: latin-serif, fs: 11pt, pitch: 16pt, where: center, top:5pt) }
    if en-units.len() > 0 { blockrow(en-units.join("; "), face: latin-serif, fs: 10pt, pitch: 16pt, where: center) }
    for n in info{blockrow(n,top:5pt)}
    pagebreak(weak:true)
    front(identities:false)
  }else{
    let author-note=if info.len()>0{
      footnote(numbering:_=>[],{
        set text(font:zh-serif,size:9pt)
        for n in info{n;parbreak()}
      })
    }
    front(title-note:author-note)
    if info.len()>0{counter(footnote).update(0)}
  }
  v(16pt, weak: true)
  let hnum(..args) = {
    let n = args.pos()
    if n.len() == 1 { numbering("一、", n.last()) }
    else if n.len() == 2 { numbering("1.", n.last()) }
    else if n.len() == 3 { numbering("（1）", n.last()) }
    else if n.len() == 4 { numbering("1)", n.last()) }
    else { numbering("1.1", ..n) }
  }
  set heading(numbering: hnum, supplement: [节])
  show heading: set text(font: zh-serif, size: 10.5pt, weight: "bold", top-edge: 10.5pt, bottom-edge: 0pt)
  show heading: set par(first-line-indent: 0pt, leading: 5.25pt, justify: false)
  show heading: set block(sticky: true, above: 5.25pt, below: 5.25pt)
  show heading.where(level: 2): it => pad(left: 21pt, it)
  show heading.where(level: 3): it => pad(left: 21pt, it)
  show heading.where(level: 1): set text(font: zh-strong, size: 12pt, top-edge: 12pt, weight: "bold")
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: 6pt, below: 6pt, sticky: true)
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.5em))
  show figure: set block(above: 9pt, below: 9pt)
  set table(align: left + top)
  show table.cell: set text(font: zh-serif, size: 10.5pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 5.5pt, justify: false)
  set math.equation(numbering: "(1)", number-align:end)

  let note-count=counter("ideological-education-endnote")
  let note-label(n)=label("ideological-education-endnote-"+str(n))
  let marker(n)=numbering("①",n)
  let note-render(f)={
    note-count.step()
    context{
      let n=note-count.get().first()
      super(link(note-label(n),marker(n)))
      [#metadata((number:n,body:f.body)) <ideological-education-endnote-data>]
    }
  }
  let has-note(c)={
    if c.func()==footnote{true}
    else if c.has("children"){c.children.any(has-note)}
    else if c.has("body"){has-note(c.body)}
    else{false}
  }
  let endnoted(c)={
    if c.func()==footnote{note-render(c)}
    else if c.func()==[].func(){c.children.map(endnoted).join()}
    else if not has-note(c){c}
    else if c.func()==par{par(endnoted(c.body))}
    else if c.func()==strong{strong(endnoted(c.body))}
    else if c.func()==emph{emph(endnoted(c.body))}
    else if c.func()==link{link(c.dest,endnoted(c.body))}
    else if c.func()==quote{quote(block:c.block,endnoted(c.body))}
    else if c.func()==list{list(..c.children.map(endnoted),tight:c.tight)}
    else if c.func()==enum{enum(..c.children.map(endnoted),tight:c.tight)}
    else if c.func()==list.item{list.item(endnoted(c.body))}
    else if c.func()==enum.item{
      if c.at("number",default:none)==none{enum.item(endnoted(c.body))}
      else{enum.item(c.number,endnoted(c.body))}
    }else{c}
  }
  {
    show footnote:note-render
    show table.cell:c=>if has-note(c.body){endnoted(c.body)}else{c}
    if has(s("body")){endnoted(s("body"))}
    let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
      counter(heading).update(0)
      set heading(supplement: lab, numbering: (..args) => {
        let ns = args.pos()
        if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
        else { numbering("A.1", ..ns) }
      })
      show heading.where(level: 1): h => if heading-style == none { h } else { context {
        let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
        heading-style(if n == [] { h.body } else { [#n #h.body] })
      }}
      let nodes = doc.fields().at("children", default: (doc,))
      let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
      let part(content, letter) = {
        for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
        counter(math.equation).update(0)
        let num(n) = letter + str(n)
        show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
        show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
        flow(content)
      }
      if cuts.len() == 0 {
        heading(numbering: none)[#lab A]
        counter(heading).update((1,))
        part(doc, "A")
      } else {
        for (i, start) in cuts.enumerate() {
          let stop = cuts.at(i + 1, default: nodes.len())
          nodes.at(start)
          let prefix = if i == 0 { nodes.slice(0, start) } else { () }
          part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
        }
      }
    }
    if has(s("appendix")){
      render-appendix(s("appendix"),flow:endnoted)
    }
    if not meta.is_blind and has(s("acknowledgements")){blockrow([#strong[致谢：]#endnoted(s("acknowledgements"))],fs:10.5pt)}
  }
  if has(f("title_en")) {
    blockrow(f("title_en"), face: latin-serif, fs: 14pt, pitch: 20pt, where: center, top: 12pt, bottom: 6pt, wt: "bold", sticky: true)
  }
  if not separate and has(en-names) { blockrow(en-names, face: latin-serif, fs: 11pt, pitch: 16pt, where: center, sticky:en-units.len()>0 or has(s("abstract-en"))) }
  if not separate and en-units.len() > 0 { blockrow(en-units.join("; "), face: latin-serif, fs: 10pt, pitch: 16pt, where: center, sticky:has(s("abstract-en"))) }
  if has(s("abstract-en")) { blockrow([#strong[Abstract: ]#s("abstract-en")], face: latin-serif, fs: 11pt, pitch: 17pt, top: 15pt) }
  if meta.keywords_en_list.len() > 0 { blockrow([#strong[Key words: ]#meta.keywords_en_list.join("; ")], face: latin-serif, fs: 11pt, pitch: 17pt) }
  context {
    let notes=query(<ideological-education-endnote-data>)
    if notes.len()>0{
      blockrow([注释：],face:zh-strong,wt:"bold",fs:10.5pt,top:8pt,bottom:5.25pt,sticky:true)
      set text(font:zh-serif,size:10.5pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:5.25pt,spacing:5.25pt)
      for note in notes{
        let n=note.value.number
        [#metadata(none)#note-label(n)#link(note.location(),marker(n)) #note.value.body]
        parbreak()
      }
    }
  }
  let manual = s("bib_manual")
  if has(manual) or has(s("bibliography")) {
    blockrow([参考文献：], face: zh-strong, fs: 11pt, pitch: 16pt, where: left, top: 20pt, bottom: 12pt, wt: "bold", sticky: true)
    set text(font: zh-fangsong, size: 10pt, top-edge: 10pt, bottom-edge: 0pt)
    render-bib(s("bibliography"), size: 10pt, leading: 6pt, hanging-indent: 0pt)
  }

}
