#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let field(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let records=authors.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).filter(has).dedup()
  let en-unit(n)=records.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let names(english:false)=authors.filter(a=>not english or has(a.at("name_en",default:""))).map(a=>{
    let ids=a.affiliation_list.map(u=>units.position(v=>v==u.name)).filter(i=>i!=none).map(i=>str(i+1)).dedup()
    [#if english {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if english {[, ]}else{[，]})
  let affiliation(english:false)=units.enumerate().filter(((i,u))=>not english or en-unit(u)!=none).map(((i,u))=>[
    #if units.len()>1 {[(#(i+1)) ]}
    #if english {en-unit(u).name_en}else{u}
  ]).join(if english {[; ]}else{[；]})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center,columns:2)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:2.1pt,spacing:2.1pt,justify:true)
  let front(c,size:10.5pt,font:zh-serif,bold:false,where:left,above:3pt,below:3pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:if bold {"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,c)
  })
  let notes=if named {
    if has(field("received_date")) or has(field("revised_date")) {
      if has(field("received_date")) {[收稿日期：#field("received_date")　]}
      if has(field("revised_date")) {[修订日期：#field("revised_date")]}
      parbreak()
    }
    if has(field("author_bio")) {[作者简介：#field("author_bio")];parbreak()}
    if has(field("corresponding_bio")) {[通信作者简介：#field("corresponding_bio")];parbreak()}
    if has(field("funding")) {[基金项目：#field("funding")];parbreak()}
    if has(field("funding_en")) {[Foundation: #field("funding_en")]}
  }else{[]}
  let note-present=named and ("received_date","revised_date","author_bio","corresponding_bio","funding","funding_en").any(k=>has(field(k)))
  set footnote.entry(separator:line(length:30%,stroke:0.4pt),clearance:8pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(size:8.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let opening={
    if named and has(field("article_number")) {front([文章编号：#field("article_number")],size:9pt)}
    front(meta.title,size:22pt,font:zh-serif,bold:true,where:center,above:10pt,below:8pt,sticky:true)
    if authors.len()>0 {front(names(),size:12pt,where:center,sticky:true)}
    if units.len()>0 {front([（#affiliation()）],size:10pt,where:center)}
    if has(part("abstract")) {front([#strong[摘　要：]#part("abstract")])}
    if meta.keywords_list.len()>0 {front([#strong[关 键 词：]#meta.keywords_list.join("；")])}
    if has(field("classification")) or has(field("document_code")) or (named and has(field("doi"))) {
      front([
        #if has(field("classification")) {[中图分类号：#field("classification")　]}
        #if has(field("document_code")) {[文献标识码：#field("document_code")　]}
        #if named and has(field("doi")) {[DOI：#field("doi")]}
      ],size:9pt)
    }
    if named and (has(field("citation_cn")) or has(field("citation_en"))) {
      front([#strong[［引用本文格式］]#field("citation_cn") #field("citation_en")],size:9pt)
    }
    if has(field("title_en")) {
      front(field("title_en"),font:latin-serif,size:15pt,bold:true,where:center,above:10pt,sticky:true)
    }
    if authors.any(a=>has(a.at("name_en",default:""))) {front(names(english:true),font:latin-serif,size:11pt,where:center,sticky:true)}
    if units.any(u=>en-unit(u)!=none) {front([(#affiliation(english:true))],font:latin-serif,size:10pt,where:center)}
    if has(part("abstract-en")) {front([#strong[Abstract:] #part("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {front([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,below:8pt)}
  }
  place(top,scope:"parent",float:true,clearance:8pt,opening)
  if note-present {
    footnote(numbering:_=>"",notes)
    counter(footnote).update(0)
  }
  let body=part("body")
  let headings=if body==none {()}else{body.fields().at("children",default:(body,)).filter(x=>x.func()==heading)}
  let first=headings.at(0,default:none)
  let intro=first!=none and first.body in ([引言],[前言],[绪论])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro {
      if n.len()==1 and n.first()==1 {return []}
      n.at(0)-=1
    }
    numbering("1.1",..n)
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  body
  if has(part("appendix")) {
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
  if named and has(part("acknowledgements")) {heading(numbering:none)[致谢];part("acknowledgements")}
  let references=if has(part("bibliography")) {part("bibliography")}else{part("bib_manual")}
  if has(references) {
    heading(numbering:none)[参考文献]
    set par(justify:false)
    render-bib(references,size:9pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
