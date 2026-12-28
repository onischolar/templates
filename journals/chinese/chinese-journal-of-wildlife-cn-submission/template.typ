#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let meta=if meta.is_blind{
    let result=meta
    for (field,anonymous) in (
      ("ethics","anonymous_ethics"),
    ){
      result.insert(field,meta.at(anonymous,default:""))
    }
    result
  }else{meta}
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
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let p(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let people=if signed{meta.authors}else{()}
  let links=people.map(a=>a.affiliation_list).flatten()
  let units=links.map(u=>u.name).filter(has).dedup()
  let unit-en(u)={
    let entry=links.find(x=>x.name==u and has(x.at("name_en",default:none)))
    if entry==none{none}else{entry.name_en}
  }
  let person(a,en:false)={
    let name=if en{a.name_en}else{a.name}
    let ix=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#name#if units.len()>1 and ix.len()>0{super(ix.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let unit-lines(en:false)=units.enumerate().filter(((i,u))=>not en or has(unit-en(u))).map(((i,u))=>[#if units.len()>1{str(i+1)+". "}#if en{unit-en(u)}else{u}]).join(linebreak())
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(width:216mm,height:303mm,margin:(x:22mm,y:25mm),columns:2,numbering:"1",number-align:center+bottom)
  set columns(gutter:8mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:pos==left)
    align(pos,c)
  })
  let front={
    row(meta.title,size:20pt,font:zh-strong,weight:"bold",pos:center,below:14pt,sticky:true)
    if people.len()>0{row(people.map(a=>person(a)).join("，"),size:12pt,pos:center,below:9pt)}
    if units.len()>0{row([（#unit-lines()）],size:10pt,pos:center,below:12pt)}
    if has(s("abstract")){row([#strong[摘　要：]#s("abstract")],size:10.5pt)}
    if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],size:10pt)}
    if has(p("clc")){row([#strong[中图分类号：]#p("clc")],size:10pt)}
    if has(p("title_en")){row(p("title_en"),font:latin-serif,size:16pt,weight:"bold",pos:center,above:12pt,below:9pt,sticky:true)}
    let ens=people.filter(a=>has(a.at("name_en",default:none)))
    if ens.len()>0{row(ens.map(a=>person(a,en:true)).join(", "),font:latin-serif,size:11pt,pos:center)}
    if units.any(u=>has(unit-en(u))){row([(#unit-lines(en:true))],font:latin-serif,size:10pt,pos:center,below:9pt)}
    if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:10.5pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt,below:10pt)}
  }
  let notes=signed and ("funding","author_bio","correspondence").any(k=>has(p(k)))
  let note-content={
    if notes{
      line(length:42mm,stroke:.5pt)
      for (k,l) in (("funding","基金项目"),("author_bio","第一作者简介"),("correspondence","* 通信作者")){
        if has(p(k)){row([#l：#p(k)],size:9pt,below:3pt)}
      }
    }
  }
  context {
    let fh=measure(front,width:172mm).height
    let nh=if notes{measure(note-content,width:172mm).height}else{0pt}
    if fh+nh>540pt{
      set page(columns:1)
      front
      if notes{note-content}
    }else{
      place(top,scope:"parent",float:true,clearance:9pt,front)
      if notes{place(bottom,scope:"parent",float:true,clearance:8pt,note-content)}
    }
  }
  set heading(numbering:"1.1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table:set text(font:zh-serif,size:8pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt)
  s("body")
  if has(p("ethics")){row([#strong[伦理审批：]#p("ethics")],above:6pt)}
  if has(p("statement")){row([#strong[声明：]#p("statement")],above:6pt)}
  if signed and has(s("acknowledgements")){row([致谢],weight:"bold",sticky:true);s("acknowledgements")}
  if has(s("appendix")){render-appendix(s("appendix"))}
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献：],weight:"bold",size:10.5pt,above:6pt,sticky:true)
    render-bib(s("bibliography"),size:8pt,leading:4pt,hanging-indent:2em)
  }
}
