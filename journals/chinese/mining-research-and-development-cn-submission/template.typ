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
  set footnote(numbering: page-footnotes("①"))
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:parts=>{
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
    if rows.len()>0{rows.join([; #linebreak()])}
  }
  let emails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,bold:false,a:left,sticky:false)=if has(c){
    block(width:100%,sticky:sticky,above:6pt,below:6pt,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:a==left)
      align(a,c)
    })
  }
  let circle(n)=if n>0 and n<=20{str.from-unicode(0x245f+n)}else if n<=35 and n>20{str.from-unicode(0x3251+n - 21)}else if n<=50 and n>35{str.from-unicode(0x32b1+n - 36)}else{str(n)}
  
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let notes=not meta.is_blind and (has(p("funding")) or has(p("received")) or has(p("revised")) or has(p("author_bio")) or has(p("correspondence")) or emails.len()>0)
  row([#meta.title#if notes{[#footnote(numbering:_=>"*",{
    set text(font:zh-serif,size:9pt,weight:"regular")
    if has(p("received")){[收稿日期：#p("received")];parbreak()}
    if has(p("revised")){[修回日期：#p("revised")];parbreak()}
    if has(p("funding")){[基金项目：#p("funding")];parbreak()}
    if has(p("author_bio")){[作者简介：#p("author_bio")];parbreak()}
    if has(p("correspondence")) or emails.len()>0{[通信作者：#p("correspondence")#if emails.len()>0{h(.5em);emails.join("；")}]}
  }) <mrd-metadata-note>]}],size:18pt,font:zh-strong,bold:true,a:center,sticky:true)
  row(names(),size:12pt,a:center,sticky:true)
  if units.len()>0{row([（#addresses()）],size:11pt,a:center,sticky:true)}
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  let items=(if has(p("clc")){[中图分类号：#p("clc")]},if has(p("document_code")){[文献标志码：#p("document_code")]}).filter(has)
  if items.len()>0{row(items.join(h(1em)),size:9pt)}
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  row(p("title_en"),size:14pt,font:latin-serif,bold:true,a:center,sticky:true)
  row(names(en:true),font:latin-serif,size:12pt,a:center,sticky:true)
  row(addresses(en:true),font:latin-serif,size:10.5pt,a:center,sticky:true)
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:"1.1")
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):it=>{
    let intro=it.body in ([引言],[前言])
    if intro{
      block(width:100%,sticky:true,[0 #it.body])
      counter(heading).update(0)
    }
    else{block(width:100%,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}#it.body])}
  }
  show heading.where(level:2):it=>block(width:100%,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}#it.body])
  show heading.where(level:3):it=>block(width:100%,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}#it.body])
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
  if has(s("body")){s("body")}
  if has(s("appendix")){render-appendix(s("appendix"))}
  if not meta.is_blind and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  if has(s("bib_manual")) or has(s("bibliography")){
    row([参考文献(References)：],font:zh-strong,bold:true,sticky:true,size:12pt)
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:6pt,hanging-indent:2em)}
    else if has(s("bib_manual")){render-bib(s("bib_manual"),size:10.5pt,leading:6pt,hanging-indent:2em)}
  }

}
