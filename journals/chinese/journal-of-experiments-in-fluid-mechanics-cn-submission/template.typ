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
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let slot(k)=slots.at(k,default:none)
  let param(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let units=aff.map(u=>u.name).filter(has).dedup()
  let pos(u)=str(units.position(v=>v==u)+1)
  let english(u)=aff.find(v=>v.name==u and has(v.at("name_en",default:"")))
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or english(u)!=none)).dedup().map(pos)
    let mark=if a.at("corresponding",default:false){"*"}else{""}
    if has(name){[#name#if ids.len()>0 or mark!=""{super(ids.join(", ")+mark)}]}
  }).filter(has).join(if en{", "}else{"，"})
  let addresses(en:false)=units.filter(u=>not en or english(u)!=none).map(u=>[
    #pos(u). #if en{english(u).name_en}else{u}
  ])
  let email=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let line(c,size:12pt,font:zh-serif,bold:false,a:left,space:4pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:a==left)
      align(a,c)
    })
  }
  line(meta.title,size:18pt,font:zh-strong,bold:true,a:center,space:8pt,sticky:true)
  line(names(),size:12pt,a:center,sticky:true)
  for u in addresses(){line(u,size:10.5pt,a:center,space:1.5pt,sticky:true)}
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if not meta.is_blind and ((param("received"),param("revised"),param("funding"),param("correspondence")).any(has) or email.len()>0){
    footnote(numbering:_=>[],{
      set par(first-line-indent:0pt)
      if has(param("received")) or has(param("revised")){
        [#if has(param("received")){[收稿日期：#param("received")]}#if has(param("received")) and has(param("revised")){h(1em)}#if has(param("revised")){[修订日期：#param("revised")]}]
        parbreak()
      }
      if has(param("funding")){[基金项目：#param("funding")];parbreak()}
      if has(param("correspondence")) or email.len()>0{
        [\* 通信作者：#param("correspondence")#if email.len()>0{h(.5em);[E-mail: #email.join("; ")]}]
      }
    })
    counter(footnote).update(0)
  }
  if has(slot("abstract")){line([#strong[摘要：]#slot("abstract")])}
  if meta.keywords_list.len()>0{line([#strong[关键词：]#meta.keywords_list.join("；")])}
  let fields=(if has(param("clc")){[中图分类号：#param("clc")]},if has(param("document_code")){[文献标志码：#param("document_code")]}).filter(has)
  if fields.len()>0{line(fields.join(h(1.5em)),size:10.5pt)}
  line(param("title_en"),size:15pt,font:latin-serif,bold:true,a:center,space:6pt,sticky:true)
  line(names(en:true),size:12pt,font:latin-serif,a:center,sticky:true)
  for u in addresses(en:true){line(u,size:10.5pt,font:latin-serif,a:center,space:1.5pt,sticky:true)}
  if has(slot("abstract-en")){line([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{line([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set text(font:zh-strong,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt)
  show heading:it=>{
    if it.level==1 and it.body in ([引言],[前言]){
      block(width:100%,above:8pt,below:6pt,sticky:true,[0 #it.body])
      counter(heading).update(0)
    }else{
      block(width:100%,above:8pt,below:6pt,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}#it.body])
    }
  }
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  if has(slot("body")){slot("body")}
  if not meta.is_blind and has(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  if has(slot("appendix")){render-appendix(slot("appendix"))}
  if has(slot("bibliography")) or has(slot("bib_manual")){
    heading(numbering:none)[参考文献：]
    if has(slot("bibliography")){render-bib(slot("bibliography"),size:10.5pt,leading:5pt,hanging-indent:2em)}
    else{render-bib(slot("bib_manual"),size:10.5pt,leading:5pt,hanging-indent:2em)}
  }
  if not meta.is_blind and has(param("author_bio")){
    line([#strong[作者简介：]#param("author_bio")],size:10.5pt,space:6pt)
  }
}
