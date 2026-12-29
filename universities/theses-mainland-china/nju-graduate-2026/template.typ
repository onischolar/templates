#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let names = meta.authors.map(a => a.name)
  let id = meta.at("student_id", default: "")
  let title-en = meta.at("title_en", default: "")
  let supervisor = meta.at("supervisor", default: "")
  let school = meta.at("school", default: "")
  let major = meta.at("discipline", default: "")
  let grade = meta.at("cohort", default: "")
  let level = meta.at("degree_level", default: "")
  let margins = (top: 2.5cm, left: 2.5cm, bottom: 2cm, right: 2cm)
  let field(label, value, sep: "：") = if value != "" { block(width: 100%)[#label#sep#value] }
  let section(title, body, listed: true) = {
    pagebreak(weak: true)
    heading(numbering: none, outlined: listed, title)
    body
  }

  set document(title: meta.title, author: names)
  set text(font: zh-serif, size: 12pt, lang: meta.lang_code, top-edge: 0.8em, bottom-edge: 0pt)
  set par(justify: true, leading: 8.4pt, spacing: 8.4pt, first-line-indent: (amount: 2em, all: true))

  let cover-pdf = meta.at("cover_pdf", default: "")
  if not meta.is_blind and cover-pdf != "" {
    oni-embed-pdf-pages(cover-pdf, pages: range(1,calc.max(1,calc.floor(meta.at("cover_pages", default: 1)))+1))
  } else {
    page(paper: "a4", margin: margins, header: none, footer: none)[
      #set par(first-line-indent: 0pt, justify: false, leading: 0.4em, spacing: 10pt)
      #align(right, block(width: 41%, [
        学校代码：10284
        #parbreak()
        #field("分类号", meta.at("classification", default: ""))
        #field("密级", meta.at("secrecy", default: ""))
        #field("UDC", meta.at("udc", default: ""))
        #if not meta.is_blind { field("学号", id) }
      ]))
      #v(10pt)
      #align(center)[
        #image("wordmark.png",alt:"南京大学校徽及校名", width: 3.8cm)
        #v(14pt)
        #text(font: zh-sans, size: 30pt, weight: "bold")[#level#[]学位论文]
        #v(0.65fr)
        #block(width: 88%, align(left, text(size: 16pt)[
          #field("论文题目", meta.title)
          #if not meta.is_blind { field("作者姓名", names.join("、")) }
          #field(if meta.at("degree_track", default: "") == "专业学位" { "专业学位类别（领域）" } else { "专业名称" }, major)
          #field("研究方向", meta.at("research_direction", default: ""))
          #if not meta.is_blind { field("导师姓名", supervisor) }
        ]))
        #v(1fr)
        #if meta.at("deposit_date", default: "") != "" { text(size: 15pt, meta.deposit_date) }
      ]
    ]
  }

  show heading: set text(font: zh-sans, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(above: 24pt, below: 18pt)
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 2): set block(above: 24pt, below: 6pt)
  show heading.where(level: 3): set text(size: 14pt)
  show heading.where(level: 3): set block(above: 12pt, below: 6pt)
  show heading.where(level: 4): set text(font: zh-serif, size: 12pt, weight: "regular")
  show heading.where(level: 4): set block(above: 6pt, below: 6pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: zh-serif, size: 12pt)
  show figure.caption: set align(center)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 0.3em)
  show figure.caption: set figure.caption(separator: h(1em))
  show figure.caption: set block(above: 6pt, below: 6pt)
  show table: set text(size: 10pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 0.25em)

  if not meta.is_blind {
    let agreement = meta.at("statement_pdf", default: "")
    if agreement != "" { oni-embed-pdf-pages(agreement, pages: range(1,calc.max(1,calc.floor(meta.at("statement_pages", default: 1)))+1)) }
    else if "declaration" in slots {
      page(paper: "a4", margin: margins, header: none, footer: none)[
        #heading(numbering: none, outlined: false)[原创性声明、版权使用授权书]
        #slots.declaration
      ]
    }
    let ai = meta.at("ai_statement_pdf", default: "")
    if ai != "" { oni-embed-pdf-pages(ai) }
    else if "ai-declaration" in slots {
      page(paper: "a4", margin: margins, header: none, footer: none)[
        #heading(numbering: none, outlined: false)[南京大学研究生人工智能（AI）工具使用声明]
        #slots.at("ai-declaration")
      ]
    }
  }
  let foot(n) = context {
    let end=query(<nju-front-end>).first(default:none)
    let main=query(<nju-main>).first(default:none)
    let empty=not ("abstract" in slots or "abstract-en" in slots or "symbols" in slots or query(heading.where(outlined:true)).len()>0 or query(figure.where(outlined:true)).len()>0)
    if end==none or main==none or not (here().page() < main.location().page() and (here().page()>end.location().page() or (empty and here().page()==end.location().page()))){
      align(center,text(font:latin-serif,size:10.5pt,counter(page).display(n)))
    }
  }
  set page(paper: "a4", margin: margins, header: none, footer: foot("1"))
  counter(page).update(1)
  if "abstract" in slots {
    heading(numbering: none, outlined: false)[南京大学研究生学位论文中文摘要首页用纸]
    field("学位论文题目", meta.title)
    field("专业", major)
    if grade != "" { field("年级", grade) }
    if not meta.is_blind {
      field("研究生姓名", names.join("、"))
      field("指导教师（姓名、职称）", supervisor)
    }
    align(center, text(size: 14pt, weight: "bold")[摘要])
    slots.abstract
    if meta.keywords_list.len() > 0 { parbreak(); [*关键词：*#meta.keywords_list.join("；")] }
    pagebreak(weak: true)
  }
  if "abstract-en" in slots {
    set text(font: latin-serif, lang: "en")
    show heading: set text(font: latin-serif)
    heading(numbering: none, outlined: false)[南京大学研究生学位论文英文摘要首页用纸]
    field("THESIS", title-en, sep: ": ")
    field("SPECIALIZATION", meta.at("discipline_en", default: ""), sep: ": ")
    if not meta.is_blind {
      let english-name = meta.at("author_en", default: "")
      field("POSTGRADUATE", if english-name == "" { names.join(", ") } else { english-name }, sep: ": ")
      field("MENTOR", meta.at("supervisor_en", default: ""), sep: ": ")
    }
    align(center, text(size: 14pt, weight: "bold")[Abstract])
    slots.at("abstract-en")
    if meta.keywords_en_list.len() > 0 { parbreak(); [*Keywords:* #meta.keywords_en_list.join("; ")] }
    pagebreak(weak: true)
  }
  show outline.entry: set par(first-line-indent: 0pt)
  show outline.entry: set text(font: zh-serif, size: 12pt)
  show outline.entry.where(level: 1): set text(font: zh-sans, size: 14pt)
  context if query(heading.where(outlined:true)).len()>0{
    {
      show heading: set text(font: zh-serif, size: 16pt, weight: "bold")
      heading(numbering: none, outlined: false)[目　录]
    }
    outline(title: none, depth: 3, indent: 1em)
  }
  context {
    for kind in ((kind: image, title: [插图清单]), (kind: table, title: [附表清单])) {
      let target = figure.where(kind: kind.kind, outlined: true)
      if query(target).len() > 0 {
        section(kind.title, outline(title: none, target: target), listed: false)
      }
    }
  }
  if "symbols" in slots { section([符号、缩略语与术语], slots.symbols, listed: false) }
  [#metadata(none) <nju-front-end>]
  pagebreak(weak: true, to: "odd")
  set page(footer: foot("1"))
  counter(page).update(1)
  [#metadata(none) <nju-main>]
  counter(heading).update(0)
  let content(doc, appendix: false) = {
    set heading(numbering: (..v) => {
      let ns = v.pos()
      if appendix and ns.len() == 1 { [附录 #numbering("A", ns.first())] }
      else if not appendix and ns.len() == 1 { [第#numbering("一", ns.first())章　] }
      else { numbering(if appendix { "A.1" } else { "1.1" }, ..ns) }
    })
    let pending = ()
    let ch = 0
    let render(items, idx) = {
      let seq(n) = if idx == 0 { str(n) } else { numbering(if appendix { "A.1" } else { "1.1" }, idx, n) }
      show figure.where(kind: image): set figure(supplement: [图], numbering: seq)
      show figure.where(kind: table): set figure(supplement: [表], numbering: seq)
      set math.equation(numbering: n => [(#seq(n))], supplement: [式])
      items.join()
    }
    let nodes=if doc.func()==[].func(){doc.children}else{(doc,)}
    let root(x)=x.func()==heading and x.at("depth",default:1)==1 and x.at("outlined",default:true)
    if appendix{
      let first=nodes.position(root)
      if first==none{pagebreak(weak:true);heading([附录 A],numbering:none);ch=1}
      else if first>0{
        let intro=nodes.slice(0,first)

        nodes=(nodes.at(first),)+intro+nodes.slice(first+1)
      }
    }
    for node in nodes {
      if node.func() == heading and node.at("depth", default: 1) == 1 and node.at("outlined", default: true) {
        render(pending, ch)
        pending = ()
        ch += 1
        pagebreak(weak: true)
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        node
      } else { pending.push(node) }
    }
    render(pending, ch)
  }
  content(slots.body)
  if not meta.is_blind and "acknowledgements" in slots { section([致谢], slots.acknowledgements) }
  if slots.bibliography != none and slots.bibliography != [] {
    section([参考文献], render-bib(slots.bibliography, size: 12pt, leading: 8.4pt, entry-spacing: 8.4pt, hanging-indent: 1em))
  }
  if "appendix" in slots {
    counter(heading).update(0)
    content(slots.appendix, appendix: true)
  }
}
