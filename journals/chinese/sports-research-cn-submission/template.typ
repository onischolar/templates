#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let rec=au.map(a=>a.affiliation_list).flatten()
  let units=rec.map(u=>u.name).filter(has).dedup()
  let tr(u)=rec.find(x=>x.name==u and has(x.at("name_en",default:none)))
  let index(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=au.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let nums=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or tr(u)!=none))
      .dedup().map(index)
    if has(n){[#n#if units.len()>1 and nums.len()>0{super(nums.join(","))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let rows=units.filter(u=>not en or tr(u)!=none).map(u=>
      [#if units.len()>1{[#index(u). ]}#if en{tr(u).name_en}else{u}])
    if rows.len()>0{[(#rows.join(if en{"; "}else{"；"}))]}
  }
  let row(c,size:10.5pt,pitch:15.75pt,font:zh-serif,where:left,weight:"regular",
    above:0pt,below:0pt,indent:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      let ld=calc.max(2pt,pitch - size)
      set par(first-line-indent:indent,leading:ld,spacing:ld,justify:where==left)
      align(where,c)
    })
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt),numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:9.5pt,spacing:9.5pt,justify:true)
  row(meta.title,size:15pt,pitch:28pt,font:zh-strong,where:center,below:9.5pt,sticky:true)
  if has(g("subtitle")){row([——#g("subtitle")],size:14pt,pitch:24pt,where:center,below:9.5pt,sticky:true)}
  row(names(),font:zh-kai,size:10.5pt,pitch:20pt,where:center,below:5pt,sticky:true)
  row(addresses(),size:10.5pt,pitch:20pt,where:center,below:9.5pt,sticky:true)
  if has(s("abstract")){row([#text(font:zh-strong)[摘　要：]#s("abstract")],font:zh-kai,pitch:20pt)}
  if meta.keywords_list.len()>0{
    row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-kai,pitch:20pt)
  }
  let fields=(
    if has(g("clc")){[中图分类号：#g("clc")]}else{[]},
    if has(g("document_code")){[文献标识码：#g("document_code")]}else{[]},
    if has(g("article_number")){[文章编号：#g("article_number")]}else{[]}
  ).filter(has)
  if fields.len()>0{row(fields.join(h(1em)),pitch:20pt)}
  if has(g("doi")){row([DOI: #g("doi")],pitch:20pt)}
  let front=(
    if has(g("received")){[收稿日期：#g("received")]}else{[]},
    if named and has(g("funding")){[基金项目：#g("funding")]}else{[]},
    if named and has(g("first_author")){[作者简介：#g("first_author")]}else{[]},
    if named and has(g("correspondence")){[通信作者：#g("correspondence")]}else{[]}
  ).filter(has)
  for n in front{row(n,pitch:20pt)}
  row(g("title_en"),font:latin-serif,size:12pt,pitch:20pt,weight:"bold",where:center,
    above:12pt,below:5pt,sticky:true)
  row(names(en:true),font:latin-serif,size:10.5pt,pitch:20pt,where:center,below:5pt,sticky:true)
  if has(addresses(en:true)){row(emph(addresses(en:true)),font:latin-serif,where:center,pitch:20pt,below:7pt,sticky:true)}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,pitch:20pt)}
  if meta.keywords_en_list.len()>0{
    row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,pitch:20pt)
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular",top-edge:10.5pt,bottom-edge:0pt)
  show heading.where(level:1):set text(font:zh-strong)
  show heading.where(level:2):set text(font:zh-kai)
  show heading:set par(first-line-indent:0pt,leading:9.5pt,spacing:9.5pt,justify:false)
  show heading:set block(sticky:true,above:9.5pt,below:9.5pt)
  show heading.where(level:1):set block(above:20pt)
  set footnote(numbering:"1")
  set footnote.entry(clearance:12pt,gap:4pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:18pt,below:18pt)
  set figure(gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  set table(align:left+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)",number-align:end)
  s("body")
  if has(s("appendix")){
    let app-label = [附录]
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],size:12pt,pitch:18pt)}
  if named and has(g("contributions")){row([作者贡献声明：#g("contributions")],pitch:20pt)}
  if has(s("bibliography")){
    row([参考文献],size:10.5pt,font:zh-strong,weight:"bold",above:12pt,below:6pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:11pt)
  }
}
