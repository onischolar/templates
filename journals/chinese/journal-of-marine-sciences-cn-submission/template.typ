#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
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
  let filled(v)=v not in (none,"",[],[ ])
  let param(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let primary=if meta.is_blind{()}else{meta.authors}
  let orgs=primary.map(a=>a.at("affiliation_list",default:())).flatten()
  let names=orgs.map(u=>u.name).filter(filled).dedup()
  set document(title:meta.title,author:primary.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let name(a,en:false)={
    let translation=a.at("name_en",default:"")
    if en and filled(translation){translation}else{a.name}
    let found=a.at("affiliation_list",default:()).map(x=>x.name).filter(n=>n in names).dedup()
    if names.len()>1 and found.len()>0{super(found.map(n=>str(names.position(v=>v==n)+1)).join(","))}
    if a.at("corresponding",default:false){super([\*])}
  }
  let unit-list(en:false)={
    let result=()
    for (i,n) in names.enumerate(){
      let match=orgs.find(x=>x.name==n and filled(x.at("name_en",default:"")))
      let v=if en{if match!=none{match.name_en}else{none}}else{n}
      if filled(v){result.push(if names.len()>1{[#(i+1). #v]}else{v})}
    }
    result.join(linebreak())
  }
  let title-line(body,font:zh-serif,size:12pt,weight:"regular",after:6pt,sticky:true)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    align(center,body)
  })
  let summary(label,body,en:false)=block(width:100%,above:0pt,below:6pt,{
    set text(font:if en{latin-serif}else{zh-serif},size:11pt)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:true)
    text(font:if en{latin-serif}else{zh-strong},weight:"bold",label)
    body
  })
  let notes=()
  if not meta.is_blind{
    for (k,label) in (("received_date","收稿日期："),("revised_date","修回日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","通讯地址：")){
      if filled(param(k)){notes.push([#label#param(k)])}
    }
  }
  set footnote(numbering:n=>numbering("①",calc.max(1,n - (if notes.len()>0{1}else{0}))))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  if filled(param("doi")){summary("DOI: ",param("doi"),en:true)}
  title-line(meta.title,font:zh-strong,size:18pt,weight:"bold",after:9pt)
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}
  if primary.len()>0{
    title-line(primary.map(a=>name(a)).join("，"))
    if names.len()>0{title-line([( #unit-list() )],size:10.5pt,sticky:false)}
  }
  if filled(slot("abstract")){summary("摘　要：",slot("abstract"))}
  if meta.keywords_list.len()>0{summary("关键词：",meta.keywords_list.join("；"))}
  if filled(param("clc")) or filled(param("document_code")){
    let items=()
    for (k,n) in (("clc","中图分类号："),("document_code","文献标志码：")){
      if filled(param(k)){items.push([#n#param(k)])}
    }
    summary("",items.join(h(2em)))
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:7pt,below:6pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  if filled(slot("body")){slot("body")}
  if filled(slot("appendix")){render-appendix(slot("appendix"))}
  if filled(slot("bibliography")){
    heading(numbering:none)[参考文献]
    set par(justify:false)
    render-bib(slot("bibliography"),size:10pt,leading:5pt,entry-spacing:5pt)
  }
  if not meta.is_blind and filled(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  if filled(param("title_en")){
    title-line(param("title_en"),font:latin-serif,size:16pt,weight:"bold",after:8pt)
    if primary.len()>0{
      title-line(primary.map(a=>name(a,en:true)).join(", "),font:latin-serif)
      let u=unit-list(en:true)
      if filled(u){title-line([( #u )],font:latin-serif,size:10.5pt,sticky:false)}
    }
  }
  if filled(slot("abstract-en")){summary("Abstract: ",slot("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0{summary("Key words: ",meta.keywords_en_list.join("; "),en:true)}
  if filled(slot("abstract-en-zh")){summary("英文摘要中译文：",slot("abstract-en-zh"))}
}
