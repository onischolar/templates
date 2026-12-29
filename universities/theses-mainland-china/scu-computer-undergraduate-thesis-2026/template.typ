#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind = meta.is_blind
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: [])
  let embed(k, count) = oni-embed-pdf-pages(g(k), pages: range(1, int(meta.at(count, default: 1)) + 1))
  let names = if blind { () } else { meta.authors.map(a => a.name) }
  let paper = (top: 25mm, bottom: 25mm, left: 25mm, right: 20mm)
  let title = meta.title
  let new() = pagebreak(weak: true)
  let middle(c, size: 15pt, font: zh-sans) = align(center, text(size: size, font: font, weight: "bold", c))
  let boxline(c) = block(width: 100%, inset: (bottom: 2pt), stroke: (bottom: .5pt), align(center, c))
  set document(title: title, author: names)
  set text(font: zh-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "zh")
  set par(leading: 8pt, spacing: 8pt, first-line-indent: (amount: 2em, all: true), justify: true)
  if not blind {
    page(paper: "a4", margin: paper, header: none, footer: none, numbering: none, {
      set par(leading: 8pt, spacing: 8pt, first-line-indent: 0pt)
      align(center, image("wordmark.png",alt:"四川大学校名", width: 74mm))
      v(14pt)
      middle([本科毕业设计（论文）], size: 26pt)
      v(15pt)
      align(center, image("school.png",alt:"四川大学校徽", width: 39mm))
      v(25pt)
      set text(font: zh-kai, size: 14pt, weight: "bold", top-edge: 14pt)
      align(center, block(width: 139mm, grid(columns: (63pt, 1fr), column-gutter: 9pt, row-gutter: 15pt, align: horizon,
        [题　　目], boxline(title),
        [学　　院], boxline(if g("school") != "" { g("school") } else { "计算机学院" }),
        [专　　业], boxline(g("major")),
        [学生姓名], boxline(names.join("、")),
        [学　　号], grid(columns: (1fr, auto, .8fr), column-gutter: 6pt, boxline(g("student_id")), [年级], boxline(g("cohort"))),
        [指导教师], boxline(g("advisor")),
      )))
      v(22pt)
      align(center, text(font: zh-serif, weight: "regular", size: 15pt)[教务处制表])
      if g("completion_date") != "" { v(6pt); align(center, text(font: zh-serif, weight: "regular", g("completion_date"))) }
    })
  }
  let head = {
    let short = if g("running_title") == "" { title } else { g("running_title") }
    set text(size: 10.5pt, font: zh-serif, top-edge: 10.5pt)
    set par(first-line-indent: 0pt, spacing: 2pt, leading: 2pt, justify: false)
    grid(columns: (auto, 1fr), column-gutter: 10pt, align: (left, right),
      [四川大学本科毕业论文（设计）], text(short))
    line(length: 100%, stroke: .45pt)
  }
  let folio(pattern) = context align(center, text(font: latin-serif, size: 10.5pt, counter(page).display(pattern)))
  set page(paper: "a4", margin: paper, header: head, header-ascent: 19pt, footer: folio("I"), footer-descent: 7pt, numbering: "I")
  counter(page).update(1)
  set heading(numbering: "1.1")
  show heading: set text(font: zh-kai, size: 12pt, top-edge: 12pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt, justify: false)
  show heading: set block(sticky: true, above: 8pt, below: 8pt)
  show heading.where(level: 1): set text(font: zh-sans, size: 15pt, weight: "bold", top-edge: 15pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set block(sticky: true, above: 20pt, below: 20pt)
  show heading.where(level: 2): set text(font: zh-serif, size: 14pt, top-edge: 14pt)
  show heading.where(level: 2): set align(center)
  show heading.where(level: 2): set block(sticky: true, above: 20pt, below: 8pt)
  show outline.entry: set text(font: zh-serif, size: 12pt, top-edge: 12pt)
  show outline.entry: set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt)
  let abstract-head(marker, title-lang, major, person, guide, en: false) = {
    show heading: it => block(height: 0pt, inset: 0pt, above: 0pt, below: 0pt, [])
    heading(marker, numbering: none)
    middle(title-lang, size: 18pt, font: if en { latin-serif } else { zh-sans })
    if not blind {
      if major != "" { v(14pt); align(center, text(size: 14pt, font: if en { latin-serif } else { zh-kai }, major)) }
      if person != "" or guide != "" {
        v(10pt)
        align(center, text(size: 14pt, font: if en { latin-serif } else { zh-kai }, if en { [Student: #person #h(1.5em) Adviser: #guide] } else { [学生姓名 #person #h(1.5em) 指导教师 #guide] }))
      }
    }
    v(24pt)
  }
  if s("abstract") != [] {
    abstract-head([摘要], title, g("major"), names.join("、"), g("advisor"))
    set text(font: zh-kai, size: 10.5pt, top-edge: 10.5pt)
    set par(leading: 9.5pt, spacing: 9.5pt)
    [*［摘要］*#s("abstract")]
    if meta.keywords_list.len() > 0 { parbreak(); [*［关键词］*#meta.keywords_list.join("；")] }
    new()
  }
  if s("abstract-en") != [] {
    abstract-head([Abstract], g("title_en"), g("major_en"), g("author_en"), g("advisor_en"), en: true)
    set text(font: latin-serif, lang: "en", size: 10.5pt, top-edge: 10.5pt)
    set par(leading: 9.5pt, spacing: 9.5pt)
    [*[Abstract]* #s("abstract-en")]
    if meta.keywords_en_list.len() > 0 { parbreak(); [*[Keywords]* #meta.keywords_en_list.join("; ")] }
    new()
  }
  let children = if slots.body.func() == [].func() { slots.body.children } else { (slots.body,) }
  let is-chapter(x) = x.func() == heading and x.at("depth", default: 1) == 1
  if children.any(is-chapter) {
    middle([目　录], size: 22pt)
    v(7pt)
    outline(title: none, depth: 3, indent: 1.5em)
    new()
  }
  set page(footer: folio("1"), numbering: "1")
  counter(page).update(1)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: h(.7em))
  show figure.caption: set text(font: zh-sans, size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
  show table: set text(font: zh-serif, size: 10.5pt)
  set math.equation(numbering: "(1)")
  let started = false
  for c in children {
    if is-chapter(c) { if started { new() }; started = true }
    c
  }
  let section(label, content) = { new(); heading(label, numbering: none); content }
  if slots.bibliography != none and slots.bibliography != [] { section([参考文献], render-bib(slots.bibliography, size: 10.5pt, leading: 9.5pt, entry-spacing: 9.5pt)) }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if s("appendix")not in (none,[],[ ]){pagebreak(weak:true);render-appendix(s("appendix"))}
  if not blind and s("acknowledgements") != [] { section([致谢], s("acknowledgements")) }
  if not blind {
    if g("declaration_pdf") != "" {
      new()
      embed("declaration_pdf", "declaration_pages")
    } else {
      new()
      let sign() = {
        v(18pt)
        align(center, [作者签名：#h(30mm) 导师签名：#h(30mm)])
        v(10pt)
        align(right, [年　　月　　日])
      }
      heading([声明], numbering: none)
      if s("declaration") != [] { s("declaration") } else {
        [本人声明所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。据我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得四川大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。]
        parbreak()
        [本学位论文成果是本人在四川大学读书期间在导师指导下取得的，论文成果归四川大学所有，特此声明。]
        sign()
      }
      v(30pt)
      heading([学位论文使用授权书], numbering: none)
      if s("authorization") != [] { s("authorization") } else {
        [本学位论文作者完全了解四川大学有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或相关机构送交论文的原件、复印件和电子版，允许论文被查阅和借阅。本人授权四川大学将本学位论文的全部或部分内容编入有关数据库进行信息技术服务，可以采用影印、缩印或扫描等复制手段保存、汇编学位论文，并用于学术活动。]
        parbreak()
        [（涉密学位论文在解密后适用于本授权书）]
        sign()
      }
    }
    if g("ai_statement_pdf") != "" { new(); embed("ai_statement_pdf", "ai_statement_pages") }
    else if s("ai-disclosure") != [] { section([四川大学本科毕业论文 AI 工具使用声明], s("ai-disclosure")) }
  }
}
