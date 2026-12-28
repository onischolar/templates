#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let filled(x)=x not in (none,"",[],[ ])
  let data(k)=meta.at(k,default:"")
  let section(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let affiliations=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let names=affiliations.map(u=>u.name).filter(filled).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:28mm,right:28mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)

  let display-name(a,english:false)={
    let en=a.at("name_en",default:"")
    if english and filled(en){en}else{a.name}
    if names.len()>1{
      let own=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in names).dedup()
      if own.len()>0{super(own.map(n=>str(names.position(x=>x==n)+1)).join(","))}
    }
    if a.at("corresponding",default:false){super([\*])}
  }
  let affiliation-line(english:false)={
    let output=()
    for (i,n) in names.enumerate(){
      let source=affiliations.find(u=>u.name==n and filled(u.at("name_en",default:"")))
      let item=if english{if source!=none{source.name_en}}else{n}
      if filled(item){output.push(if names.len()>1{[#(i+1). #item]}else{item})}
    }
    output.join(if english{"; "}else{"；"})
  }
  let centered(body,font:zh-serif,size:12pt,weight:"regular",below:6pt,sticky:true)=block(width:100%,above:0pt,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:.5*size,spacing:.5*size,justify:false)
    align(center,body)
  })
  let field-line(label,value,english:false,size:10.5pt)=block(width:100%,above:0pt,below:5.25pt,{
    set text(font:if english{latin-serif}else{zh-serif},size:size)
    set par(first-line-indent:0pt,leading:.5*size,spacing:.5*size,justify:true)
    text(font:if english{latin-serif}else{zh-strong},weight:"bold",label)
    value
  })

  centered(meta.title,font:zh-strong,size:18pt,weight:"bold",below:9pt)
  if authors.len()>0{
    centered(authors.map(a=>display-name(a)).join("　"),size:12pt)
    let org=affiliation-line()
    if filled(org){centered([( #org )],size:10.5pt,sticky:false)}
  }
  if filled(section("abstract")){field-line("摘　要：",section("abstract"))}
  if meta.keywords_list.len()>0{field-line("关键词：",meta.keywords_list.join("；"))}
  let codes=()
  for (k,label) in (("clc","中图分类号："),("document_code","文献标识码："),("article_number","文章编号：")){
    if filled(data(k)){codes.push([#label#data(k)])}
  }
  if codes.len()>0{field-line("",codes.join(h(1em)))}
  // Author metadata is visible only in the named version; no blank labels.
  if not meta.is_blind{
    for (k,label) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","通讯地址："),("received_date","收稿日期：")){
      if filled(data(k)){field-line(label,data(k),size:9pt)}
    }
  }
  if filled(data("title_en")){centered(data("title_en"),font:latin-serif,size:14pt,weight:"bold",below:7pt)}
  if authors.len()>0 and filled(data("title_en")){
    let eng=authors.filter(a=>filled(a.at("name_en",default:"")))
    if eng.len()>0{centered(authors.map(a=>display-name(a,english:true)).join(", "),font:latin-serif,size:11pt)}
    let org=affiliation-line(english:true)
    if filled(org){centered([( #org )],font:latin-serif,size:10.5pt,sticky:false)}
  }
  if filled(section("abstract-en")){field-line("Abstract: ",section("abstract-en"),english:true)}
  if meta.keywords_en_list.len()>0{field-line("Key words: ",meta.keywords_en_list.join("; "),english:true)}

  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()>0{
      let last=n.last()
      if n.len()==1{numbering("一、",last)}
      else if n.len()==2{[(#numbering("一",last))]}
      else if n.len()==3{[#last.]}
      else if n.len()==4{[(#last)]}
      else{numbering("①",last)}
    }
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show: oni-figures
  set math.equation(numbering:"(1)",number-align:end)
  if filled(section("body")){section("body")}
  if filled(section("appendix")){
    let app-label = [附录]
    let app = section("appendix")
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
    app
  }
  if not meta.is_blind and filled(section("acknowledgements")){heading(numbering:none)[致谢];section("acknowledgements")}
  if filled(section("bibliography")){
    heading(numbering:none)[参考文献]
    set par(justify:false)
    render-bib(section("bibliography"),size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)
  }
}
