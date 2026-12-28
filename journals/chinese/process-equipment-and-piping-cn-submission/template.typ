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
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let good(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let records=authors.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).filter(good).dedup()
  let names(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and good(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{[，]})
  let affiliation(en:false)=units.enumerate().map(((i,u))=>{
    let alt=records.find(a=>a.name==u and good(a.at("name_en",default:"")))
    [#if units.len()>1 [#(i+1). ]#if en and alt!=none {alt.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  let field(c,font:zh-serif,size:11pt,weight:"regular",pos:left,above:0pt,below:7pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
    align(pos,c)
  })
  field(meta.title,font:zh-strong,size:20pt,pos:center,below:12pt,sticky:true)
  if authors.len()>0 {field(names(),size:12pt,pos:center,sticky:true)}
  if units.len()>0 {field([（#affiliation()）],size:10.5pt,pos:center)}
  if good(s("abstract")) {field([#text(font:zh-strong)[摘　要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {field([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")])}
  if good(m("classification")) {field([中图分类号：#m("classification")],size:10.5pt)}
  if good(m("title_en")) or good(s("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if good(m("title_en")) {field(m("title_en"),font:latin-serif,size:15pt,weight:"bold",pos:center,above:8pt,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {field(names(en:true),font:latin-serif,size:11pt,pos:center,sticky:true)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {field([(#affiliation(en:true))],font:latin-serif,size:10.5pt,pos:center)}
    if good(s("abstract-en")) {field([*Abstract:* #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {field([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  set heading(numbering:"1.1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:7pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if good(s("appendix")) {render-appendix(s("appendix"))}
  if good(s("symbols")) {
    field([符号说明],font:zh-strong,size:12pt,above:9pt,sticky:true)
    s("symbols")
  }
  if signed and good(s("acknowledgements")) {field([致谢：#s("acknowledgements")])}
  if good(s("bibliography")) {
    field([参考文献],font:zh-strong,size:12pt,above:10pt,sticky:true)
    render-bib(s("bibliography"),size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
  if signed {
    for (k,l) in (("funding","基金项目"),("author_bio","作者简介"),("corresponding_info","联系方式")) {
      if good(m(k)) {field([#l：#m(k)],size:10.5pt)}
    }
    let emails=authors.filter(a=>good(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if emails.len()>0 {field([电子邮箱：#emails.join("；")],size:10.5pt)}
  }
}
