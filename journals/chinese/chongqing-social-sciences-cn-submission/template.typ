#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  let filled(x)=x not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let persons=if meta.is_blind{()}else{meta.authors}
  let units=persons.map(a=>a.at("affiliation_list",default:())).flatten()
  let unit-names=units.map(a=>a.name).filter(filled).dedup()
  set document(title:meta.title,author:persons.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote(numbering:"①")
  set footnote.entry(indent:0pt,gap:3pt,clearance:9pt,separator:line(length:30%,stroke:.5pt))
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let label(c,sz:11pt,font:zh-serif,weight:"regular",where:left,gap:5pt,keep:false)=block(width:100%,sticky:keep,below:gap,{
    set text(font:font,size:sz,weight:weight)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:where==left)
    align(where,c)
  })
  let author-names(en:false)=persons.map(a=>{
    let p=a.at("name_en",default:"")
    if en and filled(p){p}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in unit-names).dedup()
    if unit-names.len() > 1 and ids.len() > 0{super(ids.map(n=>str(unit-names.position(x=>x==n)+1)).join(","))}
  }).join(if en{", "}else{"　"})
  let affiliations(en:false)={
    let result=()
    for (i,u) in unit-names.enumerate(){
      let a=units.find(x=>x.name==u and filled(x.at("name_en",default:"")))
      let v=if en{if a!=none{a.name_en}}else{u}
      if filled(v){result.push(if unit-names.len() > 1{[#(i+1). #v]}else{v})}
    }
    result.join(if en{"; "}else{"；"})
  }
  label(meta.title,font:zh-strong,sz:19pt,where:center,gap:9pt,keep:true)
  if persons.len() > 0{
    label(author-names(),sz:13pt,where:center,keep:true)
    if filled(affiliations()){label([（#affiliations()）],sz:10.5pt,where:center,keep:filled(slot("abstract")))}
  }
  if filled(slot("abstract")){label([#strong[摘要：]#slot("abstract")],keep:meta.keywords_list.len()>0)}
  if meta.keywords_list.len() > 0{label([#strong[关键词：]#meta.keywords_list.join("；")])}
  if not meta.is_blind and filled(field("funding")){label([#strong[基金项目：]#field("funding")])}
  let values=()
  for (k,l) in (("clc","中图分类号"),("article_number","文章编号"),("document_code","文献标识码"),("doi","DOI编码")){
    if filled(field(k)){values.push([#strong("[" + l + "]") #field(k)])}
  }
  if values.len() > 0{
    label(values.join(h(1.5em)),sz:9.5pt)
  }
  let details=if meta.is_blind{()}else{
    (("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联络方式：")).filter(x=>filled(field(x.first())))
  }
  if details.len() > 0{
    let foot=block(width:100%,{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      line(length:30%,stroke:.5pt)
      for (k,l) in details{[#strong[#l]#field(k)];parbreak()}
    })
    context{if measure(foot,width:160mm).height < 55mm{place(bottom,float:true,clearance:8pt,foot)}else{foot}}
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{numbering("1.",n.last())}
    else{[（#n.last()）]}
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"regular")
  show heading.where(level:1):set text(size:13pt)
  show heading:set align(left)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:7pt,below:6pt,sticky:true)
  show heading.where(body:[引言]):set heading(numbering:none)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show table.cell:set text(font:zh-serif,size:10.5pt)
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
  if filled(slot("body")){slot("body")}
  if filled(slot("appendix")){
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
  if not meta.is_blind and filled(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  if filled(slot("bibliography")){
    label([参考文献],font:zh-strong,keep:true)
    {set par(justify:false);render-bib(slot("bibliography"),size:10.5pt,leading:4pt,entry-spacing:4pt)}
  }
  if filled(field("title_en")) or filled(slot("abstract-en")) or meta.keywords_en_list.len() > 0{
    v(8pt)
    if filled(field("title_en")){label(field("title_en"),font:latin-serif,sz:14pt,weight:"bold",where:center,keep:true)}
    if persons.len() > 0{
      label(author-names(en:true),font:latin-serif,where:center,keep:true)
      if filled(affiliations(en:true)){label([( #affiliations(en:true) )],font:latin-serif,sz:9.5pt,where:center,keep:filled(slot("abstract-en")))}
    }
    if filled(slot("abstract-en")){label([#strong[Abstract: ]#slot("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len() > 0{label([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
