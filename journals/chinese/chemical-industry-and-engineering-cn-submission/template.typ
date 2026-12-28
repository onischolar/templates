#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  let present(v)=v not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let authors=if meta.is_blind {()}else{meta.authors}
  let units=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let orgs=units.map(u=>u.name).filter(present).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  let running-head=block(width:100%,{
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:0pt,justify:false)
    align(center,[化学工业与工程#linebreak()#text(font:latin-serif)[CHEMICAL INDUSTRY AND ENGINEERING]])
    v(2pt)
    line(length:100%,stroke:.5pt)
  })
  let geometry=(paper:"a4",margin:20mm,header:running-head,header-ascent:20%,numbering:"1",number-align:bottom+center)
  set page(..geometry,columns:2)
  set columns(gutter:7.5mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.4pt,spacing:6.4pt,justify:true)
  let author(a,en:false)={
    let english=a.at("name_en",default:"")
    if en and present(english) {
      let words=english.split(" ").filter(v=>v!="")
      if a.name.match(regex("[一-龥]"))!=none and words.len()>0 {
        (upper(words.first()),..words.slice(1)).join(" ")
      }else{english}
    }else{a.name}
    let membership=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u in orgs).dedup()
    if orgs.len()>1 and membership.len()>0 {
      super(membership.map(u=>str(orgs.position(n=>n==u)+1)).join(","))
    }
    if a.at("corresponding",default:false) {super([\*])}
  }
  let addresses(en:false)={
    let lines=()
    for (i,n) in orgs.enumerate() {
      let match-unit=units.find(u=>u.name==n and present(u.at("name_en",default:"")))
      let value=if en {if match-unit!=none{match-unit.name_en}else{none}}else{n}
      if present(value) {lines.push(if orgs.len()>1 {[#(i+1). #value]}else{value})}
    }
    lines.join(if en {"; "}else{"；"})
  }
  let center-line(body,font:zh-serif,size:10.5pt,weight:"regular",gap:5pt,sticky:true)=block(width:100%,above:0pt,below:gap,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6.4pt,spacing:6.4pt,justify:false)
    align(center,body)
  })
  let brief(label,body,en:false)=block(width:100%,above:0pt,below:5pt,pad(x:21pt,{
    set text(font:if en{latin-serif}else{zh-kai},size:if en{10.5pt}else{9pt})
    set par(first-line-indent:0pt,leading:6.4pt,spacing:6.4pt,justify:true)
    text(font:if en{latin-serif}else{zh-strong},weight:"bold",label)
    body
  }))
  let notes=()
  let dates=()
  for (key,label) in (("received_date","收稿日期："),("revised_date","修回日期：")) {
    if present(field(key)) {dates.push([#label#field(key)])}
  }
  if dates.len()>0 {notes.push(dates.join("；"))}
  if not meta.is_blind {
    for (key,label) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者：")) {
      if present(field(key)){notes.push([#label#field(key)])}
    }
  }
  let note-added=notes.len()>0
  set footnote(numbering:n=>str(calc.max(1,n - (if note-added{1}else{0}))))
  set footnote.entry(separator:line(length:42%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry: set text(font:zh-serif,size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let front()={
    if present(field("doi")){
      block(width:100%,above:0pt,below:5pt,text(font:latin-serif,size:9pt,[DOI: #field("doi")]))
    }
    center-line(meta.title,font:zh-strong,size:22pt,weight:"bold",gap:9pt)
    if authors.len()>0{
      center-line(authors.map(a=>author(a)).join("，"),font:zh-fangsong,size:14pt,gap:6pt)
      if orgs.len()>0{center-line([（#addresses()）],size:9pt,gap:7pt,sticky:false)}
    }
    if present(part("abstract")){brief("摘要：",part("abstract"))}
    if meta.keywords_list.len()>0{brief("关键词：",meta.keywords_list.join("；"))}
    let codes=()
    if present(field("clc")){codes.push([#strong[中图分类号：]#field("clc")])}
    if present(field("document_code")){codes.push([#strong[文献标志码：]#field("document_code")])}
    if codes.len()>0{brief("",codes.join(h(2em)))}
    if present(field("title_en")){
      center-line(field("title_en"),font:latin-serif,size:16pt,weight:"bold",gap:8pt)
      if authors.len()>0{
        center-line(authors.map(a=>author(a,en:true)).join(", "),font:latin-serif,size:10.5pt,gap:5pt)
        let en-address=addresses(en:true)
        if present(en-address){center-line([(#en-address)],font:latin-serif,size:9pt,gap:7pt,sticky:false)}
      }
    }
    if present(part("abstract-en")){brief("Abstract: ",part("abstract-en"),en:true)}
    if meta.keywords_en_list.len()>0{brief("Keywords: ",meta.keywords_en_list.join("; "),en:true)}
  }
  set heading(numbering:"1.1.1")
  show heading: set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1): set text(size:14pt)
  show heading: set par(first-line-indent:0pt,leading:6.4pt,spacing:6.4pt,justify:false)
  show heading: set block(above:8pt,below:7pt,sticky:true)
  // Unnumbered introduction can be written as a normal opening paragraph.
  // If the author supplies the heading, keep its semantics and label without numbering.
  let journal-body(doc)={
    let elements=doc.at("children",default:(doc,))
    for (index,h) in elements.enumerate(){
      let next-heading=elements.slice(index+1).find(x=>x.func()==heading)
      let standalone=next-heading==none or next-heading.at("depth",default:1)==1
      if h.func()==heading and h.at("depth",default:1)==1 and h.body==[引言] and standalone{
        let args=h.fields()
        let lab=args.remove("label",default:none)
        let title=args.remove("body")
        args.insert("numbering",none)
        if lab!=none{[#heading(..args,title)#lab]}else{heading(..args,title)}
      }else{h}
    }
  }
  show ref: it=>{
    if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  }
  set figure(numbering:"1")
  show figure: set block(above:6.4pt,below:6.4pt)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:h(.65em))
  show figure.caption: set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption: set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption: set align(center)
  show table.cell: set text(font:zh-serif,size:9pt)
  show table.cell: set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  show math.equation.where(block:true): set block(above:6.4pt,below:6.4pt)
  context {
    let front-height=measure(block(width:100%,front()),width:170mm).height
    let note-height=if note-added{measure(text(size:8pt,notes.join(linebreak())),width:81.25mm).height}else{0pt}
    if front-height+note-height+32pt>223mm {
      set page(..geometry,columns:1)
      if note-added{footnote(numbering:_=>[],notes.join(linebreak()))}
      front()
      set page(..geometry,columns:2)
    }else{
      place(top,scope:"parent",float:true,clearance:8pt,block(width:100%,front()))
      if note-added{footnote(numbering:_=>[],notes.join(linebreak()))}
    }
    if present(part("body")){journal-body(part("body"))}
    if present(part("appendix")){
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
    if not meta.is_blind and present(part("acknowledgements")){
      heading(numbering:none)[致谢]
      part("acknowledgements")
    }
    if not meta.is_blind and present(field("conflict_zh")){
      block(width:100%,above:6.4pt,[#strong[利益冲突：]#field("conflict_zh")])
    }
    if present(part("bibliography")){
      heading(numbering:none)[参考文献：]
      set par(justify:false)
      render-bib(part("bibliography"),size:9pt,leading:5.4pt,entry-spacing:5.4pt)
    }
  }
}
