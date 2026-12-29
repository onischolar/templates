#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let authors = if named { meta.authors.map(a => a.name) } else { () }
  let g(k, d: "") = meta.at(k, default: d)
  let use(k) = slots.at(k, default: none)
  let cn = latin-serif.slice(0, 2) + zh-serif + latin-serif
  let hei = zh-sans + latin-sans
  let lab(..parts) = {
    let p = parts.pos()
    let n = p.last()
    if p.len() == 1 { [#numbering("一", n)、] }
    else if p.len() == 2 { [（#numbering("一", n)）] }
    else if p.len() == 3 { [#n.] }
    else { [（#n）] }
  }
  let sec(title, data, listed: true, centered: true) = {
    if data != none {
      pagebreak(weak: true)
      {
        show heading: set text(font: hei, size: 16pt)
        show heading: set align(if centered { center } else { left })
        heading(numbering: none, outlined: listed)[#title]
      }
      data
    }
  }
  let row(k, value) = if value != "" { block[#k：#value] }
  let asset(k, pages: 1) = if named and g(k) != "" {
    pagebreak(weak: true)
    oni-embed-pdf-pages(g(k), pages: range(1, calc.max(1, int(pages)) + 1))
  }
  let kw(k, label, sep) = {
    let items = meta.at(k, default: ())
    if items.len() > 0 {
      parbreak()
      set par(first-line-indent: 0pt)
      label
      items.join(sep)
    }
  }
  set document(title: meta.title, author: authors)
  set page(paper: "a4", margin: 25mm)
  set text(font: cn, size: 10.5pt, top-edge: 1em, bottom-edge: 0pt, lang: "zh", region: "CN")
  set par(leading: 3pt, spacing: 3pt,
    first-line-indent: (amount: 2em, all: true), justify: true)
  set heading(numbering: lab)
  show heading: set text(font: hei, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show heading.where(level: 1): set text(size: 16pt)

  show heading.where(level: 2): set text(size: 14pt)

  show table: set text(size: 10.5pt)
  show table: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show figure.caption: set text(size: 10.5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  let line-grid(fields,w:250pt) = block(width:w,grid(columns:(auto,1fr),column-gutter:7pt,row-gutter:12pt,align:(right,left),
    ..fields.map(a => (a.first(), block(width:100%,stroke:(bottom:.45pt),inset:(bottom:3pt),a.last()))).flatten()))
  if named {
    if g("cover_pdf") != "" { asset("cover_pdf") }
    else {
      align(center,{
        set par(first-line-indent:0pt,justify:false)
        v(220pt)
        image("school-name.png",alt:"河北师范大学校名",width:193pt)
        v(25pt)
        text(font:cn,size:22pt)[本科生毕业论文（设计）册]
        v(1fr)
        set text(size:16pt)
        line-grid((([学院],g("department")),([专业],g("major")),([班级],g("class_group")),
          ([学生],authors.join("、")),([指导教师],g("supervisor"))), w: 270pt)
        v(35pt)
      })
    }
    asset("front_file", pages:g("front_pages",d:1))
    sec([开题报告],use("opening-report"),listed:false)
    sec([文献综述],use("literature-review"),listed:false)
  }
  if named and g("inner_cover") != "" { asset("inner_cover") }
  else {
    pagebreak(weak:true)
    align(center,{
      set par(first-line-indent:0pt,justify:false)
      v(31pt)
      image("school-name.png",alt:"河北师范大学校名",width:193pt)
      v(36pt)
      text(font:cn,size:24pt,weight:"bold")[本科生毕业论文设计]
      v(60pt)
      let vals=(([题　　目],meta.title),([作者姓名],authors.join("、")),([学　　院],g("department")),([专　　业],g("major")),
        ([班　　级],g("class_group")),([学　　号],if named {g("student_no")}else{""}),
        ([指导教师],if named {g("supervisor")}else{""}),([完成日期],g("date")))
      set text(size:16pt)
      line-grid(vals,w:330pt)
    })
  }
  let toc() = context if query(heading).any(h=>h.outlined and h.level<=3) {
    pagebreak(weak: true)
    align(center, heading(numbering: none, outlined: false)[目　录])
    { set par(first-line-indent: 0pt); outline(title: none, depth: 3, indent: 1em) }
  }
  let chabs() = {
    if use("abstract") != none {
      sec([摘　要], {
        slots.abstract
        kw("keywords_list", [关键词：], "；")
      }, listed: false)
    }
  }
  let enabs() = {
    if use("abstract-en") != none {
      pagebreak(weak: true)
      if g("title_en") != "" { align(center, text(font: zh-sans + latin-sans, size: 16pt, weight:"bold", g("title_en"))) }
      {
        set text(font: latin-serif + zh-serif, size: 12pt)
        set par(leading:6pt,spacing:6pt)
        [#strong[Abstract: ]#slots.at("abstract-en")]
        kw("keywords_en_list", emph([Keywords: ]), { "; " })
      }
    }
  }
  pagebreak(weak: true)
  if use("abstract") != none {
    align(center, text(font: cn, size: 18pt, weight: "bold", meta.title))
    [#strong[摘要：]#slots.abstract]
    kw("keywords_list", strong([关键词：]), "；")
  } else { chabs() }
  toc()
  pagebreak(weak: true)
  set page(numbering: "1", number-align: center + bottom, header-ascent: 10mm,
    footer-descent: 9mm)
  counter(page).update(1)
  align(center,text(font:cn,size:18pt,weight:"bold",meta.title))
  v(15pt)
  slots.body
  sec([结　论], use("conclusion"))
  if use("endnotes") != none { sec([注　释], text(font: zh-kai + latin-serif, use("endnotes"))) }
  if slots.at("bibliography",default:none) not in (none,[],[ ]) {
    sec([参考文献], {
      set text(font: zh-kai + latin-serif)
      render-bib(slots.bibliography, size: 10.5pt, leading: 3pt,
        entry-spacing: 3pt)
    })
  }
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
  if use("appendix")not in (none,[],[ ]){pagebreak(weak:true);render-appendix(use("appendix"),bare:{sec([附　录],[],centered:true)})}
  {
    enabs()
    if named { asset("review_pdf"); sec([毕业论文评议书], use("evaluation")) }
  }
}
