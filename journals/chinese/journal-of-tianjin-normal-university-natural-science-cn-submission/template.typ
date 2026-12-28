#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let people=if meta.is_blind{()}else{meta.authors}
  let all-units=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=all-units.map(a=>a.name).filter(has).dedup()
  let page-geometry=(paper:"a4",margin:(x:27.5mm,y:25mm),numbering:"1",number-align:bottom+center)
  set page(..page-geometry,columns:2)
  set columns(gutter:5mm)
  set document(title:meta.title,author:people.map(a=>a.name))
  set text(font:zh-serif,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:4pt,spacing:4pt,justify:true)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  let section-line(c,fs:9pt,face:zh-serif,weight:"regular",where:left,gap:4pt,sticky:false)=block(width:100%,below:gap,sticky:sticky,{
    set text(font:face,size:fs,weight:weight)
    set par(first-line-indent:0pt,leading:fs*.35,spacing:fs*.35,justify:where==left)
    align(where,c)
  })
  let authors(en:false)=people.map(a=>{
    let en-name=a.at("name_en",default:"")
    if en and has(en-name){
      let words=en-name.split(" ").filter(has)
      if a.name.contains(regex("\\p{Han}")) and words.len()>1{[#upper(words.first()) #words.slice(1).join("-")]}else{en-name}
    }else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(x=>x in units).dedup()
    if units.len()>1 and ids.len()>0{super(ids.map(u=>str(units.position(x=>x==u)+1)).join(","))}
    if a.at("corresponding",default:false){super("*")}
  }).join(if en{", "}else{"，"})
  let affiliations(en:false)={
    let out=()
    for (i,u) in units.enumerate(){
      let a=all-units.find(x=>x.name==u and has(x.at("name_en",default:"")))
      let org=if en{if a!=none{a.name_en}}else{u}
      if has(org){out.push(if units.len()>1{[#(i+1). #org]}else{org})}
    }
    out.join(if en{"; "}else{"；"})
  }
  let front()={
    section-line(meta.title,fs:18pt,face:zh-strong,weight:"bold",where:center,gap:9pt,sticky:true)
    if people.len()>0{
      section-line(authors(),fs:12pt,face:zh-kai,where:center,gap:5pt,sticky:true)
      if units.len()>0{section-line([（#affiliations()）],where:center,gap:7pt,sticky:has(part("abstract")))}
    }
    if has(part("abstract")){section-line([#strong[摘　要：]#part("abstract")],fs:9.5pt,sticky:meta.keywords_list.len()>0)}
    if meta.keywords_list.len()>0{section-line([#strong[关键词：]#meta.keywords_list.join("；")])}
    if has(val("clc")) or has(val("document_code")){
      section-line({
        if has(val("clc")){[中图分类号：#val("clc")]}
        if has(val("document_code")){h(2em);[文献标志码：#val("document_code")]}
      },gap:8pt)
    }
    if has(val("title_en")) or has(part("abstract-en")) or meta.keywords_en_list.len()>0{
      if has(val("title_en")){section-line(val("title_en"),fs:13pt,face:latin-serif,weight:"bold",where:center,gap:6pt,sticky:true)}
      if people.len()>0{
        section-line(authors(en:true),fs:10.5pt,face:latin-serif,where:center,sticky:true)
        let en-org=affiliations(en:true)
        if has(en-org){section-line([(#en-org)],fs:9pt,face:latin-serif,where:center,sticky:has(part("abstract-en")))}
      }
      if has(part("abstract-en")){section-line([#strong[Abstract: ]#part("abstract-en")],face:latin-serif,sticky:meta.keywords_en_list.len()>0)}
      if meta.keywords_en_list.len()>0{section-line([#strong[Key words: ]#meta.keywords_en_list.join("; ")],face:latin-serif,gap:9pt)}
    }
  }
  let notes=if meta.is_blind{()}else{(("received_date","收稿日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系方式：")).filter(p=>has(val(p.first())))}
  let footer-notes()=block(width:100%,{
    set text(font:zh-serif,size:8pt)
    set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt,justify:false)
    line(length:80%,stroke:.5pt)
    for (k,l) in notes{[#strong[#l]#val(k)];parbreak()}
  })
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:7pt,below:7pt,sticky:true)
  show heading:set align(left)
  // Research articles begin with an unheaded introduction.
  show heading.where(body:[引言]):set heading(numbering:none)
  show heading.where(body:[引言]):it=>[]
  show heading.where(body:[前言]):set heading(numbering:none)
  show heading.where(body:[前言]):it=>[]
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:5pt,below:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:8pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set text(font:zh-serif,size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]),layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:8pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  context{
    let body=part("body")
    let fh=measure(block(width:100%,front()),width:155mm).height
    let nh=if notes.len()>0{measure(footer-notes(),width:75mm).height}else{0pt}
    if not has(body) or fh+nh+50pt>247mm{
      set page(..page-geometry,columns:1)
      if notes.len()>0 and nh < 45mm{place(bottom,float:true,clearance:7pt,footer-notes())}
      front()
      if nh>=45mm{footer-notes()}
      if has(body){set page(..page-geometry,columns:2);body}
    }else{
      place(top,float:true,scope:"parent",clearance:7pt,block(width:100%,front()))
      if notes.len()>0{place(bottom,float:true,clearance:7pt,footer-notes())}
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
      section-line([参考文献：],fs:10.5pt,face:zh-strong,weight:"bold",sticky:true)
      set par(justify:false)
      render-bib(part("bibliography"),size:9pt,leading:3pt,entry-spacing:3pt)
    }
  }
}
