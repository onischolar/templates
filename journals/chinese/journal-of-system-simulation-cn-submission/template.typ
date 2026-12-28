#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]))
  let param(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let institutions=affiliations.map(a=>a.name).filter(has).dedup()
  let names(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let nums=a.affiliation_list.map(u=>u.name).filter(u=>u in institutions).dedup().map(u=>str(institutions.position(v=>v==u)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if institutions.len()>1 and nums.len()>0 {super(nums.join(","))}]
  }).join(if en {", "}else{"，"})
  let addresses(en:false)=institutions.enumerate().map(((i,u))=>{
    let item=affiliations.find(x=>x.name==u and has(x.at("name_en",default:"")))
    [#if institutions.len()>1 {[#(i+1). ]}#if en and item!=none {item.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  let frame=(paper:"a4",margin:(x:20mm,y:23mm),numbering:"• 1 •",number-align:bottom+center)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(..frame,columns:2)
  set columns(gutter:7mm)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,baseline:18pt,above:0pt,below:0pt,inset:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(0pt,baseline - size),spacing:calc.max(0pt,baseline - size),justify:pos==left)
    pad(x:inset,align(pos,c))
  })
  let front={
    row(meta.title,size:18pt,font:zh-serif,weight:"bold",pos:center,baseline:18pt,above:15pt,below:15pt,sticky:true)
    if authors.len()>0 {row(names(),font:zh-serif,size:12pt,pos:center,baseline:18pt,sticky:true)}
    if institutions.len()>0 {row([（#addresses()）],size:8pt,pos:center,baseline:12pt,below:12pt)}
    if has(slot("abstract")) {row([#text(font:zh-serif,weight:"bold")[摘要：]#slot("abstract")],font:zh-kai,inset:5mm)}
    if meta.keywords_list.len()>0 {row([#text(font:zh-serif,weight:"bold")[关键词：]#meta.keywords_list.join("；")],font:zh-kai,inset:5mm)}
    if has(param("classification")) or has(param("document_code")) or has(param("article_number")) {
      row([#if has(param("classification")) [中图分类号：#param("classification")]#if has(param("document_code")) [　文献标志码：#param("document_code")]#if has(param("article_number")) [　文章编号：#param("article_number")]],inset:5mm)
    }
    if has(param("doi")) {row([DOI: #param("doi")],font:latin-serif,inset:5mm)}
    if has(param("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
      if has(param("title_en")) {row(param("title_en"),font:latin-serif,size:12pt,weight:"bold",pos:center,baseline:18pt,above:12pt,sticky:true)}
      if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(names(en:true),font:latin-serif,size:12pt,pos:center,sticky:true)}
      if institutions.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row([(#addresses(en:true))],font:latin-serif,size:8pt,baseline:12pt,pos:center,below:12pt)}
      if has(slot("abstract-en")) {row([*Abstract:* #slot("abstract-en")],font:latin-serif,baseline:16pt,inset:5mm)}
      if meta.keywords_en_list.len()>0 {row([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif,baseline:16pt,inset:5mm,below:8pt)}
    }
    if has(param("originality_statement")) {row([原创性声明：#param("originality_statement")],size:9pt,baseline:12pt,inset:5mm,below:6pt)}
  }
  let author-note={
    if signed and ("received","revised","funding","author_bio","corresponding_bio").any(k=>has(param(k))) {
      footnote(numbering:n=>[],{
        set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
        for (k,tag) in (("received","收稿日期"),("revised","修回日期"),("funding","基金项目"),("author_bio","第一作者"),("corresponding_bio","通信作者")) {
          if has(param(k)) {block([#tag：#param(k)])}
        }
      })
      counter(footnote).update(0)
    }
  }
  let body=slot("body")
  context {
    if not has(body) or measure(front,width:170mm).height>490pt {
      set page(..frame,columns:1)
      front
      author-note
    }else {
      place(top,scope:"parent",float:true,clearance:9pt,front)
      author-note
    }
  }
  let intro=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let starts=intro!=none and intro.body in ([引言],[绪论],[前言],[Introduction])
  set heading(numbering:(..a)=>{
    let n=a.pos()
    numbering("1.1.1.1",..(if starts {(n.first() - 1,)+n.slice(1)}else{n}))
  },supplement:[节])
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set block(above:9pt,below:9pt,sticky:true)
  show heading.where(level:2):set text(size:12pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[　])
  show figure.caption:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:9pt,below:9pt)
  set table(align:left+top)
  show table.cell:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  body
  if has(slot("appendix")) {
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
  if signed and has(slot("acknowledgements")) {row([致谢：#slot("acknowledgements")],above:6pt)}
  let manual=slot("bib_manual")
  let refs=slot("bibliography")
  if has(refs) {
    row([参考文献：],font:zh-serif,size:12pt,weight:"bold",above:6pt,below:6pt,sticky:true)
    render-bib(refs,size:9pt,leading:3pt,entry-spacing:3pt)
  }
}
