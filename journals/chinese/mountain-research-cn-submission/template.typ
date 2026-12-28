#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  let filled(x) = x not in (none,"",[],[ ])
  let field(key) = meta.at(key,default:"")
  let section(key) = slots.at(key,default:none)
  let writers=if meta.is_blind {()} else {meta.authors}
  let affiliations=writers.map(x=>x.at("affiliation_list",default:())).flatten()
  let units=affiliations.map(x=>x.name).filter(filled).dedup()
  set document(title:meta.title,author:writers.map(x=>x.name))
  // Single-column editable author submission; no invented publication furniture.
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.25pt,spacing:5.25pt)

  let author(x,english:false) = {
    let n=x.at("name_en",default:"")
    if english and filled(n) {
      let words=n.split(" ").filter(filled)
      if x.name.match(regex("[一-龥]"))!=none and words.len()>0 {
        (upper(words.first()),..words.slice(1)).join(" ")
      } else {n}
    } else {x.name}
    let nums=x.at("affiliation_list",default:()).map(a=>a.name).filter(a=>a in units).dedup()
    if units.len()>1 and nums.len()>0 {super(nums.map(a=>str(units.position(u=>u==a)+1)).join(","))}
    if x.at("corresponding",default:false) {super([\*])}
  }
  let institutes(english:false) = {
    for (i,a) in units.enumerate() {
      let u=affiliations.find(x=>x.name==a and filled(x.at("name_en",default:"")))
      let name=if english {if u!=none {u.name_en}else{none}}else{a}
      if filled(name) {
        if units.len()>1 {[(#(i+1)) ]}
        name
        if i+1 < units.len() {linebreak()}
      }
    }
  }
  let display-line(data,font:zh-serif,size:10.5pt,weight:"regular",after:5.25pt,sticky:true) = block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,data)
  })
  let summary(label,data,english:false) = block(width:100%,above:0pt,below:5.25pt,{
    set text(font:if english {latin-serif}else{zh-serif},size:10.5pt)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:true)
    text(font:if english {latin-serif}else{zh-strong},weight:"bold",label)
    data
  })
  let metadata=()
  if not meta.is_blind {
    for (key,label) in (("received_date","收稿日期："),("revised_date","修回日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","通信地址：")) {
      if filled(field(key)) {metadata.push([#label#field(key)])}
    }
  }
  let has-note=metadata.len()>0
  set footnote(numbering:n=>str(calc.max(1,n - (if has-note {1}else{0}))))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry: set text(font:zh-serif,size:9pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  display-line(meta.title,font:zh-strong,size:15pt,weight:"bold",after:9pt)
  if writers.len()>0 {
    display-line(writers.map(x=>author(x)).join("，"),size:12pt)
    if units.len()>0 {display-line([#institutes()],size:10.5pt,sticky:false)}
  }
  if has-note {footnote(numbering:_=>[],metadata.join(linebreak()))}
  if filled(section("abstract")) {summary("摘要：",section("abstract"))}
  if meta.keywords_list.len()>0 {summary("关键词：",meta.keywords_list.join("；"))}
  let index=()
  for (key,label) in (("clc","中图分类号："),("document_code","文献标识码："),("doi","DOI：")) {
    if filled(field(key)) {index.push([#label#field(key)])}
  }
  if index.len()>0 {summary("",index.join(h(1.5em)))}
  if filled(field("title_en")) {
    display-line(field("title_en"),font:latin-serif,weight:"bold",size:14pt,after:7pt)
    if writers.len()>0 {
      display-line(writers.map(x=>author(x,english:true)).join(", "),font:latin-serif,size:11pt)
      let en-units=institutes(english:true)
      if filled(en-units) {display-line(en-units,font:latin-serif,size:10pt,sticky:false)}
    }
  }
  if filled(section("abstract-en")) {summary("Abstract: ",section("abstract-en"),english:true)}
  if meta.keywords_en_list.len()>0 {summary("Key words: ",meta.keywords_en_list.join("; "),english:true)}

  set heading(numbering:"1.1.1")
  show heading: set text(font:zh-strong,weight:"bold",size:10.5pt)
  show heading.where(level:1): set text(size:12pt)
  show heading.where(level:3): set text(font:zh-serif)
  show heading: set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading: set block(above:6pt,below:5.25pt,sticky:true)
  set figure(numbering:"1")
  show figure: set block(above:5.25pt,below:5.25pt)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption: set text(font:zh-strong,size:10pt,weight:"regular")
  show figure.caption: set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show figure.caption: set align(center)
  show table.cell: set text(font:zh-serif,size:9.5pt)
  show table.cell: set par(first-line-indent:0pt,leading:4.75pt,spacing:4.75pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  show math.equation.where(block:true): set block(above:5.25pt,below:5.25pt)
  section("body")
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
  if filled(section("appendix")) { render-appendix(section("appendix")) }
  if not meta.is_blind and filled(section("acknowledgements")) {
    heading(numbering:none)[致谢]
    section("acknowledgements")
  }
  if filled(section("bibliography")) {
    heading(numbering:none)[参考文献：]
    set par(justify:false)
    render-bib(section("bibliography"),size:9.5pt,leading:5pt,entry-spacing:5pt)
  }
}
