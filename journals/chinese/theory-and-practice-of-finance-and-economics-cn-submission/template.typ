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
  show: oni-figures
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let present(v) = v not in ("", none, [])
  let people = if meta.is_blind { () } else { meta.authors }
  let records = people.map(a => a.affiliation_list).flatten()
  let names = records.map(u => u.name).filter(present).dedup()
  let en-name(n) = records.find(u => u.name == n and present(u.at("name_en", default: "")))
  let byline(en: false) = people.filter(a => not en or present(a.at("name_en", default: ""))).map(a => {
    let ids = a.affiliation_list.map(u => names.position(n => n == u.name)).filter(j => j != none).map(j => str(j+1)).dedup()
    [#if en { a.name_en } else { a.name }#if names.len() > 1 and ids.len() > 0 { super(ids.join(",")) }]
  }).join(if en { [, ] } else { [，] })
  let affiliations(en: false) = names.enumerate().filter(((j,n)) => not en or en-name(n) != none).map(((j,n)) => [
    #if names.len()>1 { [#(j+1). ] }
    #if en { en-name(n).name_en } else { n }
  ]).join(if en { [; ] } else { [；] })
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 11pt, lang: "zh", top-edge: 11pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 5.5pt, spacing: 5.5pt, justify: true)
  let front(c, size: 11pt, font: zh-serif, weight: "regular", where: left, sticky: false) = block(width: 100%, above: 6pt, below: 6pt, sticky: sticky, {
    set text(font: font, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: where == left)
    align(where,c)
  })
  let note-marker(n) = if n <= 50 { numbering("①", n) } else {
    box(baseline: 18%,circle(radius: .63em,stroke: .45pt,fill: none,inset: 0pt,align(center+horizon,text(size: .76em,str(n)))))
  }
  let note-label(n) = label("finance-practice-note-"+str(n))
  set footnote(numbering: note-marker)
  set footnote.entry(separator: [], clearance: 0pt, gap: 0pt)
  show footnote.entry: _ => []
  show footnote: f => context {
    let n = counter(footnote).at(f.location()).first()
    super(link(note-label(n),note-marker(n)))
  }
  let contact-people = people.filter(a => present(a.at("email", default: "")))
  let metadata-present = not meta.is_blind and (contact-people.len()>0 or ("received_date","revised_date","funding","author_bio").any(k=>present(m(k))))
  let metadata-note = block(width: 100%, {
    set text(size: 9pt)
    set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
    line(length: 31%, stroke: .5pt)
    if present(m("received_date")) { [收稿日期：#m("received_date")　] }
    if present(m("revised_date")) { [修回日期：#m("revised_date")] }
    if present(m("received_date")) or present(m("revised_date")) { parbreak() }
    if present(m("funding")) { [基金项目：#m("funding")]; parbreak() }
    if present(m("author_bio")) { [作者简介：#m("author_bio")]; parbreak() }
    if contact-people.len()>0 { [E-mail：#contact-people.map(a=>[#a.name：#a.email]).join([；])] }
  })
  if present(m("article_type")) or (not meta.is_blind and present(m("doi"))) {
    front([
      #if present(m("article_type")) { [·#m("article_type")·] }
      #if not meta.is_blind and present(m("doi")) { h(1fr); [DOI：#m("doi")] }
    ],size: 9pt)
  }
  front([#meta.title#if metadata-present { super("*") }], size: 18pt, font: zh-strong, weight: "bold", where: center, sticky: true)
  if people.len()>0 { front(byline(),size: 12pt,where: center,sticky:true) }
  if names.len()>0 { front([（#affiliations()）],size: 10.5pt,where:center) }
  if metadata-present {
    context {
      if measure(metadata-note,width:160mm).height < 150pt {
        place(bottom,float:true,clearance:8pt,metadata-note)
      } else {
        metadata-note
      }
    }
  }
  if present(s("abstract")) { front([#strong[摘　要：]#s("abstract")],size:10.5pt) }
  if meta.keywords_list.len()>0 { front([#strong[关键词：]#meta.keywords_list.join("；")],size:10.5pt) }
  if present(m("classification")) or present(m("document_code")) or (not meta.is_blind and present(m("article_number"))) {
    front([
      #if present(m("classification")) {[中图分类号：#m("classification")　]}
      #if present(m("document_code")) {[文献标识码：#m("document_code")　]}
      #if not meta.is_blind and present(m("article_number")) {[文章编号：#m("article_number")]}
    ],size:9pt)
  }
  set heading(numbering: (..nums) => {
    let n=nums.pos()
    let k=n.last()
    if n.len()==1 { [#numbering("一",k)、] }
    else if n.len()==2 { [（#numbering("一",k)）] }
    else if n.len()==3 { [#k.] }
    else { [(#k)] }
  })
  show heading: set text(font: zh-serif,weight:"bold")
  show heading.where(level:1): set text(size:12pt)
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:6pt,below:6pt,sticky:true)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  s("body")
  if present(s("appendix")) { render-appendix(s("appendix")) }
  if not meta.is_blind and present(s("acknowledgements")) { heading(numbering:none)[致谢];s("acknowledgements") }
  context {
    let notes=query(footnote)
    if notes.len()>0 or present(s("notes")) {
      heading(numbering:none)[注释：]
      for f in notes {
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,{
          set text(size:10.5pt)
          set par(first-line-indent:0pt,hanging-indent:1.7em,leading:4.5pt,spacing:4.5pt,justify:false)
          [#note-marker(n)#note-label(n) #f.body]
        })
      }
      if present(s("notes")) { s("notes") }
    }
  }
  let refs=if present(s("bibliography")) { s("bibliography") }else{ s("bib_manual") }
  if present(refs) {
    heading(numbering:none)[参考文献：]
    set par(justify:false)
    render-bib(refs,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if present(m("title_en")) { front(m("title_en"),font:latin-serif,size:14pt,weight:"bold",where:center,sticky:true) }
  if people.any(a=>present(a.at("name_en",default:""))) { front(byline(en:true),font:latin-serif,where:center,sticky:true) }
  if names.any(n=>en-name(n)!=none) { front(affiliations(en:true),font:latin-serif,size:10pt,where:center) }
  if present(s("abstract-en")) { front([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:10.5pt) }
  if meta.keywords_en_list.len()>0 { front([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt) }
}
