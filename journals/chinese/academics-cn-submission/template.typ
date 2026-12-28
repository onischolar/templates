#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout: p => {
    let caps = block(width: 100%, sticky: p.above, above: if p.above {0pt} else {4pt}, below: if p.above {6pt} else {0pt}, {
      set text(font: zh-sans, size: 9pt, weight: "bold", top-edge: 9pt, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
      align(center, p.captions)
    })
    let note = if p.note != none {
      block(width: 100%, above: 3pt, below: 3pt, {
        set text(font: zh-serif, size: 9pt)
        set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
        align(left, p.note)
      })
    }
    if p.above {p.words; caps; align(center,p.body); note}
    else {align(center,p.body); caps; note}
    p.footnotes
  })
  let has(v) = v not in (none, [], [ ], "", ())
  let s(k) = slots.at(k, default: none)
  let f(k) = meta.at(k, default: "")
  let people = if meta.is_blind {()} else {meta.authors}
  let all = people.map(a => a.affiliation_list).flatten()
  let units = all.map(a => a.name).filter(has).dedup()
  let names = people.map(a=>a.name).filter(has).join("　")
  let aff = units.join("；")
  let email = people.map(a => a.at("email", default: "")).filter(has).dedup()
  set document(title: meta.title, author: people.map(a => a.name))
  set page(paper: "a4", margin: (left: 70pt, right: 70pt, top: 72pt, bottom: 72pt), numbering: "1", number-align: center)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6.1pt, spacing: 6.1pt, justify: true)
  let row(c, font: zh-serif, size: 10.5pt, weight: "regular", where: left, above: 0pt, below: 0pt, sticky: false) = if has(c) {
    block(width: 100%, above: above, below: below, sticky: sticky, {
      set text(font: font, size: size, weight: weight)
      set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: where == left)
      align(where, c)
    })
  }
  set footnote(numbering: "①")
  set footnote.entry(separator: line(length: 30%, stroke: .4pt), gap: 3pt, clearance: 8pt, indent: 0pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt, top-edge: 1em, bottom-edge: 0pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: true)
  show footnote.entry: it => {show super: sub => sub.body; it}
  let info=if meta.is_blind {()} else {
    let data=()
    if has(f("author_bio")){data.push([#strong[作者简介：]#f("author_bio")])}
    if has(f("funding")){data.push([〔\*〕#f("funding")])}
    let contact=(f("correspondence"),f("contact"),email.join("；")).filter(has).join("；")
    if has(contact){data.push([通信信息：#contact])}
    if has(f("received")){data.push([投稿日期：#f("received")])}
    data
  }
  let title-note=if info.len()>0{footnote(numbering: _ => [],info.join(parbreak()))}
  if has(f("column")){row([·#f("column")·],font:zh-strong,weight:"bold",size:12pt,below:8pt,sticky:true)}
  row([#meta.title#if has(f("funding")) and not meta.is_blind{super[〔\*〕]}#title-note],font:zh-strong,size:20pt,weight:"bold",where:center,above:15pt,below:15pt,sticky:true)
  if has(f("subtitle")){row([——#f("subtitle")],size:14pt,where:center,below:10pt,sticky:true)}
  row(names,font:zh-kai,size:12pt,where:center,above:8pt,below:6pt,sticky:true)
  if has(aff){row([（#aff）],size:9pt,where:center,below:9pt,sticky:true)}
  pad(x:12pt,{
    if has(s("abstract")){row([#strong[〔摘　要〕]#s("abstract")],font:zh-kai,size:9pt,below:4pt)}
    if meta.keywords_list.len()>0{row([#strong[〔关键词〕]#meta.keywords_list.join("；")],size:9pt,below:4pt)}
    if has(f("doi")){row([DOI：#f("doi")],font:latin-serif,size:9pt,below:5pt)}
  })
  let hnum(..args) = {
    let n = args.pos()
    if n.len() == 1 {numbering("一、", n.last())}
    else if n.len() == 2 {numbering("（一）", n.last())}
    else if n.len() == 3 {numbering("1.", n.last())}
    else if n.len() == 4 {numbering("①", n.last())}
    else {numbering("a.", n.last())}
  }
  set heading(numbering: hnum, supplement: [节])
  show heading.where(level: 1): set text(font: zh-sans, size: 10.5pt, weight: "bold")
  show heading.where(level: 1): set par(first-line-indent: 0pt, leading: 7pt, spacing: 7pt, justify: false)
  show heading.where(level: 1): set block(above: 7.3pt, below: 7.3pt, sticky: true)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 2): set text(font: zh-serif, size: 10.5pt, weight: "bold")
  show heading.where(level: 2): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 2): set block(above: 5.25pt, below: 5.25pt, sticky: true)
  show heading.where(level: 2): it => pad(left: 24pt, it)
  show heading.where(level: 3): set text(font: zh-kai, size: 10.5pt, weight: "regular")
  show heading.where(level: 3): set par(first-line-indent: 0pt, justify: false)
  show heading.where(level: 3): set block(above: 5.25pt, below: 5.25pt, sticky: true)
  show heading.where(level: 3): it => pad(left: 24pt, it)
  show heading.where(level: 4): set text(font: zh-kai,size:10.5pt)
  show heading.where(level: 5): set text(font: zh-kai,size:10.5pt)
  show quote.where(block: true): it => block(width: 100%, {
    set text(font: zh-kai, size: 10.5pt)
    set par(first-line-indent: (amount: 2em, all: true), leading: 7.3pt, spacing: 7.3pt)
    pad(left: 21pt, it.body)
  })
  set figure(numbering: "1", gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  set figure.caption(separator: h(.5em))
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure: set block(above: 5.25pt, below: 5.25pt)
  set table(align: left + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式])
    let note-count=counter("academics-journal-endnote")
  let note-label(n)=label("academics-journal-endnote-"+str(n))
  let marker(n)=[〔#n〕]
  let note-render(f)={
    note-count.step()
    context{
      let n=note-count.get().first()
      super(link(note-label(n),marker(n)))
      [#metadata((number:n,body:f.body)) <academics-journal-endnote-data>]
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
    if has(s("appendix")){render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]}, transform:x=>endnoted(x))}
    if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#endnoted(s("acknowledgements"))],size:10.5pt)}
  }
  let manual=s("bib_manual")
  context {
    let notes=query(<academics-journal-endnote-data>)
    if notes.len()>0 or has(manual){
      block(width:35%,above:8pt,below:5pt,sticky:true,line(length:100%,stroke:.4pt))
      row([注释：],font:zh-strong,weight:"bold",size:9pt,sticky:true)
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:4.5pt,spacing:4.5pt)
      if has(manual){manual;parbreak()}
      for note in notes{
        let n=note.value.number
        [#metadata(none)#note-label(n)#link(note.location(),marker(n)) #note.value.body]
        parbreak()
      }
    }
  }

  if has(f("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len() > 0 {
    v(10.5pt)
    row(f("title_en"), font: latin-serif, size: 14pt, weight: "bold", where: center, below: 5.25pt, sticky: true)
    row(people.map(a => a.at("name_en",default:"")).filter(has).join(", "), font:latin-serif, size:10.5pt, where:center, below:4pt, sticky:true)
    let en-units = all.map(a=>a.at("name_en",default:"")).filter(has).dedup()
    if en-units.len()>0 {row([(#en-units.join("; "))],font:latin-serif,size:10.5pt,where:center,below:5pt,sticky:true)}
    if has(s("abstract-en")) {
      context {
        let short = measure(s("abstract-en"),width:150mm).height < 90pt
        row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,sticky:short and meta.keywords_en_list.len()>0)
      }
    }
    if meta.keywords_en_list.len() > 0 {row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")], font: latin-serif, above: 5.25pt)}
  }
}
