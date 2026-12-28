#import "/__oni__/prelude.typ": *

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
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  let emit-auto = other-style and slots.bib_entries.len()>0
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let p(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:27mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
    align(pos,c)
  })
  if signed and (authors.len()>0 or ("author_bio","degree_school","address","correspondence","funding").any(k=>has(p(k)))){
    row([作者信息],size:16pt,font:zh-strong,weight:"bold",pos:center,below:12pt,sticky:true)
    row(meta.title,size:14pt,weight:"bold",pos:center,below:12pt)
    for a in authors{
      row([#strong[姓名：]#a.name])
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      if units.len()>0{row([#strong[工作单位：]#units.join("；")])}
      if has(a.at("email",default:none)){row([#strong[电子邮箱：]#a.email])}
    }
    for (k,l) in (("author_bio","作者简介"),("degree_school","学位院校"),("address","通信地址"),("correspondence","联系方式"),("funding","基金项目")){
      if has(p(k)){row([#strong[#l：]#p(k)])}
    }
    pagebreak()
  }
  set footnote.entry(separator:line(length:33%,stroke:.5pt),gap:4pt,clearance:9pt)
  show footnote.entry:set text(font:zh-serif,size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:it=>{show super:s=>s.body;it}
  row(meta.title,size:18pt,weight:"bold",pos:center,below:12pt,sticky:true)
  if has(s("abstract")){row([#strong[内容提要：]#s("abstract")],size:11pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],size:11pt,below:12pt)}
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.25pt,justify:false)
  s("body")
  if signed and has(s("acknowledgements")){row([致谢],weight:"bold",sticky:true);s("acknowledgements")}
  if has(s("appendix")){render-appendix(s("appendix"))}
  if has(p("statement")){row([#strong[声明：]#p("statement")])}
  let manual=slots.at("bib_manual",default:none)
  if emit-auto{parbreak();slots.at("bibliography",default:none)}else if manual not in (none,[],[ ]){footnote(manual)}
  {
    set text(font:latin-serif,lang:"en")
    if has(p("title_en")){row(p("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:10pt,sticky:true)}
    if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:11pt,sticky:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt,sticky:meta.keywords_en_list.len()>0)}
  }
}
