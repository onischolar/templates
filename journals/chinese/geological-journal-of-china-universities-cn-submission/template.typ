#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image: [Fig.], table: [Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(a=>a.name).filter(has).dedup()
  let names(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let no=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(v=>v==u)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and no.len()>0 {super(no.join(","))}#if a.at("corresponding",default:false) {super("*")}]
  }).join(if en {", "}else{"，"})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let a=affiliations.find(v=>v.name==u and has(v.at("name_en",default:"")))
    [#if units.len()>1 {super(str(i+1))}#if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.15pt,spacing:3.15pt,justify:true)
  let row(c,font:zh-serif,size:9pt,pos:left,weight:"regular",above:0pt,below:4pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:2.7pt,spacing:2.7pt,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,font:zh-strong,size:16pt,pos:center,weight:"bold",below:7pt,sticky:true)
  if authors.len()>0 {row(names(),pos:center,sticky:true)}
  if units.len()>0 {row(addresses(),pos:center)}
  if has(s("abstract")) {row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(m("classification")) or has(m("document_code")) {
    row([#if has(m("classification")) [中图分类号：#m("classification")]#if has(m("document_code")) [　文献标识码：#m("document_code")]])
  }
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:5pt,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(names(en:true),font:latin-serif,pos:center,sticky:true)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row(addresses(en:true),font:latin-serif,pos:center)}
    if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if named and (has(m("funding")) or has(m("author_bio")) or has(m("corresponding_bio"))) {
    footnote(numbering:n=>[],{
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      if has(m("funding")) {block([基金项目：#m("funding")])}
      if has(m("author_bio")) {block([作者简介：#m("author_bio")])}
      if has(m("corresponding_bio")) {block([*通讯作者：*#m("corresponding_bio")])}
    })
    counter(footnote).update(0)
  }
  let body=s("body")
  let intro=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let begins=intro!=none and intro.body in ([引言],[绪论],[前言],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if begins and n.first()==1 {[]}
    else {numbering("1.1.1.1",..(if begins {(n.first()-1,)+n.slice(1)}else{n}))}
  },supplement:[节])
  show heading:set text(font:zh-serif,size:10.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:5pt,below:4pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):h=>if begins and h.body==intro.body {[]}else{h}
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[　])
  show figure.caption:set text(size:9pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(supplement:[式],numbering:"(1)")
  body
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
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if named and has(s("acknowledgements")) {row([致谢：#s("acknowledgements")],size:10.5pt)}
  let manual=s("bib_manual")
  let entries=slots.at("bib_entries",default:())
  if has(manual) or entries.len()>0 {
    row([参考文献（References）：],size:10.5pt,weight:"bold",above:6pt,sticky:true)
    if has(manual) {render-bib(manual,size:9pt,leading:2.7pt,entry-spacing:2.7pt)}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:2.7pt,entry-spacing:2.7pt,hanging-indent:18pt)
    }else{
      if entries.len()>0 {
        let ordered=entries.filter(e=>e.lang=="zh").sorted(key:e=>e.order)+entries.filter(e=>e.lang!="zh").sorted(key:e=>e.order)
        set text(size:9pt,top-edge:9pt)
        oni-bib-default(mode:"hanging",entries:ordered,leading:2.7pt,entry-spacing:2.7pt,hanging-indent:18pt)
      }
    }
  }
}
