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
     #if units.len()>1 {[#(i+1). ]}#if english {en-unit(u)}else{u}
  ]).join(if english {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:22mm,bottom:20mm,left:25mm,right:23mm))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.6pt,spacing:7.6pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",style:"normal",where:left,above:0pt,below:0pt,indent:0pt,inset:0pt,leading:auto)=block(width:100%,above:above,below:below,inset:(left:inset,right:inset),{
    set text(font:font,size:size,weight:weight,style:style)
    let gap=if leading==auto {size*.725}else{leading}
    set par(first-line-indent:indent,leading:gap,spacing:gap,justify:where==left)
    align(where,c)
  })
  row(meta.title,size:16pt,font:zh-strong,weight:"bold",where:left,below:5.25pt)
  if authors.len()>0 {row(authors.map(a=>name(a)).join("，"),font:zh-kai,size:10.5pt)}
  if units.len()>0 {row(unit-list(),size:9pt,below:4.5pt)}
  if has(slot("abstract")) {
    let abs={
      show regex("(目的|方法|结果|结论)[： ]"):set text(font:zh-strong,weight:"bold")
      slot("abstract")
    }
    row([#text(font:zh-strong,weight:"bold")[[摘 要]] #abs],size:9pt,inset:18pt,above:13.5pt)
  }
  if meta.keywords_list.len()>0 {row([#text(font:zh-strong,weight:"bold")[[关 键 词]] #meta.keywords_list.join("；")],size:9pt,inset:18pt)}
  if has(p("clc")) {row([#text(font:zh-strong,weight:"bold")[[中图分类号]] #p("clc")],size:9pt,inset:18pt)}
  {
    set text(lang:"en",font:latin-serif)
    if has(p("title_en")) {row(p("title_en"),size:14pt,font:latin-serif,weight:"bold",where:left,above:13.5pt,below:5.25pt)}
    let ens=authors.filter(a=>has(a.at("name_en",default:none)))
    if ens.len()>0 {row(ens.map(a=>name(a,english:true)).join(", "),font:latin-serif,size:10.5pt,style:"italic",where:left)}
    if units.any(u=>has(en-unit(u))) {row(unit-list(english:true),font:latin-serif,size:10.5pt,style:"italic",where:left)}
    if has(slot("abstract-en")) {
      let abs={
        show regex("Objective|Methods|Results|Conclusion"):set text(weight:"bold")
        slot("abstract-en")
      }
      row([#strong[[Abstract]] #abs],size:9pt,font:latin-serif,inset:18pt,above:4.5pt)
    }
    if meta.keywords_en_list.len()>0 {row([#strong[[Keywords]] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,inset:18pt)}
  }
  let notes-fields=(("received","收稿日期"),("funding","基金项目"),("author_bio","作者简介"),("correspondence","通信作者"))
  if signed and notes-fields.any(((key,title))=>has(p(key))) {
    let info=block(width:100%,{
      for (key,title) in notes-fields {
        if has(p(key)) {row([\[#title\] #p(key)],size:7.5pt,leading:5.4pt)}
      }
    })
    context {
      if measure(info,width:162mm).height < 130pt {
        place(bottom,float:true,clearance:6pt,info)
      }else{info}
    }
  }
  set heading(numbering:"1.1.1",supplement:[节])
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set block(sticky:true,above:15.75pt,below:15.75pt)
  show heading.where(level:2):set text(font:zh-kai,size:10.5pt,weight:"regular")
  show heading.where(level:2):item=>block(sticky:true,above:5.25pt,below:5.25pt,{
    context [#if item.numbering!=none {numbering(item.numbering,..counter(heading).get());h(2em)}#item.body]
  })
  show heading.where(level:3):item=>context [#text(font:zh-kai,size:10.5pt,weight:"regular")[#if item.numbering!=none {numbering(item.numbering,..counter(heading).get());h(2em)}#item.body]#h(1em)]
  show heading.where(level:4):set text(font:zh-kai,size:10.5pt)
  show heading.where(level:4):set block(sticky:true,above:5.25pt,below:5.25pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(2em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt)
  show figure.caption:set align(center)
  show figure.caption:it=>{
    show regex("(图|表|Table|Figure) [0-9]+"):set text(font:zh-strong,weight:"bold")
    it
  }
  show figure:set block(above:7.5pt,below:7.5pt)
  set table(stroke:(_,y)=>if y==0 {(top:1.5pt,bottom:0.75pt)},align:left+top)
  show table:set text(font:zh-serif,size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show table: it => align(center, block(breakable: true, stroke: (bottom: 1.5pt), it))
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.4pt,spacing:5.4pt)
  {
    show heading.where(level:1,numbering:"1.1.1"):h=>if h.body in ([引言],[Introduction],[绪论]) {
      heading(level:1,numbering:none,h.body)
      counter(heading).update(0)
    }else{h}
    oni-run-in-headings(slot("body"),levels:(3,))
  }
  if signed and has(slot("acknowledgements")) {
    heading(numbering:none)[致谢]
    slot("acknowledgements")
  }
  if has(slot("appendix")) {
    render-appendix(oni-run-in-headings(slot("appendix"),levels:(3,)))
  }
  if signed and has(p("contribution")) {row([作者贡献　#p("contribution")],font:zh-kai,above:15.75pt)}
  if signed and has(p("conflict")) {row([利益冲突　#p("conflict")],font:zh-kai,above:15.75pt)}
  if has(slot("bibliography")) or has(slot("bib_manual")) {
    row([\[参考文献\]],size:9pt,font:zh-strong,weight:"bold",above:13.5pt,below:13.5pt)
    render-bib(slot("bibliography"),size:7.5pt,leading:5.4pt,hanging-indent:2em)
  }
}
