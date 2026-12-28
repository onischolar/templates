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
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let units=aff.map(a=>a.name).filter(has).dedup()
  let no(u)=str(units.position(v=>v==u)+1)
  let trans(u)=aff.find(a=>a.name==u and has(a.at("name_en",default:none)))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or trans(u)!=none)).dedup().map(no)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let lines=units.filter(u=>not en or trans(u)!=none).map(u=>[#if units.len()>1{[#no(u). ]}#if en{trans(u).name_en}else{u}])
    if lines.len()>0{[#if en{[(#lines.join("; "))]}else{[（#lines.join("；")）]}]}
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let row(c,at:left,size:11pt,font:zh-serif,bold:false,gap:8pt,sticky:false)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(4pt,20pt-size),spacing:8pt,justify:at==left)
      align(at,c)
    })
  }
  row(meta.title,at:center,size:18pt,font:zh-strong,bold:true,gap:10pt,sticky:true)
  if not meta.is_blind and (authors.len()>0 or (p("funding"),p("author_bio"),p("correspondence"),p("phone"),p("email"),p("address")).any(has)){
    let emails=authors.map(a=>a.at("email",default:"")).filter(has).dedup().join("；")
    row([#names()#if has(addresses()) or (p("funding"),p("author_bio"),p("correspondence"),p("phone"),p("email"),p("address"),emails).any(has){
      footnote(numbering:_=>[],{
        if has(addresses()){[作者单位：#addresses()];parbreak()}
        if has(p("funding")){[基金项目：#p("funding")];parbreak()}
        if has(p("author_bio")){[作者简介：#p("author_bio")];parbreak()}
        if has(p("correspondence")){[通信作者：#p("correspondence")];parbreak()}
        if has(p("address")){[通信地址：#p("address")];parbreak()}
        if has(p("phone")){[联系电话：#p("phone")];parbreak()}
        if has(p("email")) or has(emails){[电子信箱：#if has(p("email")){p("email")}else{emails}]}
      })
      counter(footnote).update(0)
    }],at:center,size:12pt,sticky:true)
  }
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  row(p("title_en"),at:center,size:15pt,font:latin-serif,bold:true,sticky:true)
  if authors.len()>0{
    row(names(en:true),at:center,font:latin-serif,sticky:true)
    row(addresses(en:true),at:center,font:latin-serif,sticky:true)
  }
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    if a.len()<=3{numbering("1.1",..a)}
    else if a.len()==4{numbering("（1）",a.last())}
    else{numbering("①",a.last())}
  })
  show heading:set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:it=>block(width:100%,sticky:true,above:8pt,below:8pt,[
    #if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}
    #it.body
  ])
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(width:100%,above:8pt,below:8pt)
  show figure.caption:set text(size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){s("body")}
  if has(p("ethics")){row([#strong[伦理审批：]#p("ethics")])}
  if not meta.is_blind and has(p("conflict")){row([#strong[利益冲突：]#p("conflict")])}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if has(s("bib_manual")) or has(s("bibliography")){
    block(sticky:true,row(strong[参考文献：]))
    if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{s("bib_manual")}
    else if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:5pt,hanging-indent:2em)}
  }
  if has(s("appendix")){
    render-appendix(s("appendix"))
  }
}
