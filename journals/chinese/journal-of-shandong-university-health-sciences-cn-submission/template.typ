#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let meta=if meta.is_blind{
    let result=meta
    for (field,anonymous) in (
      ("ethics","anonymous_ethics"),
      ("conflict","anonymous_conflict"),
    ){
      result.insert(field,meta.at(anonymous,default:""))
    }
    result
  }else{meta}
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
  let value(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let filled(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let records=authors.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).filter(filled).dedup()
  let names(english:false)=authors.filter(a => not english or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let links=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(x=>x==n)+1))
    [#if english and filled(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and links.len()>0 {super(links.join(","))}]
  }).join(if english {", "}else{[，]})
  let addresses(english:false)=units.enumerate().map(((i,u))=>{
    let alt=records.find(a=>a.name==u and filled(a.at("name_en",default:"")))
    [#if units.len()>1 {str(i+1)+". "}#if english and alt!=none {alt.name_en}else{u}]
  }).join(if english {"; "}else{"；"})
  let contact={
    if filled(value("correspondence")) {value("correspondence")}
    else {
      authors.filter(a=>a.at("corresponding",default:false) and filled(a.at("email",default:""))).map(a=>[#a.name. E-mail: #a.email]).join("；")
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  let line(c,font:zh-serif,size:11pt,weight:"regular",pos:left,above:0pt,below:5pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
    align(pos,c)
  })
  line(meta.title,size:18pt,font:zh-strong,pos:center,sticky:true,below:10pt)
  if authors.len()>0 {line(names(),size:13pt,pos:center,sticky:true)}
  if units.len()>0 {line([（#addresses()）],size:10.5pt,pos:center)}
  let title-notes=()
  if signed {
    if filled(value("funding")) {title-notes.push([基金项目：#value("funding")])}
    if filled(contact) {title-notes.push([通信作者：#contact])}
    if filled(value("author_bio")) {title-notes.push([作者简介：#value("author_bio")])}
  }
  if title-notes.len()>0 {
    footnote(numbering:n=>[],{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      for a in title-notes {block(a)}
    })
    counter(footnote).update(0)
  }
  if filled(part("abstract")) {line([*摘要：*#part("abstract")])}
  if meta.keywords_list.len()>0 {line([*关键词：*#meta.keywords_list.join("；")])}
  if filled(value("classification")) {line([中图分类号：#value("classification")],size:10.5pt)}
  if filled(value("title_en")) or filled(part("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if filled(value("title_en")) {line(value("title_en"),size:15pt,font:latin-serif,weight:"bold",pos:center,above:8pt,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {line(names(english:true),font:latin-serif,pos:center,sticky:true)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {line(addresses(english:true),font:latin-serif,pos:center,size:10.5pt)}
    if filled(part("abstract-en")) {line([*Abstract:* #part("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {line([*Key words:* #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  set heading(numbering:"1.1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  part("body")
  if filled(part("appendix")) {render-appendix(part("appendix"))}
  for (k,caption) in (("ethics","伦理声明"),("conflict","利益冲突"),("contributions","作者贡献")) {
    if filled(value(k)) and (signed or k!="contributions") {line([*#caption：*#value(k)])}
  }
  if signed and filled(part("acknowledgements")) {line([致谢：#part("acknowledgements")])}
  let refs=part("bibliography")
  if filled(refs) {
    line([参考文献],size:13pt,font:zh-strong,pos:center,above:8pt,sticky:true)
    render-bib(refs,size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
}
