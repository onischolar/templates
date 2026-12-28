#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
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
  show: oni-figures.with(translated:(image:[Figure],table:[Table]))
  let p(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let affiliation=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliation.map(a=>a.name).filter(has).dedup()
  let en-unit(u)={
    let item=affiliation.find(a=>a.name==u and has(a.at("name_en",default:none)))
    if item!=none {item.name_en}else{""}
  }
  let name(a,english:false)={
    let label=if english {a.at("name_en",default:"")}else{a.name}
    let nums=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#label#if units.len()>1 and nums.len()>0 {super(nums.join(","))}]
  }
  let unit-list(english:false)=units.enumerate().filter(((i,u))=>not english or has(en-unit(u))).map(((i,u))=>[
    #if units.len()>1 {[(#(i+1)). ]}#if english {en-unit(u)}else{u}
  ]).join(if english {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  let header=context {
    set text(font:zh-serif,size:8.5pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:2pt,justify:false)
    if counter(page).get().first()==1 {
      align(center,[
        内 燃 机 工 程 \
        #text(font:latin-serif)[Chinese Internal Combustion Engine Engineering]
      ])
    }else{
      align(right,counter(page).display("1"))
    }
    line(length:100%,stroke:0.5pt)
  }
  set page(width:210mm,height:286mm,margin:(left:18mm,right:18mm,top:22mm,bottom:15mm),columns:2,header:header,header-ascent:4mm)
  set columns(gutter:7.5mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.5pt,spacing:3.5pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt,indent:0pt,inset:0pt,leading:4.5pt)=block(width:100%,above:above,below:below,inset:(left:inset,right:inset),{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:indent,leading:leading,spacing:leading,justify:where==left)
    align(where,c)
  })
  let front={
    row(meta.title,size:18pt,font:zh-strong,weight:"bold",where:center,above:4pt,below:12pt)
    if authors.len()>0 {row(authors.map(a=>name(a)).join("，"),weight:"bold",where:center,below:4pt)}
    if units.len()>0 {row([（#unit-list()）],where:center,below:9pt)}
    {
      set text(lang:"en",font:latin-serif)
      if has(p("title_en")) {row(p("title_en"),size:18pt,font:latin-serif,weight:"bold",where:center,above:9pt,below:7pt)}
      let ens=authors.filter(a=>has(a.at("name_en",default:none)))
      if ens.len()>0 {row(ens.map(a=>name(a,english:true)).join(", "),font:latin-serif,where:center,weight:"bold",below:3pt)}
      if units.any(u=>has(en-unit(u))) {row([(#unit-list(english:true))],font:latin-serif,where:center,below:8pt)}
      if has(slot("abstract-en")) {row([#strong[Abstract:] #slot("abstract-en")],size:9pt,font:latin-serif,indent:2em,leading:6.5pt,below:8pt)}
    }
    if has(slot("abstract")) {row([#strong[摘 要：]#slot("abstract")],size:9pt,inset:7mm,indent:2em,leading:6.5pt,below:4pt)}
    if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")],size:10.5pt,inset:7mm)}
    if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt,inset:7mm)}
    if has(p("clc")) {row([#strong[中图分类号：]#p("clc")],size:9pt,inset:7mm,above:3pt)}
  }
  let fields=(("received","收稿日期"),("revised","修回日期"),("funding","基金项目"),("funding_en","Foundation Item"),("author_bio","作者简介"),("correspondence","通信作者"))
  let notes={
    line(length:100%,stroke:0.5pt)
    for (key,title) in fields {
      if has(p(key)) {row([#title：#p(key)],size:8.5pt,font:if key=="funding_en" {latin-serif}else{zh-serif},leading:3pt)}
    }
  }
  let has-notes=signed and fields.any(((key,title))=>has(p(key)))
  context {
    let width=174mm
    let h=measure(front,width:width).height
    let nh=if has-notes {measure(notes,width:width).height}else{0pt}
    if h+nh>530pt {
      set page(columns:1)
      front
      if has-notes {notes}
    }else{
      place(top,scope:"parent",float:true,clearance:10pt,front)
      if has-notes {place(bottom,scope:"parent",float:true,clearance:8pt,notes)}
    }
  }
  set heading(numbering:(..args)=>{
    let nums=args.pos()
    nums.at(0)-=1
    numbering("1.1.1",..nums)
  },supplement:[节])
  show heading:set block(sticky:true,above:7.8pt,below:4pt)
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set block(above:15.6pt,below:15.6pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show footnote.entry:set text(font:zh-serif,size:8.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  slot("body")
  if signed and has(slot("acknowledgements")) {
    heading(numbering:none)[致谢]
    slot("acknowledgements")
  }
  if has(slot("appendix")) {
    render-appendix(slot("appendix"))
  }
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    heading(numbering:none)[参考文献：]
    render-bib(slot("bibliography"),size:9pt,leading:4pt,hanging-indent:2em)
  }
}
