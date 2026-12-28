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
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  let row(c,size:12pt,font:zh-serif,bold:false,a:left,indent:0pt,sticky:false)=if has(c){
    block(width:100%,above:6pt,below:6pt,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:(amount:indent,all:true),leading:size*.25,spacing:size*.25,justify:a==left)
      if a==left{c}else{align(a,c)}
    })
  }
  let circle(n)=if n>0 and n<=20{str.from-unicode(0x245f+n)}else if n>20 and n<=35{str.from-unicode(0x3251+n - 21)}else if n>35 and n<=50{str.from-unicode(0x32b1+n - 36)}else{numbering("(1)",n)}
  set footnote.entry(indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:1em,leading:2.25pt,spacing:2.25pt,justify:true)
  row(meta.title,size:18pt,font:zh-strong,bold:true,a:center,sticky:true)
  if has(p("subtitle")){row([——#p("subtitle")],size:14pt,font:zh-kai,a:center,sticky:true)}
  if has(s("abstract")){row([#h(2em)#strong[【摘要】]#h(.5em)#s("abstract")],size:9pt)}
  if meta.keywords_list.len()>0{row([#h(2em)#strong[【关键词】]#h(.5em)#meta.keywords_list.join("；")],size:9pt)}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  })
  show heading:set text(font:zh-kai,size:12pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-sans,size:15pt,weight:"regular")
  show heading.where(level:2):set text(font:zh-kai,size:14pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show heading:it=>block(width:100%,above:6pt,below:3pt,sticky:true,[
    #h(2em)
    #if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}
    #it.body
  ])
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:9pt,font:zh-serif)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  if has(s("body")){s("body")}
  if has(s("appendix")){render-appendix(s("appendix"))}
  if has(s("bib_manual")){s("bib_manual")}
  if has(p("title_en")) or has(p("subtitle_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    row(p("title_en"),size:14pt,font:latin-serif,bold:true,a:center,sticky:true)
    if has(p("subtitle_en")){row([——#p("subtitle_en")],size:12pt,font:latin-serif,bold:true,a:center,sticky:true)}
    if has(s("abstract-en")){row([#h(2em)#strong[Abstract: ]#s("abstract-en")],size:9pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#h(2em)#strong[Key words: ]#meta.keywords_en_list.join("; ")],size:9pt,font:latin-serif)}
  }
  // 2026 submission instructions require identifying details on a separate, non-reviewed sheet.
  if not meta.is_blind and (authors.len()>0 or (p("author_bio"),p("contact"),p("funding"),s("acknowledgements")).any(has)){
    if has(s("body")){pagebreak(weak:true)}
    set page(numbering:none)
    row([作者信息（此页不列入评审）],size:14pt,font:zh-strong,bold:true,a:center,sticky:true)
    row(meta.title,size:14pt,a:center,sticky:true)
    for a in authors{
      row(a.name,font:zh-strong,bold:true)
      if has(a.at("name_en",default:"")){row(a.name_en,font:latin-serif)}
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      if units.len()>0{row([工作单位：#units.join("；")])}
      let eu=a.affiliation_list.map(u=>u.at("name_en",default:"")).filter(has).dedup()
      if eu.len()>0{row([英文单位：#eu.join("; ")],font:zh-serif)}
      if has(a.at("email",default:"")){row([电子邮箱：#a.email])}
    }
    if has(p("author_bio")){row([作者简介：#p("author_bio")])}
    if has(p("contact")){row([联系方式：#p("contact")])}
    if has(p("funding")){row([基金项目：#p("funding")])}
    if has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  }
}
