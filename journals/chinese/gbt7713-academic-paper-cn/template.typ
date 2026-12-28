#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  let val(k) = meta.at(k, default: "")
  let lead = 5.2pt
  let authors = if meta.is_blind { () } else { meta.authors }
  let blocks(a)=a.at("affiliation_list",default:())
  let author-units(a)=blocks(a).map(u=>u.name).filter(u=>u!="").dedup()
  let units=authors.map(author-units).flatten().dedup()
  let named(key, label) = {
    let v = val(key)
    if not meta.is_blind and v != "" {
      block(above: 4pt, text(size: 9pt)[#label#v])
    }
  }
  let summary(label, body, face: zh-serif) = block(above: 6pt, {
    set par(leading: 4pt, spacing: 4pt, first-line-indent: 0pt)
    set text(font: face, size: 9pt)
    [#text(font: zh-sans, weight: "bold", label)#body]
  })
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 24mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 10.5pt, lang: meta.lang_code, top-edge: .9em, bottom-edge: 0pt)
  set par(leading: lead, spacing: lead, first-line-indent: (amount: 2em, all: true), justify: true)
  {
    set par(leading: 5pt, spacing: 5pt, first-line-indent: 0pt)
    align(center, {
      block(sticky: true, below: 8pt, text(font: zh-sans, size: 18pt, weight: "bold", meta.title))
      if authors.len() > 0 {
        let names = authors.map(a => {
          let ns=author-units(a).map(u=>str(units.position(x=>x==u)+1))
          [#a.name#if units.len()>1 and ns.len()>0{super(ns.join(","))}]
        })
        block(below: 4pt, text(font: zh-kai, size: 12pt, names.join([、])))
      }
      if units.len() == 1 { block(text(size: 9pt)[（#units.first()）]) }
      if units.len() > 1 {
        block(text(size: 9pt, units.enumerate().map(((i, u)) => [#(i + 1). #u]).join([；])))
      }
    })
    if "abstract" in slots { summary([摘要：], slots.abstract, face: zh-fangsong) }
    if meta.keywords_list.len() > 0 { summary([关键词：], meta.keywords_list.join("；"), face: zh-fangsong) }
    if val("classification") != "" { summary([分类号：], val("classification")) }
    named("funding", [基金项目：])
    named("correspondence", [通信作者：])
    if val("title_en") != "" {
      align(center, block(above: 12pt, text(font: zh-sans, size: 14pt, weight: "bold", val("title_en"))))
    }
    if not meta.is_blind{
      if val("author_line_en")!=""{align(center,block(text(size:10.5pt,val("author_line_en"))))}
      else{
        let en-authors=authors.filter(a=>a.at("name_en",default:"")!="").map(a=>{
          let ns=author-units(a).map(u=>str(units.position(x=>x==u)+1))
          [#a.name_en#if units.len()>1 and ns.len()>0{super(ns.join(","))}]
        })
        if en-authors.len()>0{align(center,block(text(size:10.5pt,en-authors.join([, ]))))}
      }
    }
    if not meta.is_blind {
      let translated=units.enumerate().map(((i,u))=>{
        let name=authors.map(blocks).flatten().filter(x=>x.name==u).map(x=>x.at("name_en",default:"")).find(x=>x!="")
        if name!=none{[#if units.len()>1{str(i+1)+". "}#name]}
      }).filter(x=>x!=none)
      if val("affiliation_line_en")!=""{align(center,block(text(size:9pt,val("affiliation_line_en"))))}
      else if translated.len()>0{align(center,block(text(size:9pt,translated.join([; ]))))}
    }
    if "abstract-en" in slots { summary([Abstract: ], slots.at("abstract-en")) }
    if val("keywords_en") != "" { summary([Keywords: ], val("keywords_en")) }
  }

  set heading(numbering: "1.1")
  show heading: set text(font: zh-sans, size: 10.5pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading: set block(above: 10pt, below: 5pt)
  show heading.where(level: 1): set text(size: 12pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-sans, size: 9pt, weight: "bold")
  show figure.caption: set par(leading: 4pt, spacing: 4pt, first-line-indent: 0pt)
  show figure.caption: set align(center)
  show table: set text(size: 9pt)
  show table: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  show footnote.entry: set text(size: 9pt)
  if "introduction" in slots {
    let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if intro-titled{for item in intro-nodes{
        if item.func()==heading and item.depth==1{{
          set heading(numbering:none)
          show heading:it=>[0 #it.body]
          item
        }}else{item}
      }}else{heading(numbering:none)[0　引言];intro-content}
    counter(heading).update(0)
  }
  slots.body
  if not meta.is_blind and "acknowledgements" in slots {
    heading(numbering: none)[致谢]
    text(font: zh-kai, slots.acknowledgements)
  }
  if slots.bibliography not in (none, []) {
    heading(numbering: none)[参考文献]
    render-bib(slots.bibliography, size: 9pt, leading: 4pt, entry-spacing: 4pt, hanging-indent: 16pt)
  }
  if "appendix" in slots { render-appendix(slots.appendix) }
}
