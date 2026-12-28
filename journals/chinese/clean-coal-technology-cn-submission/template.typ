#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let ok(x)=x not in (none,[],[ ],"",())
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(ok).dedup()
  let translated(u)=all-units.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let no(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(no)
    if ok(name){[#name#if ids.len()>0 or (ok(g("corresponding_name")) and a.name==g("corresponding_name")){super([#ids.join(",")#if ok(g("corresponding_name")) and a.name==g("corresponding_name"){"*"}])}]}
  }).filter(ok).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let list=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>0{[#no(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if list.len()>0{[(#list.join(if en{[；]}else{[；]}))]}
  }
  let ink=black
  let row(c,size:9pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:0pt,sticky:false)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:if size>14pt{7pt}else{13.5pt-size},spacing:5pt,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:18.3mm,top:25mm,bottom:25mm),columns:2,numbering:"1",number-align:center)
  set columns(gutter:9pt)
  set text(font:zh-serif,size:10.3pt,lang:"zh",top-edge:10.3pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.05pt,spacing:5.05pt,justify:true)
  let front={
    row(meta.title,size:19.7pt,font:zh-strong,pos:center,above:6pt,below:12pt,sticky:true)
    row(names(),size:10.6pt,font:zh-fangsong,pos:center,below:5pt,sticky:true)
    row(addresses(),size:7.8pt,pos:center,below:10pt)
    if ok(s("abstract")){row([#text(font:zh-strong)[摘 要：]#s("abstract")],size:10.3pt,font:zh-kai)}
    if meta.keywords_list.len()>0{
      row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:10.3pt,font:zh-kai,above:5pt)
    }
    if ok(g("clc")) or ok(g("document_code")){row([#if ok(g("clc")){[#text(font:zh-strong)[中图分类号：]#g("clc")]}#if ok(g("document_code")){[#h(2em)文献标志码：#g("document_code")]}],size:10.5pt)}
    if not blind and ok(g("doi")){row([DOI：#g("doi")],size:9pt)}
    row(g("title_en"),size:13.7pt,font:latin-serif,weight:"bold",pos:center,above:12pt,below:8pt,sticky:true)
    row(names(en:true),size:10.3pt,font:latin-serif,pos:center,sticky:true)
    row(addresses(en:true),size:7.8pt,font:latin-serif,pos:center,below:10pt)
    if ok(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],size:8.8pt,font:latin-serif)}
    if meta.keywords_en_list.len()>0{
      row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],size:8.8pt,font:latin-serif,above:5pt)
    }
  }
  let notes={
    if not blind{
      if ok(g("received")){row([收稿日期：#g("received")],size:8pt)}
      if ok(g("funding")){row([基金项目：#g("funding")],size:8pt)}
      if ok(g("bio")){row([作者简介：#g("bio")],size:8pt)}
      let contact=g("corresponding")
      if ok(contact){row([通信作者：#contact],size:8pt)}

    }
  }
  if g("front_mode")=="separate"{
    page(columns:1,{
      if ok(notes){place(bottom,scope:"parent",float:true,clearance:8pt,block(width:100%,{
        line(length:38%,stroke:.5pt)
        notes
      }))}
      front
    })
  }else{
    place(top,scope:"parent",float:true,clearance:12pt,block(width:100%,front))
    if ok(notes){place(bottom,scope:"parent",float:true,clearance:8pt,block(width:100%,{
      line(length:38%,stroke:.5pt);notes
    }))}
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(size:11.8pt)
  show heading.where(level:2):set text(size:10.3pt)
  show heading.where(level:3):set text(size:10.3pt,font:zh-kai)
  show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):it=>if it.body in ([引言],[绪论],[前言],[Introduction]){counter(heading).update(0); heading(level:1,numbering:none)[0 #h(.5em)#it.body]} else{it}
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:8.8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:7.8pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  show footnote.entry:set text(size:8pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  if ok(s("body")){s("body")}
  if ok(s("appendix")){
    let app-label = [附录]
    let app = s("appendix")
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
  if not blind and ok(s("acknowledgements")){row([致谢：],font:zh-strong,sticky:true);s("acknowledgements")}
  if ok(s("bibliography")) or slots.at("bib_entries",default:()).len()>0{
    row([参考文献（References）：],size:10.3pt,font:zh-strong,above:6pt,below:6pt,sticky:true)
    {
      set par(justify:false)
      render-bib(s("bibliography"),size:8.8pt,leading:4pt,hanging-indent:2em)
    }
  }
}
