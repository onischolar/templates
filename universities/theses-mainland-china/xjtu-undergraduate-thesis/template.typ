#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

// A bare appendix still needs a semantic title. Its visible label is already the numbering.
#let oni-bare-app-cn = [附录#metadata("oni-bare-appendix")]
#let oni-bare-app-en = [Appendix#metadata("oni-bare-appendix")]
#let oni-is-bare-app(body) = body == oni-bare-app-cn or body == oni-bare-app-en
#let oni-app-visible(body) = if oni-is-bare-app(body) { [] } else { body }
#let oni-app-outline(it) = if it.element.func() == heading and oni-is-bare-app(it.element.body) {
  show link: set text(fill: black)
  link(it.element.location(), it.indented(it.prefix(), [#text(" ")#box(width:1fr,it.fill) #text("\u{2060}")#it.page()]))
} else { it }
#let oni-app-label(it, gap: 0pt) = { context numbering(it.numbering, ..counter(heading).at(it.location())); if gap > 0pt { v(gap) } }
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let names = meta.authors.map(a => a.name)
  let m = (left: 26mm, right: 26mm, top: 30mm, bottom: 25mm)
  let value(k) = meta.at(k, default: "")
  let heading-anchor = <xjtu-current-heading>
  let lead = 8.4pt
  let active-label = <xjtu-live-start>
  let end-label = <xjtu-live-end>
  let begin = [#metadata(none)<xjtu-live-start>]
  let finish = [#metadata(none)<xjtu-live-end>]
  let live-on(sheet) = {
    let starts = query(active-label)
    let ends = query(end-label)
    starts.enumerate().any(((i, first)) => {
      let last = ends.at(i, default: first)
      first.location().page() <= sheet and sheet <= last.location().page()
    })
  }
  let field(label, k) = if value(k) != "" { block(width: 100%)[#label：#value(k)] }

  set document(title: meta.title, author: if meta.is_blind { () } else { names })
  set text(font: zh-serif, size: 12pt, lang: meta.lang_code, top-edge: 0.8em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: (amount: 2em, all: true), leading: lead, spacing: lead)
  let recto = if meta.is_blind {"odd"} else {"even"}
  let import-form(form) = {
    let asset = value(form + "_pdf")
    let count = meta.at(form + "_page_count", default: 1)
    if asset != "" { pagebreak(weak:true,to:recto); oni-embed-pdf-pages(asset, pages: range(1, int(count) + 1)) }
  }
  let inset-on-front = if meta.is_blind {0} else {1}
  let sheet-inner-page(n) = n - inset-on-front
  if not meta.is_blind {
    page(width:420mm,height:297mm,margin:0pt,header:none,footer:none,numbering:none,{
      set par(justify:false,first-line-indent:0pt,leading:8pt,spacing:8pt)
      grid(columns:(210mm,210mm),[],
        block(width:210mm,height:297mm,inset:(x:26mm,top:36mm,bottom:25mm),{
          align(center,image("cover-wordmark.png",alt:"西安交通大学校徽及中英文校名",width:90mm))
          v(3mm)
          align(center,text(font:zh-sans,weight:"bold",size:22pt)[本科毕业设计（论文）])
          v(33mm)
          align(center,text(font:zh-sans,weight:"bold",size:16pt,meta.title))
          v(1fr)
          let pairs=(
            ([学院（部、中心）：],value("school")),([专　业：],value("major")),
            ([班　级：],value("class_name")),([学生姓名：],names.join("、")),
            ([学　号：],value("student_id")),([指导教师：],value("supervisor")))
          align(center,block(width:122mm,grid(columns:(50mm,1fr),align:left+horizon,row-gutter:3.5mm,
            ..pairs.map(((tag,value))=>(align(right,text(size:16pt,weight:"bold",tag)),align(center,text(size:16pt,weight:"bold",value)))).flatten())))
          v(9mm)
          align(center,text(size:16pt,weight:"bold",value("date")))
        }))
    })
  }

  let folio(number) = context {
    if live-on(here().page()) {
      align(if calc.rem(sheet-inner-page(here().page()), 2) == 0 { left } else { right },
        text(font: latin-serif, size: 10.5pt, counter(page).display(number)))
    }
  }
  let header = context {
    let seen = query(selector(heading-anchor).before(here()))
    let current = query(heading-anchor).filter(h => h.location().page() == here().page())
    if live-on(here().page()) {
    let last = if current.len() > 0 { current.first().value } else if seen.len() > 0 { seen.last().value } else { [] }
    set par(first-line-indent: 0pt)
    align(center, text(size: 10.5pt, if calc.rem(sheet-inner-page(here().page()), 2) == 0 { [西安交通大学本科毕业设计（论文）] } else { last }))
    v(1.2pt)
    line(length: 100%, stroke: 0.5pt)
    v(1.1pt)
    line(length: 100%, stroke: 0.5pt)
    }
  }

  show heading: set par(first-line-indent: 0pt, justify: false, leading: 3pt)
  show heading.where(level: 1): set text(size: 16pt, weight: "regular")
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: 0pt, below: 28.8pt)
  show heading.where(level: 2): set text(size: 15pt)
  show heading.where(level: 2): set block(above: 14.4pt, below: 7.2pt)
  show heading.where(level: 3): set text(size: 14pt)
  show heading.where(level: 3): set block(above: 7.2pt, below: 0pt, inset: (left: 2em))
  show heading.where(level: 4): set text(size: 12pt)
  show heading.where(level: 4): set block(above: 4pt, below: 2pt, inset: (left: 2em))
  show outline.entry: set par(first-line-indent: 0pt, leading: lead, spacing: lead)
  show outline.entry: oni-app-outline
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 10.5pt)
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt)
  show figure.caption: set figure.caption(separator: h(1em))
  show table: set text(size: 10.5pt)
  show footnote.entry: set text(size: 10.5pt)
  show footnote.entry: set par(first-line-indent: 0pt)
  let marker(title) = [#metadata(title)<xjtu-current-heading>]
  let front-title(title, outlined: true, gap: 11.5pt) = {
    marker(title)
    show heading: set block(above: 0pt, below: gap)
    heading(numbering: none, outlined: outlined, title)
  }
  set page(paper: "a4", margin: m, numbering:"I", header: header, header-ascent: 8mm, footer: folio("I"), footer-descent: 6mm)
  counter(page).update(1)
  if "abstract" in slots {
    begin
    front-title([摘　要])
    set par(leading: 5.2pt, spacing: 5.2pt)
    slots.abstract
    if not meta.is_blind and value("abstract_funding") != "" {footnote(numbering: _=>[],text(size:10.5pt,value("abstract_funding")));counter(footnote).update(0)}
    if meta.keywords_list.len() > 0 {
      v(14.4pt)
      set par(first-line-indent: 0pt)
      [*关 键 词：*#meta.keywords_list.join("；")]
    }
    finish
  }
  if "abstract-en" in slots {
    pagebreak(weak: true, to: recto)
    begin
    set text(font: latin-serif, lang: "en")
    front-title([ABSTRACT], gap: 5.8pt)
    set par(first-line-indent: 0pt, leading: 5.2pt, spacing: 19.6pt)
    slots.at("abstract-en")
    if meta.keywords_en_list.len() > 0 { [*KEY WORDS:* #meta.keywords_en_list.join("; ")] }
    finish
  }
  if "symbols" in slots {
    pagebreak(weak:true,to:recto)
    begin
    front-title([主要符号表],outlined:false)
    slots.symbols
    finish
  }
  let elements = if slots.body.func() == [].func() { slots.body.children } else { (slots.body,) }
  if "abstract" in slots or "abstract-en" in slots or elements.any(n => n.func() == heading) {
    pagebreak(weak: true, to: recto)
    begin
    front-title([目　录], outlined: false, gap: 7.2pt)
    outline(title: none, depth: 3, indent: 1em)
    finish
  }
  pagebreak(weak: true, to: recto)
  set page(numbering:"1",footer: folio("1"))
  counter(page).update(1)
  counter(heading).update(0)

  let content(doc, appendix: false) = {
    set heading(numbering: (..ns) => {
      let values = ns.pos()
      if appendix and values.len() == 1 { [附录 #numbering("A", values.first())] }
      else { numbering(if appendix { "A.1" } else { "1.1" }, ..values) }
    })
    show heading.where(level:1): it => if appendix and oni-is-bare-app(it.body) { oni-app-label(it, gap: 20.4pt) } else { it }
    let pending = ()
    let chapter = 0
    let compose(items, ch) = {
      let seq(n) = if ch == 0 { str(n) } else { numbering(if appendix { "A-1" } else { "1-1" }, ch, n) }
      show figure.where(kind: image): set figure(supplement: [图], numbering: seq)
      show figure.where(kind: table): set figure(supplement: [表], numbering: seq)
      set math.equation(numbering: n => [(#seq(n))], supplement: [式])
      items.join()
    }
    for node in (if doc.func() == [].func() { doc.children } else { (doc,) }) {
      if node.func() == heading and node.at("depth", default: 1) == 1 and node.at("outlined", default: true) {
        let prefix=if appendix and chapter==0{pending}else{()}
        if not appendix or chapter>0{compose(pending, chapter)}
        pending = ()
        chapter += 1
        pagebreak(weak: true)

        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        let label = if appendix { [附录 #numbering("A", chapter)] } else { str(chapter) }
        marker([#label #h(1em) #oni-app-visible(node.body)])
        v(43.2pt)
        node
        pending=prefix
      } else { pending.push(node) }
    }
    compose(pending, chapter)
  }
  let section(title, doc) = {
    pagebreak(weak: true)
    marker(title)
    v(43.2pt)
    heading(numbering: none, title)
    doc
  }
  begin
  if not elements.any(n => n.func() == heading) { marker([]) }
  content(slots.body)
  if not meta.is_blind and "acknowledgements" in slots { section([致谢], slots.acknowledgements) }
  if slots.bibliography != none and slots.bibliography != [] {
    section([参考文献], render-bib(slots.bibliography, size: 10.5pt, leading: 5pt, entry-spacing: 5pt, hanging-indent: 1em))
  }
  if "appendix" in slots {
    counter(heading).update(0)
    let ap=slots.appendix
    let xs=if ap.func()==[].func(){ap.children}else{(ap,)}
    if xs.any(x=>x.func()==heading and x.at("depth",default:1)==1 and x.at("outlined",default:true)){content(ap,appendix:true)}
    else{content(heading(depth:1,oni-bare-app-cn)+ap,appendix:true)}
  }
  finish
  if not meta.is_blind {
    import-form("task")
    import-form("assessment")
    import-form("defense")
  }
}
