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
  set footnote(numbering: page-footnotes("①"))
  let has(x)=x not in (none,"",[],[ ])
  let value(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let units=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let names=units.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:24mm,y:24mm),numbering:"· 1 ·",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.5pt,spacing:3.5pt,justify:true)
  
  set footnote.entry(indent:0pt,gap:2.5pt,clearance:8pt,separator:line(length:30%,stroke:.5pt))
  show footnote.entry:set text(size:8.5pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  let item(c,font:zh-serif,size:10.5pt,weight:"regular",where:left,gap:4pt,keep:false)=block(width:100%,sticky:keep,below:gap,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:where==left)
    align(where,c)
  })
  let author-line(en:false)=authors.map(a=>{
    let e=a.at("name_en",default:"")
    if en and has(e){e}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in names).dedup()
    if names.len() > 1 and ids.len() > 0{super(ids.map(n=>str(names.position(x=>x==n)+1)).join(","))}
  }).join(if en{", "}else{"　"})
  let unit-line(en:false)={
    let entries=()
    for (i,n) in names.enumerate(){
      let u=units.find(x=>x.name==n and has(x.at("name_en",default:"")))
      let v=if en{if u!=none{u.name_en}}else{n}
      if has(v){entries.push(if names.len() > 1{[#(i+1). #v]}else{v})}
    }
    entries.join(if en{"; "}else{"；"})
  }
  item(meta.title,font:zh-strong,size:18pt,where:center,gap:9pt,keep:true)
  if authors.len() > 0{
    item(author-line(),font:zh-serif,size:12pt,where:center,keep:true)
    if has(unit-line()){item([（#unit-line()）],size:9pt,where:center,gap:7pt)}
  }
  if has(part("abstract")){item([#strong[摘　要：]#part("abstract")],font:zh-kai)}
  if meta.keywords_list.len() > 0{item([#strong[关键词：]#meta.keywords_list.join("；")])}
  let classification=()
  for (k,label) in (("clc","中图分类号："),("document_code","文献标识码："),("article_number","文章编号：")){
    if has(value(k)){classification.push([#strong[#label]#value(k)])}
  }
  if classification.len() > 0{item(classification.join(h(1em)),size:9pt)}
  if has(value("doi")){item([DOI：#value("doi")],size:9pt)}
  let first-notes=if meta.is_blind{()}else{
    (("received_date","收稿日期："),("author_bio","作者简介："),("funding","基金项目："),("corresponding_info","通信作者："),("contact_address","联系信息：")).filter(x=>has(value(x.first())))
  }
  if first-notes.len() > 0{
    let note=block(width:100%,{
      line(length:30%,stroke:.5pt)
      set text(font:zh-serif,size:8.5pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      for (k,label) in first-notes{[#strong[#label]#value(k)];parbreak()}
    })
    context{if measure(note,width:162mm).height < 50mm{place(bottom,float:true,clearance:8pt,note)}else{note}}
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{numbering("1.",n.last())}
    else{[（#n.last()）]}
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading:set align(left)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show heading:set block(above:5pt,below:4pt,sticky:true)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:8pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if has(part("body")){part("body")}
  if has(part("appendix")){render-appendix(part("appendix"))}
  if not meta.is_blind and has(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  if has(part("bibliography")){
    item([参考文献],font:zh-strong,where:center,keep:true)
    {set par(justify:false);render-bib(part("bibliography"),size:9pt,leading:3.5pt,entry-spacing:3.5pt)}
  }
  if has(value("title_en")) or has(part("abstract-en")) or meta.keywords_en_list.len() > 0{
    v(8pt)
    if has(value("title_en")){item(value("title_en"),font:latin-serif,size:13pt,weight:"bold",where:center,keep:true)}
    if authors.len() > 0{
      item(author-line(en:true),font:latin-serif,where:center,keep:true)
      if has(unit-line(en:true)){item([( #unit-line(en:true) )],font:latin-serif,size:9pt,where:center)}
    }
    if has(part("abstract-en")){item([#strong[Abstract: ]#part("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len() > 0{item([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
