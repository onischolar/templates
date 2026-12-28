#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let persons=if meta.is_blind{()}else{meta.authors}
  let raw=persons.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=raw.map(a=>a.name).filter(has).dedup()
  let geo=(paper:"a4",margin:(x:25mm,top:25mm,bottom:22mm),numbering:"1",number-align:bottom+center)
  set page(..geo,columns:2)
  set columns(gutter:7mm)
  set document(title:meta.title,author:persons.map(a=>a.name))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.5pt,spacing:4.5pt,justify:true)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  let lineitem(c,fs:9pt,face:zh-serif,weight:"regular",where:left,gap:4pt,sticky:false,style:"normal")=block(width:100%,sticky:sticky,below:gap,{
    set text(font:face,size:fs,weight:weight,style:style)
    set par(first-line-indent:0pt,leading:if fs==9pt{5pt}else{fs*.25},spacing:3pt,justify:where==left)
    align(where,c)
  })
  let author-list(en:false)=persons.map(a=>{
    let tr=a.at("name_en",default:"")
    if en and has(tr){
      let p=tr.split(" ").filter(has)
      if p.len()>1 and a.name.contains(regex("\\p{Han}")){[#upper(p.first()) #p.slice(1).join("-")]}else{tr}
    }else{a.name}
    let idx=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u in units).dedup()
    if units.len()>1 and idx.len()>0{super(idx.map(u=>str(units.position(x=>x==u)+1)).join(","))}
    if a.at("corresponding",default:false){super("*")}
  }).join(if en{", "}else{"，"})
  let unit-lines(en:false)={
    for (i,u) in units.enumerate(){
      let tr=raw.find(a=>a.name==u and has(a.at("name_en",default:"")))
      let name=if en{if tr!=none{tr.name_en}}else{u}
      if has(name){
        lineitem(if units.len()>1{[#(i+1). #name]}else{name},fs:9pt,face:if en{latin-serif}else{zh-serif},style:if en{"italic"}else{"normal"},where:if en{left}else{center},gap:2pt)
      }
    }
  }
  let front()={
    lineitem(meta.title,fs:16pt,face:zh-strong,weight:"bold",where:center,gap:8pt,sticky:true)
    if persons.len()>0{
      lineitem(author-list(),fs:12pt,face:zh-kai,where:center,gap:4pt,sticky:true)
      unit-lines()
    }
    if has(part("abstract")){lineitem([#text(font:zh-strong)[摘 要：]#part("abstract")],sticky:meta.keywords_list.len()>0)}
    if meta.keywords_list.len()>0{lineitem([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")])}
    if has(val("clc")) or has(val("document_code")) or has(val("article_number")){
      lineitem({
        if has(val("clc")){[#text(font:zh-strong)[中图法分类号：]#val("clc")]}
        if has(val("document_code")){h(1em);[#text(font:zh-strong)[文献标识码：]#val("document_code")]}
        if has(val("article_number")){h(1em);[#text(font:zh-strong)[文章编号：]#val("article_number")]}
      },gap:6pt)
    }
    if has(val("title_en")) or has(part("abstract-en")) or meta.keywords_en_list.len()>0{
      if has(val("title_en")){lineitem(val("title_en"),fs:16pt,face:latin-serif,weight:"bold",where:left,gap:5pt,sticky:true)}
      if persons.len()>0{
        lineitem(author-list(en:true),fs:14pt,face:latin-serif,where:left,gap:2pt,sticky:true)
        unit-lines(en:true)
      }
      if has(part("abstract-en")){lineitem([#strong[Abstract: ]#part("abstract-en")],face:latin-serif,sticky:meta.keywords_en_list.len()>0)}
      if meta.keywords_en_list.len()>0{lineitem([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif,gap:6pt)}
    }
  }
  let foot=if meta.is_blind{()}else{(("funding","基金项目："),("author_bio","第1作者简介："),("equal_contribution","同等贡献作者："),("corresponding_info","*通讯作者："),("contact_address","联系方式：")).filter(p=>has(val(p.first())))}
  let hasdates=not meta.is_blind and (has(val("received_date")) or has(val("revised_date")))
  let footer-notes()=block(width:100%,{
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
    line(length:80%,stroke:.5pt)
    if hasdates{
      if has(val("received_date")){[#strong[收稿日期：]#val("received_date")]}
      if has(val("revised_date")){h(2em);[#strong[修回日期：]#val("revised_date")]}
      parbreak()
    }
    for (k,l) in foot{[#strong[#l]#val(k)];parbreak()}
  })
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(font:zh-serif)
  show heading:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show heading:set block(above:7pt,below:7pt,sticky:true)
  show heading:set align(left)
  show heading.where(body:[引言]):set heading(numbering:none)
  show heading.where(body:[引言]):it=>[]
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:5pt,below:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set text(font:zh-serif,size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      block(width:100%,above:3pt,align(center,p.captions))
    }
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:8pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  context{
    let note-present=hasdates or foot.len()>0
    let body=part("body")
    let fh=measure(block(width:100%,front()),width:160mm).height
    let nh=if note-present{measure(footer-notes(),width:77mm).height}else{0pt}
    if not has(body) or fh + nh + 50pt > 250mm{
      set page(..geo,columns:1)
      if note-present and nh < 45mm{place(bottom,float:true,clearance:6pt,footer-notes())}
      front()
      if nh >= 45mm{footer-notes()}
      if has(body){set page(..geo,columns:2);body}
    }else{
      place(top,scope:"parent",float:true,clearance:7pt,block(width:100%,front()))
      if note-present{place(bottom,float:true,clearance:6pt,footer-notes())}
      body
    }
    if has(part("appendix")){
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
    if not meta.is_blind and has(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
    if has(part("bibliography")){
      lineitem([参考文献],fs:10.5pt,face:zh-strong,weight:"bold",sticky:true)
      set par(justify:false)
      render-bib(part("bibliography"),size:9pt,leading:4pt,entry-spacing:4pt)
    }
  }
}
