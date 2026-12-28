#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(translated:(image:[Fig.],table:[Tab.]),layout:parts=>{
    let captions=block(width:100%,sticky:parts.above,align(center,[#parts.words#parts.captions]))
    if parts.above{captions;parts.body}else{parts.body;captions}
    if parts.note!=none{block(width:100%,above:3pt,align(left,parts.note))}
    parts.footnotes
  })
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(has).dedup()
  let number(u)=str(units.position(v=>v==u)+1)
  let eng(u)=all-units.find(v=>v.name==u and has(v.at("name_en",default:"")))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or eng(u)!=none)).dedup().map(number)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(has).join(if en{", "}else{h(1em)})
  let addresses(en:false)={
    let rows=units.filter(u=>not en or eng(u)!=none).map(u=>[
      #if units.len()>1{[#number(u). ]}
      #if en{eng(u).name_en}else{u}
    ])
    if rows.len()>0{rows.join("；")}
  }
  let emails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:90.7pt,right:93.55pt,top:113.4pt,bottom:113.4pt))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.15pt,spacing:3.15pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,bold:false,a:left,sticky:false)=if has(c){
    block(width:100%,sticky:sticky,above:6pt,below:6pt,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(3.15pt,13.65pt-size),spacing:3.15pt,justify:a==left)
      align(a,c)
    })
  }
  set par.line(numbering:"1",number-align:right,number-margin:left,number-clearance:8pt)
  if not meta.is_blind{
    if has(p("funding")){row([基金项目：#p("funding")])}
    if has(p("author_bio")){row([作者简介：#p("author_bio")])}
    if has(p("correspondence")) or emails.len()>0{row([通信作者：#p("correspondence")#if emails.len()>0{h(.5em);emails.join("；")}])}
  }
  row(meta.title,size:15pt,font:zh-strong,bold:true,a:center,sticky:true)
  row(names(),font:zh-kai,size:12pt,a:center,sticky:true)
  if units.len()>0{row([（#addresses()）],a:center,sticky:true)}
  if has(s("abstract")){row([#strong[摘 要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  let items=(if has(p("clc")){[中图分类号：#p("clc")]},if has(p("document_code")){[文献标志码：#p("document_code")]},if has(p("article_number")){[文章编号：#p("article_number")]}).filter(has)
  if items.len()>0{row(items.join(h(1em)),size:9pt)}
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set heading(numbering:"1.1")
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-kai,size:12pt)
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt,leading:3.15pt,spacing:3.15pt,justify:false)
  show heading.where(level:1).or(heading.where(level:2)):set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):it=>{
    let intro=it.body in ([引言],[前言])
    if intro{counter(heading).update(0)}else{block(width:100%,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}#it.body])}
  }
  show heading.where(level:2):it=>block(width:100%,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}#it.body])
  show heading.where(level:3):it=>[#text(font:zh-kai,size:12pt)[#if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}#it.body]#h(1em)]
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){oni-run-in-headings(s("body"),levels:(3,))}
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
    oni-run-in-headings(app,levels:(3,))
  }
  if not meta.is_blind and has(s("acknowledgements")){row([志谢：#s("acknowledgements")])}
  let manual=s("bib_manual")
  let refs=slots.at("bib_entries",default:())
  if has(manual) or refs.len()>0{
    row([参考文献],font:zh-strong,bold:true,sticky:true,size:12pt)
    if has(manual){render-bib(manual,size:10.5pt,leading:3.15pt,hanging-indent:1em)}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      render-bib(oni-bib-default(mode:"hanging",entries:slots.bib_entries),size:10.5pt,leading:3.15pt,hanging-indent:1em)
    }else{
      let ordered=refs.filter(e=>e.lang=="zh").sorted(key:e=>e.order)+refs.filter(e=>e.lang!="zh").sorted(key:e=>e.order)
      if ordered.len()>0{render-bib(oni-bib-default(mode:"hanging",entries:ordered),size:10.5pt,leading:3.15pt,hanging-indent:1em)}
    }
  }
  row(p("title_en"),size:14pt,font:latin-serif,bold:true,a:center,sticky:true)
  row(names(en:true),font:latin-serif,size:12pt,a:center,sticky:true)
  row(addresses(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
}
