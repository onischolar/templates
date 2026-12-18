#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let doctor = meta.at("doctoral", default: false) == true
  let degree = if doctor {"博士"} else {"硕士"}
  let university = "北京大学"
  let thesis = university + degree + "学位论文"
  let en-title = meta.at("title_en", default: "")
  let degree-type = meta.at("degree_type", default: "")
  let school = meta.at("school", default: "")
  let major = meta.at("discipline", default: "")
  let second-major = meta.at("secondary_discipline", default: "")
  let direction = meta.at("research_direction", default: "")
  let id = meta.at("student_id", default: "")
  let review-no = meta.at("review_number", default: "")
  let advisor = meta.at("supervisor", default: "")
  let advisor-en = meta.at("supervisor_en", default: "")
  let authors = if meta.is_blind {()} else {meta.authors}
  let names = authors.map(a => a.name)
  let names-en = authors.map(a=>a.at("name_en",default:"")).filter(x=>x!="")
  let deposit = meta.at("deposit_date", default: "")
  let margins = (x: 2.6cm, top: 3cm, bottom: 2.5cm)
  let field(label, value) = if value != "" {
    block(width: 100%)[#label：#value]
  }
  let check(marked) = box(width: 9pt, height: 9pt, baseline: 12%, stroke: 0.65pt)[
    #if marked {
      place(top + left, line(start: (1.2pt, 4.6pt), end: (3.6pt, 7pt), stroke: 0.75pt))
      place(top + left, line(start: (3.6pt, 7pt), end: (8pt, 1.6pt), stroke: 0.75pt))
    }
  ]
  let degree-mark = if degree-type != "" [
    #check(degree-type == "学术学位") 学术学位　#check(degree-type == "专业学位") 专业学位
  ] else { [] }

  set document(title: meta.title, author: names)
  set text(font: latin-serif+zh-serif, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 8pt, spacing: 8pt, first-line-indent: (amount: 2em, all: true))

  let cover = meta.at("cover_pdf", default: "")
  let blind-cover=meta.at("blind_cover_pdf",default:"")
  if meta.is_blind and blind-cover!=""{oni-embed-pdf-pages(blind-cover)}
  else if not meta.is_blind and cover != "" {
    oni-embed-pdf-pages(cover, pages: (1,2))
  } else {
    page(paper: "a4", margin: margins, header: none, footer: none)[
      #set par(first-line-indent: 0pt, justify: false)
      #if meta.is_blind {
        align(center)[#v(21pt)#text(font: zh-sans, size: 36pt, thesis)#v(15pt)#text(size: 18pt)[（匿名评阅论文封面）]]
        v(36pt)
        text(size: 16pt)[
          #field("中文题目", meta.title)
          #field("英文题目", en-title)
          #v(24pt)
          #field("一级学科", major)
          #field("二级学科", second-major)
          #field("论文编号", review-no)
        ]
      } else {
        align(center)[
          #image("wordmark.png", width: 8.4cm)
          #v(20pt)
          #text(font: zh-sans, size: 36pt)[#degree#[]研究生学位论文]
          #v(32pt)
          #text(font: zh-sans, size: 22pt)[题目：]#text(font: zh-sans, size: 26pt, meta.title)
        ]
        v(0.7fr)
        align(center, block(width: 82%, text(font: zh-kai, size: 15pt)[
          #field("姓　　名", names.join("、"))
          #field("学　　号", id)
          #field("院　　系", school)
          #field("专　　业", major)
          #field("研究方向", direction)
          #field("导师姓名", advisor)
        ]))
      }
      #v(1fr)
      #align(center)[
        #text(size: 16pt, degree-mark)
        #if not meta.is_blind and deposit != "" { v(24pt); text(size: 16pt, deposit) }
      ]
      #v(0.45fr)
    ]
  }

  if not meta.is_blind and cover == "" {
    page(paper: "a4", margin: margins, header: none, footer: none)[
      #align(center, text(font: zh-sans, size: 16pt)[版权声明])
      #v(18pt)
      任何收存和保管本论文各种版本的单位和个人，未经本论文作者同意，不得将本论文转借他人，亦不得随意复制、抄录、拍照或以任何方式传播。否则，引起有碍作者著作权之问题，将可能承担法律责任。
    ]
  }

  let running-head(fixed:none)=context{
    if calc.even(counter(page).get().first()){
      align(center,text(font:latin-serif+zh-serif,size:10.5pt,thesis))
    }
  }
  let footer(num) = context {
    align(center, text(font: latin-serif, size: 10.5pt,
      numbering(num, counter(page).get().first())))
  }
  show heading: set text(font: latin-sans+zh-sans, weight: "regular")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): set text(size: 16pt,weight:"bold")
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: 24pt, below: 18pt)
  show heading.where(level: 2): set text(size: 14pt,weight:"bold")
  show heading.where(level: 2): set block(above: 24pt, below: 6pt)
  show heading.where(level: 3): set text(size: 13pt,weight:"bold")
  show heading.where(level: 3): set block(above: 12pt, below: 6pt)
  show heading.where(level: 4): set text(size: 12pt)
  show heading.where(level: 4): set block(above: 12pt, below: 6pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: zh-serif, size: 11pt)
  show figure.caption: set align(center)
  show figure.caption: set figure.caption(separator: h(1em))
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 0.25em)
  show figure.caption.where(position: bottom): set block(above: 6pt, below: 12pt)
  show figure.caption.where(position: top): set block(above: 12pt, below: 6pt)
  show table: set text(size: 11pt)
  set table(inset: (x: 0.35em, y: 3pt))
  set footnote(numbering: n => context {
    let notes = query(footnote)
    if n > 0 and n <= notes.len() {
      let page = notes.at(n - 1).location().page()
      numbering("①", notes.slice(0, n).filter(f => f.location().page() == page).len())
    } else { numbering("①", n) }
  })
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 0.2em, justify: true)

  set page(paper: "a4", margin: margins, header-ascent: 0.55cm,
    footer-descent: 0.75cm, header: running-head(), footer: footer("I"))
  counter(page).update(1)
  let front(title,entry:true) = heading(numbering: none, outlined: entry, title)
  if "abstract" in slots {
    set page(header: running-head(fixed: [摘要]))
    front([摘要])
    slots.abstract
    if meta.keywords_list.len() > 0 { parbreak(); v(10pt); [*关键词：*#meta.keywords_list.join("，")] }
    pagebreak(weak: true)
  }
  if "abstract-en" in slots {
    set page(header: running-head(fixed: [ABSTRACT]))
    show heading: set block(above: 8pt, below: 6pt)
    show heading: set text(font: latin-sans, size: 12pt)
    set text(font: latin-serif, lang: "en")
    if en-title != "" { align(center, block(above: 24pt, below: 18pt, text(font: latin-sans, size: 16pt, en-title))) }
    if not meta.is_blind {
      align(center)[
        #if names-en.len() > 0 { names-en.join(", "); if major != "" [ (#major)]; parbreak() }
        #if advisor-en != "" {if doctor{[Supervised by #advisor-en]}else{[Directed by #advisor-en]}}
      ]
    }
    front([ABSTRACT])
    slots.at("abstract-en")
    if meta.keywords_en_list.len() > 0 { parbreak(); v(10pt); [*KEY WORDS:* #meta.keywords_en_list.join(", ")] }
    pagebreak(weak: true)
  }

  set page(header: running-head(fixed: [目录]))
  front([目录],entry:false)
  context{
    let main=query(<pku-main>).first().location().page()
    for x in query(heading).filter(h=>h.outlined and h.level<=3){
      let l=x.location()
      let n=counter(page).at(l).first()
      let face=if x.level==1{latin-sans+zh-sans}else{latin-serif+zh-serif}
      let tag=if x.numbering==none{[]}else{numbering(x.numbering,..counter(heading).at(l))}
      let t=[#if tag!=[]{[#tag#h(.55em)]}#x.body]
      block(width:100%,below:7pt,link(l,[
        #h((x.level - 1)*12pt)#text(t,font:face,size:12pt)
        #h(.4em)#box(width:1fr,repeat[.])#h(.4em)
        #text(numbering(if l.page() < main{"I"}else{"1"},n),font:latin-serif)
      ]))
    }
  }
  if "symbols" in slots {
    pagebreak(weak: true)
    set page(header: running-head(fixed: [主要符号对照表]))
    front([主要符号对照表])
    slots.symbols
  }
  pagebreak(weak: true)
  set page(header: running-head(), footer: footer("1"))
  counter(page).update(1)
  [#metadata(none)<pku-main>]
  counter(heading).update(0)

  // Apply the PKU decimal separator and Chinese chapter names to each chapter.
  let chapters(doc, appendix: false) = {
    let hs(..args) = {
      let ns = args.pos()
      if ns.len() == 1 {
        if appendix { [附录 #numbering("A", ns.first())] }
        else { [第#numbering("一", ns.first())章　] }
      } else { numbering(if appendix { "A.1" } else { "1.1" }, ..ns) }
    }
    set heading(numbering: hs)
    let pending = ()
    let chapter-no = 0
    let emit(nodes, ch) = {
      let fmt(n) = if ch == 0 { str(n) } else { numbering(if appendix { "A.1" } else { "1.1" }, ch, n) }
      show figure.where(kind: image): set figure(supplement: [图], numbering: fmt)
      show figure.where(kind: table): set figure(supplement: [表], numbering: fmt)
      set math.equation(numbering: n => [(#fmt(n))], supplement: [式])
      nodes.join()
    }
    for item in (if doc.func() == [].func() { doc.children } else { (doc,) }) {
      if item.func() == heading and item.at("depth", default: 1) == 1 and item.at("outlined", default: true) {
        emit(pending, chapter-no)
        pending = ()
        pagebreak(weak: true)
        chapter-no += 1
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        item
      } else { pending.push(item) }
    }
    emit(pending, chapter-no)
  }
  chapters(slots.body)
  let section(title, content) = {
    pagebreak(weak: true)
    heading(numbering: none, title)
    content
  }
  if slots.bib_entries.len()>0{
    section([参考文献],{
      set text(size:10.5pt)
      set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
      for e in slots.bib_entries{
        block(width:100%,breakable:true,below:5.5pt,{
          if e.target!=none{[#metadata(none)#label(e.target)]}
          if e.label==none{e.body}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,e.body)}
        })
      }
    })
  }
  if "appendix" in slots {
    counter(heading).update(0)
    chapters(slots.appendix, appendix: true)
  }
  if not meta.is_blind {
    if "acknowledgements" in slots { section([致谢], slots.acknowledgements) }
  }
}
