#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let filled(x) = x not in (none, "", [], [ ])
  let value(k) = meta.at(k,default:"")
  let part(k) = slots.at(k,default:none)
  let authors = if meta.is_blind{()}else{meta.authors}
  let units = authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let unit-names = units.map(it=>it.name).filter(filled).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,top:23mm,bottom:22mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  let paragraph(c,size:10.5pt,font:zh-serif,weight:"regular",position:left,keep:false,space:5pt)=block(width:100%,sticky:keep,below:space,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:position==left)
    align(position,c)
  })
  let byline(en:false)=authors.map(a=>{
    let n=a.at("name_en",default:"")
    if en and filled(n){n}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(it=>it.name).filter(x=>x in unit-names).dedup()
    if unit-names.len()>1 and ids.len()>0{super(ids.map(x=>str(unit-names.position(n=>n==x)+1)).join(","))}
    if a.at("corresponding",default:false){super("*")}
  }).join(if en{", "}else{"，"})
  let institutes(en:false)={
    let ls=()
    for (j,n) in unit-names.enumerate(){
      let u=units.find(x=>x.name==n and filled(x.at("name_en",default:"")))
      let name=if en{if u!=none{u.name_en}}else{n}
      if filled(name){ls.push(if unit-names.len()>1{[#(j+1). #name]}else{name})}
    }
    ls.join(if en{"; "}else{"；"})
  }
  paragraph(meta.title,size:18pt,font:zh-strong,position:center,keep:true,space:9pt)
  if filled(value("subtitle")){paragraph([——#value("subtitle")],size:14pt,position:center,keep:true)}
  if authors.len()>0{
    paragraph(byline(),size:12pt,font:zh-kai,position:center,keep:true)
    if filled(institutes()){paragraph([（#institutes()）],size:9pt,position:center,keep:filled(part("abstract")))}
  }
  if filled(part("abstract")){paragraph([#text(font:zh-strong)[摘　要：]#part("abstract")],size:9pt,keep:meta.keywords_list.len()>0)}
  if meta.keywords_list.len()>0{paragraph([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:9pt)}
  if filled(value("clc")){paragraph([中图分类号：#value("clc")],size:9pt,space:8pt)}
  let information=if meta.is_blind{()}else{
    (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系信息：")).filter(x=>filled(value(x.first())))
  }
  if information.len()>0{
    let notes=block(width:100%,{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
      line(length:32%,stroke:.4pt)
      for (k,l) in information{[#text(font:zh-strong)[#l]#value(k)];parbreak()}
    })
    context{if measure(notes,width:170mm).height < 55mm{place(bottom,float:true,clearance:7pt,notes)}else{notes}}
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(size:12pt)
  show heading:set align(left)
  show heading:set block(above:6pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:6pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if filled(part("body")){part("body")}
  if filled(part("appendix")){
    let app-label = [附录]
    let app = part("appendix")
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
  if not meta.is_blind and filled(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  if filled(part("bibliography")){
    paragraph([参考文献：],size:10.5pt,font:zh-strong,keep:true)
    {set par(justify:false);render-bib(part("bibliography"),size:9pt,leading:4pt,entry-spacing:4pt)}
  }
  if filled(value("title_en")) or filled(part("abstract-en")) or meta.keywords_en_list.len()>0{
    if filled(value("title_en")){paragraph(value("title_en"),size:15pt,font:latin-serif,weight:"bold",position:center,keep:true,space:8pt)}
    if authors.len()>0{
      paragraph(byline(en:true),size:11pt,font:latin-serif,position:center,keep:true)
      if filled(institutes(en:true)){paragraph([( #institutes(en:true) )],size:9pt,font:latin-serif,position:center)}
    }
    if filled(part("abstract-en")){paragraph([#strong[Abstract: ]#part("abstract-en")],font:latin-serif,keep:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{paragraph([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
