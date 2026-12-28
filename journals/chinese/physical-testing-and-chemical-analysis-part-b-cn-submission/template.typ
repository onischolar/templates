#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  let actual(x) = x not in (none,"",[],[ ])
  let get(k) = meta.at(k,default:"")
  let body-part(k) = slots.at(k,default:none)
  let authors = if meta.is_blind {()} else {meta.authors}
  let units = authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let affiliations = units.map(u=>u.name).filter(actual).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  // The editorial instructions expressly ask for single-column submissions;
  // final production column layout and display type are not author requirements.
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.5pt,spacing:5.5pt)
  let author-name(a,en:false) = {
    let translated=a.at("name_en",default:"")
    if en and actual(translated) {
      let words=translated.split(" ").filter(v=>v!="")
      if a.name.match(regex("[一-龥]"))!=none and words.len()>0 {
        (upper(words.first()),..words.slice(1)).join(" ")
      } else {translated}
    } else {a.name}
    let membership=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u in affiliations).dedup()
    if affiliations.len()>1 and membership.len()>0 {
      super(membership.map(u=>str(affiliations.position(n=>n==u)+1)).join(","))
    }
    if a.at("corresponding",default:false) {super([\*])}
  }
  let organization(en:false) = {
    let lines=()
    for (i,name) in affiliations.enumerate() {
      let entry=units.find(u=>u.name==name and actual(u.at("name_en",default:"")))
      let value=if en {if entry!=none {entry.name_en}else{none}}else{name}
      if actual(value) {lines.push(if affiliations.len()>1 {[#(i+1). #value]}else{value})}
    }
    lines.join(linebreak())
  }
  let center-line(content,font:zh-serif,size:11pt,weight:"regular",after:5.5pt,sticky:true)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
    align(center,content)
  })
  let abstract-line(label,content,en:false)=block(width:100%,above:0pt,below:5.5pt,{
    set text(font:if en {latin-serif}else{zh-serif},size:11pt)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:true)
    text(font:if en {latin-serif}else{zh-strong},weight:"bold",label)
    content
  })
  let note-lines=()
  if actual(get("received_date")) {note-lines.push([收稿日期：#get("received_date")])}
  if not meta.is_blind {
    for (key,label) in (("funding","基金项目："),("author_bio","作者简介："),("first_author_email","第一作者邮箱："),("corresponding_info","通信作者：")) {
      if actual(get(key)) {note-lines.push([#label#get(key)])}
    }
  }
  let has-note=note-lines.len()>0
  set footnote(numbering:n=>str(calc.max(1,n - (if has-note {1}else{0}))))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry: set text(font:zh-serif,size:9pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  center-line(meta.title,font:zh-strong,weight:"bold",size:18pt,after:8pt)
  if authors.len()>0 {
    center-line(authors.map(a=>author-name(a)).join("，"),size:12pt,after:4pt)
    if affiliations.len()>0 {center-line([（#organization()）],size:10pt,after:7pt,sticky:false)}
  }
  if has-note {footnote(numbering:_=>[],note-lines.join(linebreak()))}
  if actual(body-part("abstract")) {abstract-line("摘　要：",body-part("abstract"))}
  if meta.keywords_list.len()>0 {abstract-line("关键词：",meta.keywords_list.join("；"))}
  if actual(get("clc")) {abstract-line("中图分类号：",get("clc"))}
  set heading(numbering:"1.1.1")
  show heading: set text(font:zh-strong,size:11pt,weight:"bold")
  show heading.where(level:1): set text(size:12pt)
  show heading.where(level:3): set text(font:zh-serif)
  show heading: set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  show heading: set block(above:7pt,below:5.5pt,sticky:true)
  // Introduction and conclusion have no number in the specified
  // research manuscript hierarchy; preserve any actual heading label.
  let journal-headings(body) = {
    for element in body.at("children",default:(body,)) {
      if element.func()==heading and element.at("depth",default:1)==1 and element.body in ([引言],[结论]) {
        let fields=element.fields()
        let anchor=fields.remove("label",default:none)
        let title=fields.remove("body")
        fields.insert("numbering",none)
        if anchor!=none {[#heading(..fields,title)#anchor]} else {heading(..fields,title)}
      } else {element}
    }
  }
  show ref: it => {
    if it.element!=none and it.element.func()==heading and it.element.numbering==none {link(it.target,it.element.body)} else {it}
  }
  set figure(numbering:"1")
  show figure: set block(above:5.5pt,below:5.5pt)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:h(.65em))
  show figure.caption: set text(font:zh-serif,size:10pt)
  show figure.caption: set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show figure.caption: set align(center)
  show table.cell: set text(font:zh-serif,size:10pt)
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]))
  set math.equation(numbering:"(1)",number-align:end)
  show math.equation.where(block:true): set block(above:5.5pt,below:5.5pt)
  if actual(body-part("body")) {journal-headings(body-part("body"))}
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
  if actual(body-part("appendix")) { render-appendix(body-part("appendix")) }
  if not meta.is_blind and actual(body-part("acknowledgements")) {
    heading(numbering:none)[致谢]
    body-part("acknowledgements")
  }
  if actual(body-part("bibliography")) {
    heading(numbering:none)[参考文献：]
    render-bib(body-part("bibliography"),size:10pt,leading:5pt,entry-spacing:5pt)
  }
  // Printed samples place the English abstract after references. The
  // submission guide requires both languages but leaves this placement free.
  if actual(get("title_en")) {
    center-line(get("title_en"),font:latin-serif,size:14pt,weight:"bold",after:7pt)
    if authors.len()>0 {
      center-line(authors.map(a=>author-name(a,en:true)).join(", "),font:latin-serif)
      let en-org=organization(en:true)
      if actual(en-org) {center-line([(#en-org)],font:latin-serif,size:10pt,after:6pt,sticky:actual(body-part("abstract-en")))}
    }
  }
  if actual(body-part("abstract-en")) {abstract-line("Abstract: ",body-part("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0 {abstract-line("Keywords: ",meta.keywords_en_list.join("; "),en:true)}
}
