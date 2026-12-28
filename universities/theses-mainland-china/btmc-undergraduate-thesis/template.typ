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
    numbering("1.1", ..p)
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
  set page(paper: "a4", margin: (top:30mm,left:30mm,right:25mm,bottom:25mm))
  set text(font: cn, size: 12pt, top-edge: 1em, bottom-edge: 0pt, lang: "zh", region: "CN")
  set par(leading: 10pt, spacing: 10pt,
    first-line-indent: (amount: 2em, all: true), justify: true)
  set heading(numbering: lab)
  show heading: set text(font: hei, size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show heading.where(level: 1): set text(size: 12pt)

  show heading.where(level: 2): set text(size: 12pt)

  show table: set text(size: 9pt)
  show table: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show figure.caption: set text(size: 9pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 3pt, spacing: 3pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
  if named and g("cover_pdf") != "" { asset("cover_pdf") }
  else {
    align(center, {
      set par(first-line-indent: 0pt, justify: false, leading: 5pt, spacing: 5pt)
      v(1fr)
      block(text(font: hei, size: 26pt, weight: "bold", [内蒙古科技大学包头医学院]))
      v(9mm)
      block(text(size: 22pt, weight: "bold", [本科生学士学位论文]))
      v(12mm)
      block(text(font: hei, size: 15pt, weight: "bold", meta.title))
      if g("title_en") != "" { block(text(font: latin-serif, size: 15pt, weight: "bold", g("title_en"))) }
      v(.8fr)
      if authors.len() > 0 { row([姓　名], authors.join("、")) }
      row([专　业], g("major"))
      if named {
        row([学　号], g("student_no"))
        row([学　院], g("department"))
        row([指导教师], g("supervisor"))
      }
      row([完成日期], g("date"))
      v(.55fr)
    })
  }
  if named {
    if g("declaration_pdf") != "" { asset("declaration_pdf") }
    else if use("declaration") != none { sec([原创性声明], use("declaration"), listed: false) }
  }
  let toc() = {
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
      if g("title_en") != "" { align(center, text(font: latin-serif + zh-serif, size: 16pt, g("title_en"))) }
      {
        set text(font: latin-serif + zh-serif, size: 12pt)
        align(center, heading(numbering: none, outlined: false)[Abstract])
        slots.at("abstract-en")
        kw("keywords_en_list", emph([Keywords: ]), "；")
      }
    }
  }
  pagebreak(weak: true)
  let running = context {
    {
      set text(font: cn, size: 10.5pt)
      let p = here().page()
      if calc.odd(p) {
        if named { align(center)[内蒙古科技大学包头医学院学士学位论文] }
      } else { align(center, meta.title) }
    }  
  }
  set page(numbering: "I", number-align: center + bottom, header: running)
  counter(page).update(1)
  toc()
  chabs()
  enabs()
  
  pagebreak(weak: true)
  set page(numbering: "1", number-align: center + bottom, header-ascent: 10mm,
    footer-descent: 9mm, header: running)
  counter(page).update(1)
  slots.body
  sec([结　论], use("conclusion"))
  if slots.bibliography not in (none,[],[ ]) and "bibliography" in slots {
    sec([参考文献], {
      render-bib(slots.bibliography, size: 10.5pt, leading: 11.5pt,
        entry-spacing: 11.5pt)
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
  if use("appendix")!=none{pagebreak(weak:true);render-appendix(use("appendix"),bare:{heading(numbering:none)[附录：]})}
  {
    sec([文献综述], use("literature-review"))
    sec([文献综述参考文献], use("review-references"))
  }
  if named { sec([致　谢], use("acknowledgements")) }
  asset("integrity_pdf")
}
