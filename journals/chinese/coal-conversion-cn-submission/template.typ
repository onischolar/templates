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
    if has(n){[#n#if units.len()>1 and nums.len()>0{super(nums.join(","))}#if a.at("corresponding",default:false){super(text("*"))}]}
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
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:6pt,spacing:6pt,justify:true)
  row(meta.title,size:18pt,pitch:26pt,font:zh-strong,where:center,below:9pt,sticky:true)
  row(names(),font:zh-kai,size:12pt,pitch:18pt,where:center,below:5pt,sticky:true)
  row(addresses(),size:10.5pt,pitch:16pt,where:center,below:8pt,sticky:true)
  if has(s("abstract")){
    row([#text(font:zh-strong)[摘　要　]#s("abstract")],size:12pt,pitch:18pt)
  }
  if meta.keywords_list.len()>0{
    row([#text(font:zh-strong)[关键词　]#meta.keywords_list.join("，")],size:12pt,pitch:18pt)
  }
  if has(g("clc")){row([中图分类号　#g("clc")],size:10.5pt,pitch:16pt)}
  if has(g("doi")){row([DOI: #g("doi")],size:10.5pt,pitch:16pt)}
  let front=(
    if named and has(g("funding")){[基金项目：#g("funding")]}else{[]},
    if named and has(g("first_author")){[第一作者：#g("first_author")]}else{[]},
    if named and has(g("correspondence")){[通信作者：#g("correspondence")]}else{[]},
    if named and has(g("author_details")){[作者信息：#g("author_details")]}else{[]},
    if has(g("received")){[收稿日期：#g("received")]}else{[]},
    if has(g("revised")){[修回日期：#g("revised")]}else{[]}
  ).filter(has)
  if front.len()>0{
    place(bottom,float:true,clearance:10pt,{
      line(length:35%,stroke:.5pt)
      for n in front{row(n,size:9pt,pitch:13.5pt)}
    })
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:12pt,weight:"regular",top-edge:12pt,bottom-edge:0pt)
  show heading.where(level:1):set text(font:zh-strong)
  show heading.where(level:2):set text(font:zh-strong)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:1):set block(above:12pt)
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
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  set table(align:left+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:latin-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)",number-align:end)
  s("body")
  if has(s("appendix")){render-appendix(s("appendix"))}
  if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],size:12pt,pitch:18pt)}
  if has(s("bibliography")){
    row([参考文献],size:10.5pt,font:zh-strong,weight:"bold",above:12pt,below:6pt,sticky:true)
    render-bib(s("bibliography"),size:10.5pt,leading:5.25pt)
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    row(g("title_en"),font:latin-serif,size:15pt,pitch:22pt,weight:"bold",where:center,
      above:14pt,below:8pt,sticky:true)
    row(names(en:true),font:latin-serif,size:12pt,pitch:18pt,where:center,below:4pt,sticky:true)
    row(addresses(en:true),font:latin-serif,size:10.5pt,pitch:16pt,where:center,below:8pt,sticky:true)
    if has(s("abstract-en")){row([#strong[ABSTRACT]　#s("abstract-en")],font:latin-serif,size:12pt,pitch:18pt)}
    if meta.keywords_en_list.len()>0{
      row([#strong[KEYWORDS]　#meta.keywords_en_list.join(", ")],font:latin-serif,size:12pt,pitch:18pt)
    }
  }
}
