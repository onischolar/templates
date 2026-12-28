#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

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
  let exists(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let content-of(k)=slots.at(k,default:none)
  let people=if meta.is_blind {()}else{meta.authors}
  let units=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let names=units.map(u=>u.name).filter(exists).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let item(c,fs:12pt,face:zh-serif,weight:"regular",al:left,after:6pt,sticky:false)=block(width:100%,below:after,sticky:sticky,{
    set text(font:face,size:fs,weight:weight)
    set par(first-line-indent:0pt,leading:fs*.5,spacing:fs*.5,justify:al==left)
    align(al,c)
  })
  let author(a,en:false)={
    let translated=a.at("name_en",default:"")
    if en and exists(translated) {translated}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in names).dedup()
    if names.len()>1 and ids.len()>0 {super(ids.map(n=>str(names.position(u=>u==n)+1)).join(","))}
    if a.at("corresponding",default:false) {super("*")}
  }
  let unit-list(en:false)={
    let out=()
    for (i,n) in names.enumerate(){
      let tr=units.find(u=>u.name==n and exists(u.at("name_en",default:"")))
      let v=if en {if tr!=none {tr.name_en}}else{n}
      if exists(v){out.push(if names.len()>1 {[#(i+1). #v]}else{v})}
    }
    out.join(if en {"; "}else{"；"})
  }
  item(meta.title,fs:20pt,face:zh-strong,weight:"bold",al:center,after:11pt,sticky:true)
  if people.len()>0 {
    item(people.map(a=>author(a)).join("，"),fs:12pt,face:zh-kai,al:center,after:7pt,sticky:true)
    if names.len()>0 {item([（#unit-list()）],fs:10.5pt,al:center,after:9pt)}
  }
  if exists(content-of("abstract")) {
    item([#strong[摘要：]#content-of("abstract")],fs:10.5pt,sticky:meta.keywords_list.len()>0,after:5pt)
  }
  if meta.keywords_list.len()>0 {
    item([#strong[关键词：]#meta.keywords_list.join("；")],fs:10.5pt,after:5pt)
  }
  if exists(val("clc")) or exists(val("document_code")) {
    item({
      if exists(val("clc")){[#strong[中图分类号：]#val("clc")]}
      if exists(val("document_code")){h(3em);[#strong[文献标识码：]#val("document_code")]}
    },fs:10.5pt,after:8pt)
  }
  if exists(val("title_en")) or exists(content-of("abstract-en")) or meta.keywords_en_list.len()>0 {
    if exists(val("title_en")) {item(val("title_en"),fs:15pt,face:latin-serif,weight:"bold",al:center,after:8pt,sticky:true)}
    if people.len()>0 {
      item(people.map(a=>author(a,en:true)).join(", "),fs:11pt,face:latin-serif,al:center,sticky:true)
      let tr=unit-list(en:true)
      if exists(tr) {item([(#tr)],fs:10.5pt,face:latin-serif,al:center)}
    }
    if exists(content-of("abstract-en")) {
      item([#strong[Abstract: ]#content-of("abstract-en")],fs:10.5pt,face:latin-serif,sticky:meta.keywords_en_list.len()>0,after:5pt)
    }
    if meta.keywords_en_list.len()>0 {item([#strong[Key words: ]#meta.keywords_en_list.join("; ")],fs:10.5pt,face:latin-serif,after:9pt)}
  }

  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading:set align(left)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:7.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    p.words
    if p.kind==table {
      block(width:100%,sticky:true,below:6pt,align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none {block(width:100%,above:3pt,align(left,text(size:.85em,p.note)))}
    p.footnotes
  })
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  if exists(content-of("body")) {content-of("body")}
  if exists(content-of("appendix")) {render-appendix(content-of("appendix"))}
  if not meta.is_blind and exists(content-of("acknowledgements")) {heading(numbering:none)[致谢];content-of("acknowledgements")}
  if exists(content-of("bibliography")) {
    heading(numbering:none)[参考文献]
    render-bib(content-of("bibliography"),size:10.5pt,leading:4pt,entry-spacing:4pt)
  }
  // The journal's published submission instructions list these after references.
  if not meta.is_blind {
    for (k,label) in (("funding","基金项目："),("author_bio","第一作者简介："),("corresponding_info","通信作者简介："),("contact_address","联系信息：")){
      if exists(val(k)) {item([#strong[#label]#val(k)],fs:10.5pt,after:5pt)}
    }
  }
}
