#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let rec=au.map(a=>a.affiliation_list).flatten()
  let units=rec.map(u=>u.name).filter(has).dedup()
  let tr(u)=rec.find(x=>x.name==u and has(x.at("name_en",default:none)))
  let index(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=au.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let nums=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or tr(u)!=none))
      .dedup().map(index)
    let flag=a.at("corresponding",default:false)
    if has(n){[#n#if units.len() > 1 and nums.len() > 0 or flag {super(nums.join(",") + (if flag{"*"}else{""}))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let rows=units.filter(u=>not en or tr(u)!=none).map(u=>
      [#if units.len()>1{[#index(u). ]}#if en{tr(u).name_en}else{u}])
    if rows.len()>0{[(#rows.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,size:10pt,pitch:16.3pt,font:zh-serif,where:left,weight:"regular",
    above:0pt,below:0pt,indent:0pt,sticky:false,style:"normal")=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt,style:style)
      let ld=calc.max(2pt,pitch - size)
      set par(first-line-indent:indent,leading:ld,spacing:ld,justify:where==left)
      align(where,c)
    })
  }
  let first=if g("first_page").match(regex("^[0-9]+$"))!=none{int(g("first_page"))}else{1}
  let vi=[#if has(g("volume")){[第#g("volume")卷]}#if has(g("serial")){[ 总第#g("serial")期]}]
  let ym=[#if has(g("year")){[#g("year")年]}#if has(g("month")){[#g("month")月]}]
  let short=if has(g("short_title")){g("short_title")}else{meta.title}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:51pt,top:68pt,bottom:45pt),columns:2,header-ascent:10pt,
    header:context{
      set text(font:zh-serif,size:8.5pt)
      let n=first+counter(page).get().first()-1
      if counter(page).get().first()==1{
        grid(columns:(1fr,2fr,1fr),align:(left,center,right),
          [#ym#if has(g("issue")){[ 第#g("issue")期]}#linebreak()#vi],
          [金刚石与磨料磨具工程#linebreak()#text(font:latin-serif)[Diamond & Abrasives Engineering]],
          [#n])
      }else if calc.even(n){
        grid(columns:(1fr,2fr,1fr),align:(left,center,right),[#n],[金刚石与磨料磨具工程],[#if has(g("serial")){[总第#g("serial")期]}])
      }else{
        grid(columns:(1fr,3fr,1fr),align:(left,center,right),vi,short,[#n])
      }
      v(3pt)
      line(length:100%,stroke:.45pt)
    })
  set columns(gutter:13pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.8pt,spacing:5.8pt,justify:true)
  let front={
    row([#meta.title#if named and has(g("funding")){super[\*]}],size:18pt,pitch:27pt,font:zh-strong,weight:"bold",where:center,above:10pt,below:14pt,sticky:true)
    row(names(),size:12pt,pitch:17pt,where:center,below:5pt,sticky:true)
    row(addresses(),where:center,below:16pt,sticky:true)
    pad(x:14pt,{
      if has(s("abstract")){row([#strong[摘要]　#s("abstract")],font:zh-serif)}
      if meta.keywords_list.len()>0{row([#strong[关键词]　#meta.keywords_list.join("；")],font:zh-serif)}
      let marks=(
        if has(g("clc")){[中图分类号：#g("clc")]}else{[]},
        if has(g("document_code")){[文献标志码：#g("document_code")]}else{[]},
        if has(g("article_number")){[文章编号：#g("article_number")]}else{[]}
      ).filter(has)
      if marks.len()>0{row(marks.join(h(1em)))}
      if has(g("doi")){row([#strong[DOI：]#g("doi")])}
      if has(g("received")) or has(g("revised")){
        row([#if has(g("received")){[#strong[收稿日期] #g("received")]}
          #if has(g("revised")){[　#strong[修回日期] #g("revised")]}])
      }
    })
  }
  let notes={
    if named and has(g("funding")){row([\* 基金项目：#g("funding")],size:9pt,pitch:14.25pt)}
  }
  context{
    if measure(front,width:493pt).height+measure(notes,width:493pt).height < 665pt {
      place(top,scope:"parent",float:true,clearance:16.3pt,front)
      if has(notes){place(bottom,scope:"parent",float:true,clearance:12pt,{
        line(length:30%,stroke:.5pt)
        notes
      })}
    }else{
      set page(columns:1)
      front
      if has(notes){line(length:30%,stroke:.5pt);notes}
      pagebreak(weak:true)
    }
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,leading:5.8pt,spacing:5.8pt,justify:false)
  show heading:set block(sticky:true,above:5.8pt,below:5.8pt)
  set footnote(numbering:"1")
  set footnote.entry(clearance:12pt,gap:4pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:12pt,below:12pt)
  set figure(gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  set table(align:left+top,inset:(x:2.5pt,y:2.5pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set math.equation(numbering:"(1)",number-align:end)
  {
    show heading.where(level:1,numbering:"1.1"):h=>if h.body in ([引言],[前言],[绪论],[Introduction]){
      block(height: 0pt)
      counter(heading).update(0)
    }else{h}
    s("body")
  }
  if has(s("appendix")){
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
  if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  if has(s("bibliography")){
    row([参考文献：],size:10.5pt,font:zh-strong,weight:"bold",above:12pt,below:6pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:5.5pt)
  }

  if named and (has(g("first_author")) or has(g("correspondence"))){
    row([作者简介],font:zh-strong,weight:"bold",above:10pt,sticky:true)
    if has(g("first_author")){row([第一作者：#g("first_author")])}
    if has(g("correspondence")){row([通信作者：#g("correspondence")])}
  }
  if has(g("editor")){row([（编辑：#g("editor")）],where:right)}
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    set page(columns:1)
    pagebreak(weak:true)
    row(g("title_en"),size:16pt,pitch:24pt,font:latin-serif,weight:"bold",where:center,below:10pt,sticky:true)
    row(names(en:true),size:11pt,pitch:17pt,font:latin-serif,weight:"bold",where:center,below:5pt,sticky:true)
    row(addresses(en:true),size:10pt,font:latin-serif,where:center,below:10pt,sticky:true)
    if has(s("abstract-en")){row([#strong[Abstract] #s("abstract-en")],font:latin-serif,size:10.5pt,pitch:16pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
