#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let present(x)=x not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let persons=if meta.is_blind{()}else{meta.authors}
  let affiliations=persons.map(a=>a.at("affiliation_list",default:())).flatten()
  let unit-names=affiliations.map(u=>u.name).filter(present).dedup()
  set document(title:meta.title,author:persons.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  set footnote.entry(indent:0pt,gap:3pt,clearance:9pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,gap:5pt,keep:false)=block(width:100%,sticky:keep,below:gap,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:pos==left)
    align(pos,c)
  })
  let pinyin=persons.map(a=>a.at("name_en",default:"")).filter(present).join(", ")
  let byline()=persons.map(a=>a.name).join("　")
  let info()={
    if persons.len() > 0{
      row(byline(),size:12pt,pos:center,keep:true)
      if present(pinyin){row(pinyin,font:latin-serif,pos:center,keep:true)}
      if unit-names.len() > 0{row(unit-names.join("；"),size:9.5pt,pos:center)}
    }
    for (k,l) in (("author_bio","作者简介："),("funding","基金项目："),("corresponding_info","通信作者："),("contact_address","联系方式：")){
      if not meta.is_blind and present(field(k)){row([#strong[#l]#field(k)],size:10pt)}
    }
  }
  if field("output_type")=="author-page"{
    row([作者信息],font:zh-strong,size:16pt,pos:center,gap:10pt)
    row(meta.title,font:zh-strong,size:15pt,pos:center,gap:8pt)
    if present(field("title_en")){row(field("title_en"),font:latin-serif,size:13pt,pos:center)}
    info()
  }else{
    if present(field("column_name")){row(field("column_name"),font:zh-kai)}
    row(meta.title,font:zh-strong,size:18pt,pos:center,gap:9pt,keep:true)
    if present(field("title_en")){row(field("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,gap:7pt,keep:true)}
    if persons.len() > 0{
      row(byline(),size:12pt,pos:center,keep:true)
      if present(pinyin){row(pinyin,font:latin-serif,pos:center,keep:true)}
      if unit-names.len() > 0{row(unit-names.join("；"),size:9.5pt,pos:center)}
    }
    if present(slot("abstract")){row([#strong[摘　要：]#slot("abstract")],keep:meta.keywords_list.len() > 0)}
    if meta.keywords_list.len() > 0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
    let headers=()
    for (k,l) in (("clc","中图分类号："),("document_code","文献标识码："),("article_number","文章编号：")){
      if present(field(k)){headers.push([#strong[#l]#field(k)])}
    }
    if headers.len() > 0{row(headers.join(h(1em)),size:9.5pt)}
    if not meta.is_blind{
      for (k,l) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系方式：")){
        if present(field(k)){row([#strong[#l]#field(k)],size:9.5pt)}
      }
    }
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{numbering("一、",n.last())}
      else if n.len()==2{[（#numbering("一",n.last())）]}
      else if n.len()==3{[#n.last()、]}
      else{[（#n.last()）]}
    })
    show heading:set text(font:zh-strong,size:11pt,weight:"regular")
    show heading.where(level:1):set text(size:12pt)
    show heading:set align(left)
    show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    show heading:set block(above:7pt,below:5pt,sticky:true)
    show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
    set figure(numbering:"1")
    show figure:set block(above:6pt,below:6pt)
    show figure.where(kind:image):set figure(supplement:[图])
    show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(font:zh-serif,size:9.5pt,weight:"bold")
    show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
    show table.cell:set text(font:zh-serif,size:9.5pt)
    show table.cell:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
    show:oni-figures.with(layout:p=>{
      p.words
      if p.kind==table{
        block(width:100%,sticky:true,below:7pt,align(center,p.captions))
        align(center,p.body)
      }else{
        align(center,p.body)
        align(center,p.captions)
      }
      if p.note!=none{block(width:100%,above:3pt,align(left,text(size:9pt,p.note)))}
      p.footnotes
    })
    set math.equation(numbering:"(1)",number-align:end)
    if present(slot("body")){slot("body")}
    if present(slot("appendix")){
      let app-label = [附录]
      let app = slot("appendix")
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
    if not meta.is_blind and present(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
    if present(slot("bibliography")){
      row([参考文献：],font:zh-strong,keep:true)
      {set par(justify:false);render-bib(slot("bibliography"),size:9.5pt,leading:4pt,entry-spacing:4pt)}
    }
    if present(slot("abstract-en")) or meta.keywords_en_list.len() > 0{
      v(8pt)
      if present(slot("abstract-en")){row([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif)}
      if meta.keywords_en_list.len() > 0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
    }
  }
}
