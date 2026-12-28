#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:))={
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
  let nonempty(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let item(k)=slots.at(k,default:none)
  let writers=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:writers.map(a=>a.name))
  set page(paper:"a4",margin:(x:25.4mm,y:25.4mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  // Determine the page of the original body anchor, rather than the rendered note.
  set footnote.entry(separator:line(length:28%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let lineblock(c,font:zh-serif,size:11pt,w:"regular",pos:left,after:7pt,keep:false)=block(width:100%,below:after,sticky:keep,{
    set text(font:font,size:size,weight:w)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
    align(pos,c)
  })
  lineblock(meta.title,font:zh-strong,size:22pt,w:"bold",pos:center,after:13pt,keep:writers.len()>0 or nonempty(val("subtitle")))
  if nonempty(val("subtitle")){lineblock([——#val("subtitle")],size:15pt,pos:center,keep:writers.len()>0)}
  if writers.len()>0{lineblock(writers.map(a=>a.name).join("　"),font:zh-kai,size:14pt,pos:center,after:12pt)}
  if nonempty(item("abstract")){lineblock([#strong[摘要：]#item("abstract")])}
  if meta.keywords_list.len()>0{lineblock([#strong[关键词：]#meta.keywords_list.join("；")],after:12pt)}
  if not meta.is_blind{
    let fields=()
    for a in writers{
      let units=a.at("affiliation_list",default:()).map(x=>x.name).filter(nonempty)
      if units.len()>0{fields.push([#a.name：#units.join("；")])}
    }
    for(k,l) in (("author_bio","作者简介："),("funding","基金项目："),("contact_address","联系方式："),("corresponding_info","通信作者："),("contribution","作者贡献：")){
      if nonempty(val(k)){fields.push([#l#val(k)])}
    }
    if fields.len()>0{lineblock(fields.join(linebreak()),size:10.5pt)}
  }
  set heading(numbering:(..ns)=>{
    let a=ns.pos().last()
    if ns.pos().len()==1{numbering("一、",a)}
    else if ns.pos().len()==2{[（#numbering("一",a)）]}
    else if ns.pos().len()==3{numbering("1.",a)}
    else{[(#a)]}
  })
  show heading:set text(font:zh-strong,size:13pt)
  show heading.where(level:1):set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:9pt,below:7pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set block(inset:(left:2em))
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:4pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if nonempty(item("body")){item("body")}
  if nonempty(item("appendix")){render-appendix(item("appendix"))}
  if not meta.is_blind and nonempty(item("acknowledgements")){heading(numbering:none)[致谢];item("acknowledgements")}
  if nonempty(item("bib_manual")){lineblock([补充参考文献],font:zh-strong,keep:true);item("bib_manual")}
  if nonempty(val("title_en")) or nonempty(item("abstract-en")) or meta.keywords_en_list.len()>0 or writers.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){
    if nonempty(val("title_en")){lineblock(val("title_en"),font:latin-serif,size:14pt,w:"bold",pos:center,keep:writers.len()>0)}
    if writers.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){lineblock(writers.map(oni-a => oni-a.at("name_en", default: "")).filter(oni-name => oni-name not in (none, "")).join(", "),font:latin-serif,pos:center)}
    if nonempty(item("abstract-en")){lineblock([#strong[Abstract: ]#item("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{lineblock([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
