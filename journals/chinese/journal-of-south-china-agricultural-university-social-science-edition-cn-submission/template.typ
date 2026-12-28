#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(u=>u.name).filter(has).dedup()
  let en-unit(n)={
    let u=affiliations.find(u=>u.name==n and has(u.at("name_en",default:"")))
    if u==none {n}else{u.name_en}
  }
  let people(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    let name=if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}
    if not en and name.len()==2 and name.clusters().all(c=>c.codepoints().len()==1) {name=name.clusters().join("　　")}
    [#name#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {"　"}else{"，"})
  let orgs(en:false)=units.enumerate().map(((i,u))=>[
    #if units.len()>1 {[#(i+1). ]}#if en {en-unit(u)}else{u}
  ]).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:22.5mm,top:37mm,bottom:28mm))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,tracking:.9pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.55pt,spacing:5.55pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",style:"normal",where:left,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,style:style,tracking:0pt,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:where==left)
    align(where,c)
  })
  let notes=if signed {
    (
      if has(m("funding")) {[#text(font:zh-strong)[基金项目：]#m("funding")]},
      if has(m("author_bio")) {[#text(font:zh-strong)[作者简介：]#m("author_bio")]},
      if has(m("corresponding_bio")) {[#text(font:zh-strong)[通讯作者：]#m("corresponding_bio")]},
    ).filter(has)
  }else{()}
  let has-note=notes.len()>0
  set footnote.entry(separator:line(length:35%,stroke:.5pt),clearance:6pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,tracking:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:true)
  row([#meta.title#if has-note {footnote(numbering:_=>[],text(font:zh-kai,notes.join(linebreak())))}],size:22pt,font:zh-strong,weight:"bold",where:center,sticky:true,below:8pt)
  if has(m("subtitle")) {row([——#m("subtitle")],size:18pt,font:zh-kai,where:center,sticky:true,below:8pt)}
  if authors.len()>0 {row(people(),size:12pt,font:zh-fangsong,where:center,sticky:true,below:5pt)}
  if units.len()>0 {row([（#orgs()）],size:9pt,font:zh-kai,where:center,below:6pt)}
  if has(s("abstract")) {row([#text(font:zh-strong)[摘　要：]#s("abstract")],size:9pt)}
  if meta.keywords_list.len()>0 {row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:9pt)}
  let codes=()
  if has(m("classification")) {codes.push([#text(font:zh-strong)[中图分类号：]#m("classification")])}
  if has(m("document_code")) {codes.push([#text(font:zh-strong)[文献标识码：]#m("document_code")])}
  if codes.len()>0 {row(codes.join([　　]),size:9pt,below:5pt)}
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt,tracking:0pt)
  show heading:set block(above:5.1pt,below:5.1pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set block(above:10pt,below:10pt)
  show heading.where(level:2):set block(inset:(left:2em))
  show heading.where(level:3):set block(inset:(left:2em))
  show heading.where(level:3):set text(font:zh-kai,weight:"regular")
  show heading.where(level:4):set block(inset:(left:2em))
  show heading.where(level:4):set text(font:zh-serif,weight:"regular")
  show quote.where(block:true):set text(font:zh-kai)
  show quote.where(block:true):set block(inset:(x:2em))
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,tracking:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:9pt,tracking:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"（1）",supplement:[式],number-align:right)
  if has(s("body")) {s("body")}
  if has(s("appendix")) {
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
    show math.equation.where(block: true): set math.equation(numbering: n => [（#app-item-number(n)）])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if signed and has(s("acknowledgements")) {row([#text(font:zh-strong)[致谢：]#s("acknowledgements")],above:5pt)}
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if has(refs) {
    row([参考文献：],font:zh-strong,sticky:true,above:6pt,below:5pt)
    set text(tracking:0pt)
    set par(justify:false)
    render-bib(refs,size:9pt,leading:3pt,entry-spacing:3pt)
  }
  if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:14pt,where:center,above:10pt,below:5pt,sticky:true)}
  if has(m("subtitle_en")) {row([—— #m("subtitle_en")],font:latin-serif,size:12pt,where:center,below:5pt,sticky:true)}
  if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(people(en:true),font:latin-serif,where:center,sticky:true,below:5pt)}
  if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row([(#orgs(en:true))],font:latin-serif,size:9pt,style:"italic",where:center,below:6pt)}
  if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0 {row([#strong[Key Words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
}
