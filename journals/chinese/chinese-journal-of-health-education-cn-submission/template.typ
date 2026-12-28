#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  show: oni-figures
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(a=>a.name).filter(has).dedup()
  let names(en:false)=authors.filter(a=>not en or a.at("name_en",default:"") not in (none,"")).map(a=>if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}).join(if en {", "}else{"，"})
  let first-en=if authors.len()>0 {
    authors.first().affiliation_list.map(x=>x.at("name_en",default:"")).filter(has).join("; ")
  }else{""}
  let survey=field("article_type")=="survey"
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:11pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,font:zh-strong,size:18pt,weight:"bold",pos:center,below:10pt,sticky:true)
  if authors.len()>0 {row(names(),size:12pt,pos:center,sticky:true)}
  if has(slot("abstract")) {row([#strong[〖摘要〗] #slot("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[〖关键词〗] #meta.keywords_list.join("；")])}
  // The journal's survey manuscripts print only the English title.
  if has(field("title_en")) {row(field("title_en"),font:latin-serif,size:14pt,weight:"bold",above:8pt,sticky:true)}
  if not survey and (has(field("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, ""))) {
    if authors.len()>0 {
      if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or has(first-en) {row([#names(en:true)#if has(first-en) {if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {[. ]};first-en}],font:latin-serif,size:10.5pt,sticky:true)}
    }
    if has(slot("abstract-en")) {row([#strong[Abstract:] #slot("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  let body=slot("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro and n.first()==1 and n.len()==1 {[]}
    else {numbering("1.1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))}
  },supplement:[节])
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:14pt)
  // The editorial template places an unnumbered introduction before section 1.
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  body
  if has(slot("appendix")) {render-appendix(slot("appendix"))}
  if named and has(slot("acknowledgements")) {row([志谢：#slot("acknowledgements")],above:7pt)}
  let manual=slot("bib_manual")
  let refs=slot("bibliography")
  if has(refs) {
    row([参考文献],font:zh-strong,weight:"bold",size:12pt,above:8pt,sticky:true)
    render-bib(refs,size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
  if named {
    // The author information section follows the body and references in the editorial template.
    if has(field("funding")) {row([〖基金项目〗#field("funding")],size:10pt,above:7pt)}
    if units.len()>0 {row([〖作者单位〗#units.join("；")],size:10pt)}
    if has(field("author_bio")) {row([〖作者简介〗#field("author_bio")],size:10pt)}
    if has(field("corresponding_bio")) {row([〖通信作者〗#field("corresponding_bio")],size:10pt)}
    for (k,label) in (("contact_email","E-mail"),("contact_phone","联系电话"),("contact_address","通信地址")) {
      if has(field(k)) {row([#label：#field(k)],size:10pt)}
    }
  }
}
