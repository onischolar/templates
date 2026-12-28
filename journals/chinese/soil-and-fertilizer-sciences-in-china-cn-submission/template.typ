#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let p(key)=meta.at(key,default:"")
  let slot(key)=slots.at(key,default:[])
  let filled(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let entries=authors.map(a=>a.affiliation_list).flatten()
  let units=entries.map(a=>a.name).filter(filled).dedup()
  let english-unit(name)={
    let match=entries.find(a=>a.name==name and filled(a.at("name_en",default:none)))
    if match==none {none}else{match.name_en}
  }
  let name(a,en:false)={
    let n=if en {a.name_en}else{a.name}
    let nums=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#n#if units.len()>1 and nums.len()>0 {super(nums.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let affiliations(en:false)=units.enumerate().filter(((i,u))=>not en or filled(english-unit(u))).map(((i,u))=>[#if units.len()>1 {str(i+1)+". "}#if en {english-unit(u)}else{u}]).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,y:25.4mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
  let row(c,font:zh-serif,size:10.5pt,weight:"regular",pos:left,above:0pt,below:7.5pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:18pt-size,spacing:18pt-size,justify:pos==left)
    align(pos,c)
  })
  set footnote.entry(gap:5.5pt)
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.22pt,justify:false)
  let notes=()
  if filled(p("funding")) {notes.push([基金项目：#p("funding")])}
  if filled(p("author_bio")) {notes.push([作者简介：#p("author_bio")])}
  if filled(p("correspondence")) {notes.push([通讯作者：#p("correspondence")])}
  row([#meta.title#if named and notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()))}],size:16pt,weight:"bold",pos:center,sticky:true,below:11pt)
  if named and notes.len()>0 {counter(footnote).update(0)}
  if authors.len()>0 {row(authors.map(a=>name(a)).join("，"),size:12pt,pos:center)}
  if units.len()>0 {row([（#affiliations()）],size:10.5pt,pos:center)}
  if filled(slot("abstract")) {row([#strong[摘 要：]#slot("abstract")],size:9pt)}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")],size:9pt)}
  set heading(numbering:"1.1.1",supplement:[节])
  show heading.where(level:1):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:7.5pt,below:7.5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-sans,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.5pt)
  show figure.caption:set align(center)
  show figure:set block(above:5.5pt,below:5.5pt)
  set table(align:left+top)
  show table:set text(size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:3.5pt,justify:false)
  slot("body")
  if named and filled(slot("acknowledgements")) {
    row([致谢],weight:"bold",sticky:true,above:5.5pt)
    slot("acknowledgements")
  }
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if filled(slot("appendix")) { render-appendix(slot("appendix")) }
  if filled(slot("bibliography")) or filled(slot("bib_manual")) {
    row([参考文献：],weight:"bold",sticky:true,above:5.5pt)
    render-bib(slot("bibliography"),size:7.5pt,leading:4.5pt,hanging-indent:2em)
  }
  if filled(p("title_en")) or filled(slot("abstract-en")) or meta.keywords_en_list.len()>0 {
    {
      set text(font:latin-serif,lang:"en")
      if filled(p("title_en")) {row(p("title_en"),font:latin-serif,size:9pt,weight:"bold",pos:left,above:11pt,sticky:true)}
      let en=authors.filter(a=>filled(a.at("name_en",default:none)))
      if en.len()>0 {row(en.map(a=>name(a,en:true)).join(", "),font:latin-serif,size:9pt,pos:left)}
      if units.any(u=>filled(english-unit(u))) {row([(#affiliations(en:true))],font:latin-serif,size:9pt,pos:left)}
      if filled(slot("abstract-en")) {row([#strong[Abstract:] #slot("abstract-en")],font:latin-serif)}
      if meta.keywords_en_list.len()>0 {row([#strong[key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:9pt,below:11pt)}
    }
  }
}
