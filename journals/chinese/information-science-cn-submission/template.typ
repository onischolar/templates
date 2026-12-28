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
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Figure],table:[Table]))
  let p(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed{meta.authors}else{()}
  let links=authors.map(a=>a.affiliation_list).flatten()
  let units=links.map(a=>a.name).filter(has).dedup()
  let english-unit(u)={
    let a=links.find(a=>a.name==u and has(a.at("name_en",default:none)))
    if a==none{none}else{a.name_en}
  }
  let person(a,en:false)={
    let name=if en{a.name_en}else{a.name}
    let ix=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#name#if units.len()>1 and ix.len()>0{super(ix.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let unit-lines(en:false)=units.enumerate().filter(((i,u))=>not en or has(english-unit(u))).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{english-unit(u)}else{u}]).join(if en{"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,font:zh-strong,size:18pt,weight:"bold",pos:center,below:if has(p("subtitle")){5pt}else{12pt},sticky:true)
  if has(p("subtitle")){row([—#p("subtitle")],size:14pt,weight:"bold",pos:center,below:12pt,sticky:true)}
  if authors.len()>0{row(authors.map(a=>person(a)).join("，"),pos:center,below:8pt)}
  if units.len()>0{row([（#unit-lines()）],size:10.5pt,pos:center,below:12pt)}
  if has(s("abstract")){row([#strong[摘　要：]#s("abstract")],size:11pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],size:11pt)}
  if has(p("title_en")){row(p("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:8pt,below:10pt,sticky:true)}
  let ens=authors.filter(a=>has(a.at("name_en",default:none)))
  if ens.len()>0{row(ens.map(a=>person(a,en:true)).join(", "),font:latin-serif,pos:center)}
  if units.any(u=>has(english-unit(u))){row([(#unit-lines(en:true))],font:latin-serif,size:10.5pt,pos:center,below:10pt)}
  if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:11pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  if signed and ("funding","author_bio","correspondence").any(k=>has(p(k))){
    let note-content={
      line(length:40mm,stroke:.5pt)
      for (k,l) in (("funding","基金项目"),("author_bio","作者简介"),("correspondence","通信作者")){
        if has(p(k)){row([#l：#p(k)],size:9pt,below:3pt)}
      }
    }
    place(bottom,float:true,clearance:8pt,note-content)
  }
  // The network-first sample starts the section sequence at zero.
  set heading(numbering:(..args)=>{
    let nums=args.pos()
    numbering("1.1.1",nums.first()-1,..nums.slice(1))
  },supplement:[节])
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.25pt,justify:false)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt)
  s("body")
  if signed and has(s("acknowledgements")){row([致谢],weight:"bold",sticky:true);s("acknowledgements")}
  if has(p("statement")){row([#strong[声明：]#p("statement")])}
  if has(s("appendix")){render-appendix(s("appendix"))}
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献],font:zh-strong,weight:"bold",pos:center,above:9pt,sticky:true)
    render-bib(s("bibliography"),size:10.5pt,leading:5.25pt,hanging-indent:2em)
  }
}
