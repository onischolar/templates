#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("conflict","anonymous_conflict"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  show:oni-academic-defaults.with(continued:(none,"续表","续表"))
  show:oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  let id(u)=str(units.position(v=>v==u)+1)
  let english(u)=all.find(v=>v.name==u and has(v.at("name_en",default:"")))
  let names(trans:false)=authors.map(a=>{
    let n=a.at(if trans{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(v=>v in units and (not trans or english(v)!=none)).dedup().map(id)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(has).join(if trans{", "}else{"　"})
  let addr(trans:false)=units.filter(u=>not trans or english(u)!=none).map(u=>[#if units.len()>1{[#id(u). ]}#if trans{english(u).name_en}else{u}])
  let mails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:37mm,bottom:20mm,left:20mm,right:20mm),numbering:"1",number-align:center,columns:1)
  set columns(gutter:30.4pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let row(c,size:9pt,font:zh-serif,bold:false,a:left,sticky:false,space:6pt,linelead:auto)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:if linelead==auto{calc.max(3pt,14pt - size)}else{linelead},spacing:3pt,justify:a==left and not bold)
      if a==left{c}else{align(a,c)}
    })
  }
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  let front={
    row(meta.title,size:26pt,font:zh-fangsong,bold:true,a:center,sticky:true,linelead:5.1pt)
    if has(p("subtitle")){row([——#p("subtitle")],size:18pt,font:zh-fangsong,a:center,sticky:true)}
    row(names(),font:zh-kai,size:16pt,a:center,sticky:units.len()>0)
    let u=addr()
    if u.len()>0{row([(#u.join("；"))],size:9pt,font:zh-fangsong,a:center,sticky:true)}
    if has(s("abstract")){row([#text(font:zh-sans,weight:"bold")[摘要：]#s("abstract")],size:9pt,font:zh-kai)}
    if meta.keywords_list.len()>0{row([#text(font:zh-sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")],font:zh-kai,size:9pt)}
    if has(p("clc")) or has(p("document_code")) or has(p("doi")){
      row([#if has(p("clc")){[中图分类号：#p("clc")]}#if has(p("document_code")){h(2em);[文献标识码：#p("document_code")]}#if has(p("doi")){h(2em);[DOI：#p("doi")]}],size:9pt)
    }
    row(p("title_en"),size:14pt,font:latin-serif,bold:true,a:center,sticky:true,linelead:5.1pt)
    if has(p("subtitle_en")){row([— #p("subtitle_en")],size:10pt,font:latin-serif,a:center,sticky:true)}
    row(names(trans:true),font:latin-serif,size:10.5pt,a:center,sticky:true)
    let eu=addr(trans:true)
    if eu.len()>0{row(emph([(#eu.join("; "))]),size:9pt,font:latin-serif,a:center,sticky:true)}
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:10.5pt,sticky:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  }
  front
  if not meta.is_blind and (has(p("received")) or has(p("revised")) or has(p("accepted")) or has(p("funding")) or has(p("author_bio")) or has(p("correspondence")) or mails.len()>0){
    footnote(numbering:_=>[],{
      if has(p("received")) or has(p("revised")) or has(p("accepted")){
        [#if has(p("received")){[收稿日期：#p("received")]}#if has(p("revised")){if has(p("received")){[；]};[修回日期：#p("revised")]}#if has(p("accepted")){if has(p("received")) or has(p("revised")){[；]};[接受日期：#p("accepted")]}]
        parbreak()
      }
      if has(p("funding")){[基金项目：#p("funding")];parbreak()}
      if has(p("author_bio")){[作者简介：#p("author_bio")];parbreak()}
      if (has(p("correspondence")) and p("correspondence")!=p("author_bio")) or mails.len()>0{[通信作者：#p("correspondence")#if mails.len()>0{[ E-mail: #mails.join("; ")]}]}
    })
    counter(footnote).update(0)
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-sans,size:12pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-kai,size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  show heading:it=>{
    let intro=it.level==1 and counter(heading).get().first()==1 and it.body in ([引言],[前言],[绪论])
    if intro{counter(heading).update(0)}
    block(width:100%,above:5.1pt,below:5.1pt,sticky:true,align(left,[
      #if intro{[0];h(.8em)}else if it.numbering!=none{counter(heading).display(it.numbering);h(.8em)}
      #it.body
    ]))
  }
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:latin-serif.slice(0,3)+zh-sans,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:center+top,inset:(x:3pt,y:2pt),stroke:(_,y)=>if y==0{(top:1.5pt,bottom:0.5pt)})
  show table.cell:set text(size:7.5pt,font:zh-serif)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell.where(y:0):set text(font:zh-sans,size:9pt,weight:"bold")
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  let main={
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献：],font:zh-sans,size:10.5pt,bold:true,sticky:true)
    {
      set text(font:zh-kai)
      render-bib(s("bibliography"),size:7.5pt,leading:4.5pt,hanging-indent:2em)
    }
  }
  if has(p("conflict")){row([利益冲突：#p("conflict")],size:9pt)}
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
  if not meta.is_blind{
    if has(p("author_contribution")){row([#strong[作者贡献：]#p("author_contribution")],size:10.5pt)}
    if has(p("contact")){row([#strong[联系方式：]#p("contact")],size:10.5pt)}
  }
  }
  if has(s("body")) and (has(s("abstract")) or has(p("title_en"))){
    // Official author Word first section ends on its own page.
    set page(columns:2)
    main
  }else{main}
}
