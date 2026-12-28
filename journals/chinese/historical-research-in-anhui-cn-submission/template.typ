#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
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
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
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
  set footnote(numbering: page-footnotes("①"))
  let filled(x)=x not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let records=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=records.map(u=>u.name).filter(filled).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  // Dimensions and typographic proportions measured in the 2025 fifth issue.
  let running=if filled(field("running_title")){field("running_title")}else if meta.title.len()<=32{meta.title}else{"安徽史学"}
  set page(width:213mm,height:291mm,margin:(x:26.8mm,top:27mm,bottom:27mm),header:context {
    let n=counter(page).get().first()
    if n>1{
      block(width:100%,{
        set text(font:zh-serif,size:10pt)
        set par(first-line-indent:0pt,leading:2pt,spacing:0pt,justify:false)
        if calc.odd(n){align(right,[· #running ·])}else{align(left,[安徽史学])}
        v(2pt)
        line(length:100%,stroke:.45pt)
      })
    }
  },footer:context{
    let n=counter(page).get().first()
    set text(font:latin-serif,size:10pt)
    align(if calc.odd(n){right}else{left},str(n))
  })
  set text(font:zh-serif,size:10.3pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3.2pt,spacing:3.2pt,justify:true)
  let person(a,en:false)={
    let translation=a.at("name_en",default:"")
    if en and filled(translation){
      let names=translation.split(" ").filter(x=>x!="")
      if a.name.match(regex("[一-龥]"))!=none and names.len()>0{(upper(names.first()),..names.slice(1)).join(" ")}else{translation}
    }else{a.name}
    let membership=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in units).dedup()
    if units.len()>1 and membership.len()>0{super(membership.map(n=>str(units.position(x=>x==n)+1)).join(","))}
  }
  let addresses(en:false)={
    let rows=()
    for (i,n) in units.enumerate(){
      let matching=records.find(u=>u.name==n and filled(u.at("name_en",default:"")))
      let value=if en{if matching!=none{matching.name_en}else{none}}else{n}
      if filled(value){rows.push(if units.len()>1{[#(i+1). #value]}else{value})}
    }
    rows.join(linebreak())
  }
  let center-line(body,font:zh-serif,size:10.3pt,weight:"regular",gap:5pt,sticky:true)=block(width:100%,above:0pt,below:gap,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:3.2pt,spacing:3.2pt,justify:false)
    align(center,body)
  })
  let summary(label,content,en:false)=block(width:100%,above:0pt,below:3pt,pad(x:if en{0pt}else{21pt},{
    set text(font:if en{latin-serif}else{zh-kai},size:8.9pt)
    set par(first-line-indent:(amount:2em,all:false),leading:4.6pt,spacing:4.6pt,justify:true)
    text(font:if en{latin-serif}else{zh-strong},weight:"bold",label)
    content
  }))
  // Historical Research uses circled note numbers restarting on each actual page.
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:7pt,gap:3pt)
  show footnote.entry: set text(font:zh-kai,size:8.9pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4.6pt,spacing:4.6pt,justify:true)
  // The original first page has a distinct spacious title and affiliation block.
  v(40pt)
  center-line(meta.title,font:zh-serif,weight:"bold",size:20pt,gap:if authors.len()>0{36pt}else{18pt})
  if authors.len()>0{
    center-line(authors.map(a=>person(a)).join("　"),size:13.7pt,gap:if units.len()>0{28pt}else{16pt})
    if units.len()>0{center-line([（#addresses()）],font:zh-kai,size:10.3pt,gap:33pt,sticky:false)}
  }
  if filled(part("abstract")){summary("摘　要：",part("abstract"))}
  if meta.keywords_list.len()>0{summary("关键词：",meta.keywords_list.join("；"))}
  let codes=()
  for (key,label) in (("clc","中图分类号："),("document_code","文献标识码："),("article_code","文章编号：")){
    if filled(field(key)){codes.push([#text(font:zh-strong,weight:"bold",label)#field(key)])}
  }
  if codes.len()>0{summary("",codes.join(h(1em)))}
  if not meta.is_blind and filled(field("publication_statement")){
    summary("特别声明：",field("publication_statement"))
  }
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else if n.len()==4{numbering("（1）",n.last())}
    else{numbering("1.1.1",..n)}
  })
  show heading: set text(font:zh-serif,size:10.3pt,weight:"regular")
  show heading.where(level:1): set text(font:zh-strong,weight:"bold")
  show heading.where(level:1): set align(center)
  show heading: set par(first-line-indent:0pt,leading:3.2pt,spacing:3.2pt,justify:false)
  show heading: set block(above:7pt,below:5pt,sticky:true)
  set figure(numbering:"1")
  show figure: set block(above:5pt,below:5pt)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption: set text(font:zh-serif,size:9pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  show math.equation.where(block:true):set block(above:5pt,below:5pt)
  part("body")
  if filled(part("appendix")){render-appendix(part("appendix"))}
  if not meta.is_blind and filled(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  // Published articles have full source notes beneath the text, without a
  // second automatic bibliography. Preserve an expressly supplied manual list.
  if filled(part("bib_manual")){heading(numbering:none)[参考文献];part("bib_manual")}
  if not meta.is_blind{
    for (key,label) in (("funding","基金项目："),("author_bio","作者简介："),("contact_address","联系地址："),("corresponding_info","通信作者：")){
      if filled(field(key)){
        block(width:100%,above:3pt,below:3pt,{
          set text(font:zh-kai,size:8.9pt)
          set par(first-line-indent:(amount:2em,all:false),leading:4.6pt,spacing:4.6pt)
          text(font:zh-strong,weight:"bold",label)
          field(key)
        })
      }
    }
  }
  if filled(field("title_en")){
    center-line(field("title_en"),font:latin-serif,weight:"bold",size:10pt,gap:5pt)
    if authors.len()>0{
      center-line(authors.map(a=>person(a,en:true)).join("　"),font:latin-serif,size:9pt,gap:4pt)
      let en-units=addresses(en:true)
      if filled(en-units){center-line([(#en-units)],font:latin-serif,size:9pt,gap:4pt,sticky:filled(part("abstract-en")))}
    }
  }
  if filled(part("abstract-en")){summary("Abstract: ",part("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0{summary("Key words: ",meta.keywords_en_list.join("; "),en:true)}
}
