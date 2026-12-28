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
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let units=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(has).dedup()
  let names=authors.map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(v=>v==u)+1))
    [#a.name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
  }).join(h(1em))
  let emails=authors.map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let row(c,size:12pt,font:zh-serif,bold:false,a:left,sticky:false)=if has(c){
    block(width:100%,above:8pt,below:8pt,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(4pt,20pt-size),spacing:8pt,justify:a==left)
      align(a,c)
    })
  }
  let circle(n)=if n>0 and n<=20{str.from-unicode(0x245f+n)}else if n>20 and n<=35{str.from-unicode(0x3251+n - 21)}else if n>35 and n<=50{str.from-unicode(0x32b1+n - 36)}else{numbering("(1)",n)}
  
  show footnote.entry:set text(size:10.5pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let metadata-note=not meta.is_blind and (has(p("funding")) or has(p("author_bio")) or has(p("contact")) or has(p("phone")) or has(p("email")) or emails.len()>0)
  row([#meta.title#if metadata-note{[#footnote(numbering:_=>[],{
    if has(p("funding")){[基金项目：#p("funding")];parbreak()}
    if has(p("author_bio")){[作者简介：#p("author_bio")];parbreak()}
    if has(p("contact")){[通信地址及邮编：#p("contact")];parbreak()}
    if has(p("phone")){[联系电话：#p("phone")];parbreak()}
    if has(p("email")) or emails.len()>0{[电子邮箱：#if has(p("email")){p("email")}else{emails.join("；")}]}
  }) <tax-meta-note>]}],size:18pt,font:zh-strong,bold:true,a:center,sticky:true)
  if authors.len()>0{row(names,a:center,sticky:units.len()>0)}
  if units.len()>0{
    let addresses=units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u])
    row([（#addresses.join("；")）],size:11pt,a:center,sticky:true)
  }
  row(p("title_en"),size:14pt,font:latin-serif,bold:true,a:center,sticky:true)
  if has(s("abstract")){row([#strong[摘　要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:8pt,below:8pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献],font:zh-strong,bold:true,sticky:true)
    let manual=slots.at("bib_manual",default:none)
    if has(manual) and not has(s("bibliography")){render-bib(manual,size:10.5pt,leading:5pt)}
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:5pt)}
  }
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  if has(s("appendix")){render-appendix(s("appendix"))}
}
