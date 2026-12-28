#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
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
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let raw=authors.map(a=>a.affiliation_list).flatten()
  let units=raw.map(u=>u.name).filter(has).dedup()
  let byline(a,en:false)={
    let ns=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup()
       .map(u=>str(units.position(x=>x==u)+1)+"）")
    let n=if en{a.at("name_en",default:"")}else{a.name}
    [#n#if units.len()>1 and ns.len()>0{super(ns.join(""))}#if a.at("corresponding",default:false){super("*")}]
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:3.18cm,y:2.54cm),numbering:"1",
    number-align:center+bottom,footer-descent:30%)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8.7pt,spacing:8.7pt)
  let row(c,font:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:font,weight:weight)
    set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:where==left)
    align(where,c)
  })
  row(meta.title,font:zh-strong,where:center,weight:"bold")
  if has(g("subtitle")){row([——#g("subtitle")],where:center)}
  if authors.len()>0{row(authors.map(a=>byline(a)).join("　"),where:center)}
  if units.len()>0{
    row(units.enumerate().map(((i,u))=>[
      #if units.len()>1{[#(i+1)）]}#u]).join("；"),where:center)
  }
  v(6pt)
  if has(s("abstract")){row([#strong[摘 要]　#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词]　#meta.keywords_list.join("；")])}
  if named and has(g("funding")){
    place(bottom,float:true,clearance:12pt,block(width:100%,{
      line(length:35%,stroke:.5pt)
      row([#strong[基金项目：]#g("funding")])
    }))
  }
  v(6pt)
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:2):set text(weight:"regular")
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  set math.equation(numbering:"(1)",number-align:end)
  set footnote.entry(clearance:12pt,gap:3pt)
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show figure:set block(above:9pt,below:9pt)
  set figure(gap:6pt)
  show table:set text(size:12pt)
  show table:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  s("body")
  if has(s("appendix")){render-appendix(s("appendix"))}
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) or slots.bib_entries.len()>0{
    heading(numbering:none)[参考文献]
    let ov=(:)
    for ln in g("reference_override").split("\n"){
      let q=ln.split("=")
      if q.len()>1 and q.first()!=""{ov.insert(q.first(),q.slice(1).join("="))}
    }
    set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
    if ov.len()>0 and slots.bib_entries.len()>0{
      slots.at("bib_manual",default:none)
      for e in slots.bib_entries{
        grid(columns:(2em,1fr),column-gutter:3pt,align:left+top,
          if e.label!=none{e.label}else{[]},
          [#par(ov.at(e.key,default:e.body))#if e.target!=none{label(e.target)}])
      }
    }else{render-bib(slots.bibliography,size:12pt,leading:8.7pt)}
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    v(12pt)
    block(sticky:true,width:100%,{
    if has(g("title_en")){row(g("title_en"),font:latin-serif,weight:"bold",where:center)}
    let ea=authors.filter(a=>has(a.at("name_en",default:none)))
    if ea.len()>0{row(ea.map(a=>byline(a,en:true)).join("   "),font:latin-serif,where:center)}
    let eu=units.enumerate().map(((i,u))=>{
      let a=raw.find(x=>x.name==u and has(x.at("name_en",default:none)))
      if a!=none{[#if units.len()>1{[#(i+1)) ]}#a.name_en]}
    }).filter(x=>x!=none)
    if eu.len()>0{row(eu.join("; "),font:latin-serif,where:center)}
    })
    if has(s("abstract-en")){row([#strong[Abstract]   #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords]   #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if named and has(g("author_bio")){row([#strong[作者简介：]#g("author_bio")])}
  if named and has(g("corresponding")){row([#strong[通信作者：]#g("corresponding")])}
}
