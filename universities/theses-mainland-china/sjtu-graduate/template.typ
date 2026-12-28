#import "/__oni__/prelude.typ": *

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
  let degree-level = meta.at("degree_level", default: "")
  let degree-name = meta.at("degree_name", default: "")
  let degree-en = meta.at("degree_name_en", default: "")
  let discipline = meta.at("discipline", default: "")
  let discipline-en = meta.at("discipline_en", default: "")
  let title-en = meta.at("title_en", default: "")
  let school = meta.at("school", default: "")
  let school-en = meta.at("school_en", default: "")
  let supervisor = meta.at("supervisor", default: "")
  let supervisor-en = meta.at("supervisor_en", default: "")
  let deposit = meta.at("deposit_date", default: "")
  let deposit-en = meta.at("deposit_date_en", default: "")
  let id = meta.at("student_id", default: "")
  let authors = if meta.is_blind {()} else {meta.authors}
  let names = authors.map(a => a.name)
  let names-en = authors.map(a=>a.at("name_en",default:"")).filter(x=>x!="")
  let thesis = [上海交通大学#degree-level#[]学位论文]
  let margins = (left: 3cm, right: 2.5cm, top: 3.5cm, bottom: 4cm)
  let field(label, value) = if value != "" and value != none { block(width: 100%)[#label#value] }

  set document(title: meta.title, author: names)
  set text(font: latin-serif+zh-serif, size: 12pt, lang: meta.lang_code, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 8pt, spacing: 8pt, first-line-indent: (amount: 2em, all: true))

  let cover = meta.at("cover_pdf", default: "")
  let blind-cover=meta.at("blind_cover_pdf",default:"")
  if not meta.is_blind and cover != "" {oni-embed-pdf-pages(cover)}
  if meta.is_blind and blind-cover!=""{oni-embed-pdf-pages(blind-cover)}
  page(paper: "a4", margin: margins, header: none, footer: none)[
    #set par(first-line-indent: 0pt, justify: false, leading: 0.4em)
    #align(center)[
      #image("wordmark.png", width: 3cm)
      #v(13pt)
      #text(font: zh-sans, size: 18pt, weight: "bold", thesis)
      #v(16pt)
      #block(width: 100%, inset: (y: 9pt), stroke: (bottom: 0.6pt),
        text(font: zh-sans, size: 22pt, weight: "bold", meta.title))
    ]
    #v(16pt)
    #set text(size: 14pt)
    #set par(spacing: 9pt)
    #if not meta.is_blind {
      field("姓　　名：", names.join("、"))
      field("学　　号：", id)
      field("导　　师：", supervisor)
      field("院　　系：", school)
    }
    #field("学科／专业：", discipline)
    #field("申 请 学 位：", degree-name)
    #if not meta.is_blind and deposit != "" { v(16pt); align(center, deposit) }
  ]
  if title-en != "" {
    page(paper: "a4", margin: margins, header: none, footer: none)[
      #set text(font: latin-serif, lang: "en", size: 14pt)
      #set par(first-line-indent: 0pt, justify: false, leading: 0.4em)
      #align(center)[
        A Dissertation Submitted to \
        Shanghai Jiao Tong University#if degree-en != "" [ for the Degree of #degree-en]
        #v(12pt)
        #block(width: 100%, inset: (y: 8pt), stroke: (top: 0.6pt, bottom: 0.6pt),
          text(size: 18pt, weight: "bold", upper(title-en)))
        #v(12pt)
        #block(width: 87%, align(left, text(size: 16pt)[
          #if not meta.is_blind {
            field("Author: ", names-en.join(", "))
            field("Supervisor: ", supervisor-en)
          }
          #field("Discipline: ", discipline-en)
        ]))
        #v(22pt)
        #if not meta.is_blind and school-en != "" { school-en; parbreak() }
        Shanghai Jiao Tong University \
        Shanghai, P.R. China
        #if not meta.is_blind and deposit-en != "" { parbreak(); deposit-en }
      ]
    ]
  }

  let statement = meta.at("statement_pdf", default: "")
  if not meta.is_blind and statement != "" {
    oni-embed-pdf-pages(statement)
  } else if not meta.is_blind {
    page(paper: "a4", margin: 0pt, header: none, footer: none)[
      #image("unsigned-forms.pdf", width: 100%, height: 100%)
    ]
  }

  let head(fixed:none)=context{
    let sheet=here().page()
    let hs=query(heading.where(level:1)).filter(h=>h.location().page()<=sheet)
    let hd=hs.at(-1,default:none)
    let tag=if fixed!=none{fixed}else if hd==none{[]}else if hd.numbering==none{hd.body}
      else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(.55em)#oni-app-visible(hd.body)]}
    set text(font:latin-serif+zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    grid(columns:(125pt,1fr,125pt),align:(left,center,right),thesis,tag,[])
    v(2pt);line(length:100%,stroke:.55pt);v(.9pt);line(length:100%,stroke:.55pt)
  }
  let footer(num) = context {
    align(center, text(font: latin-serif, size: 9pt, counter(page).display(num)))
  }

  show heading: set text(font: zh-sans, weight: "bold")
  show heading: set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set text(size: 16pt)
  show heading.where(level: 1): set block(above: 24pt, below: 18pt)
  show heading.where(level: 2): set text(size: 14pt)
  show heading.where(level: 2): set block(above: 24pt, below: 6pt)
  show heading.where(level: 3): set text(size: 12pt)
  show heading.where(level: 3): set block(above: 12pt, below: 6pt)
  show heading.where(level: 4): set block(above:6pt,below:6pt)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: zh-serif, size: 10.5pt)
  show figure.caption: set align(center)
  show figure.caption: set figure.caption(separator: h(0.7em))
  show figure.caption: set par(first-line-indent: 0pt, justify: false)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      let n=if repr(t.columns).starts-with("("){t.columns.len()}else{t.columns}
      let first=if h==none{none}else{h.at("children",default:()).at(0,default:none)}
      let added=first!=none and first.func()==table.cell and first.at("inset",default:auto)==0pt and first.at("colspan",default:1)==n
      if h==none or h.func()!=table.header or added{t}else{
        let notice=table.cell(colspan:n,inset:0pt,context if f.caption!=none and here().page()>f.location().page(){
          set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
          align(center,text(size:10.5pt)[续表 #numbering(f.numbering,..f.caption.counter.at(f.location()))])
          v(4pt)
        })
        table(columns:t.columns,table.header(notice,..h.children),..t.children.slice(1))
      }
    }
    f
  }
  show table: set text(size: 10.5pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 0.25em)

  set page(paper: "a4", margin: margins,
    header-ascent: 0.9cm, footer-descent: 1cm, header: head(), footer: footer("I"))
  counter(page).update(1)
  if "abstract" in slots {
    set page(header: head(fixed: [摘　要]))
    heading(numbering: none,outlined:false)[摘　要]
    slots.abstract
    if meta.keywords_list.len() > 0 { parbreak(); [*关键词：*#meta.keywords_list.join("，")] }
    pagebreak(weak: true)
  }
  if "abstract-en" in slots {
    set page(header: head(fixed: [Abstract]))
    show heading: set text(font: latin-serif)
    set text(font: latin-serif, lang: "en")
    heading(numbering: none,outlined:false)[Abstract]
    slots.at("abstract-en")
    if meta.keywords_en_list.len() > 0 { parbreak(); [*Key words:* #meta.keywords_en_list.join(", ")] }
    pagebreak(weak: true)
  }
  set page(header: head(fixed: [目　录]))
  heading(numbering: none, outlined: false)[目　录]
  show outline.entry: set par(first-line-indent: 0pt)
  show outline.entry: oni-app-outline
  outline(title: none, depth: 3, indent: 2em)
  if "symbols" in slots {
    pagebreak(weak: true)
    set page(header: head(fixed: [符号说明]))
    heading(numbering: none)[符号说明]
    slots.symbols
  }

  pagebreak(weak: true)
  set page(header: head(), footer: footer("1"))
  counter(page).update(1)
  counter(heading).update(0)
  let chapters(doc, appendix: false) = {
    let hn(..args) = {
      let ns = args.pos()
      if ns.len() == 1 {
        if appendix { [附录 #numbering("A", ns.first())] }
        else { [第 #ns.first() 章] }
      } else { numbering(if appendix { "A.1" } else { "1.1" }, ..ns) }
    }
    set heading(numbering: hn)
    show heading.where(level:1): it=>if appendix and oni-is-bare-app(it.body){oni-app-label(it,gap:10pt)}else{it}
    let group = ()
    let n = 0
    let print-group(items, ch) = {
      let seq(num) = if ch == 0 { str(num) } else { numbering(if appendix { "A.1" } else { "1.1" }, ch, num) }
      show figure.where(kind: image): set figure(supplement: [图], numbering: seq)
      show figure.where(kind: table): set figure(supplement: [表], numbering: seq)
      set math.equation(numbering: num => [(#seq(num))], supplement: [式])
      items.join()
    }
    for part in (if doc.func() == [].func() { doc.children } else { (doc,) }) {
      if part.func() == heading and part.at("depth", default: 1) == 1 and part.at("outlined", default: true) {
        let prefix = ()
        if appendix and n == 0 {
          prefix = group
        } else {
          print-group(group, n)
        }
        group = ()
        pagebreak(weak: true)
        n += 1
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        part
        if prefix.len() > 0 { print-group(prefix, n) }
      } else { group.push(part) }
    }
    if appendix and n == 0 and group.len() > 0 {
      pagebreak(weak: true)
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      heading(depth: 1, oni-bare-app-cn)
      n = 1
    }
    print-group(group, n)
  }
  chapters(slots.body)
  let section(label, body) = {
    pagebreak(weak: true)
    heading(numbering: none, label)
    body
  }
  if slots.bibliography not in (none,[]){
    section([参考文献],{
      set text(size:10.5pt)
      set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
      slots.at("bib_manual", default: none)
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
    if "acknowledgements" in slots { section([致　谢], slots.acknowledgements) }
    if "publications" in slots { section([学术论文和科研成果目录], slots.publications) }
  } else if "publications-blind" in slots {
    section([学术论文和科研成果目录], slots.at("publications-blind"))
  }
}
