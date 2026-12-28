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
  set footnote(numbering: page-footnotes("①"))
  let present(v)=v not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let sect(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=raw.map(u=>u.name).filter(present).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(b,face:zh-serif,fs:12pt,weight:"regular",where:left,gap:6pt,sticky:false)=block(width:100%,above:0pt,below:gap,sticky:sticky,{
    set text(font:face,size:fs,weight:weight)
    set par(first-line-indent:0pt,leading:fs*.5,spacing:fs*.5,justify:where==left)
    align(where,b)
  })
  let author-name(a,en:false)={
    let n=a.at("name_en",default:"")
    if en and present(n){n}else{a.name}
    let ns=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in units).dedup()
    if units.len()>1 and ns.len()>0{
      super(ns.map(n=>str(units.position(u=>u==n)+1)).join(","))
    }
  }
  let org-text(en:false)={
    let out=()
    for (i,n) in units.enumerate(){
      let u=raw.find(v=>v.name==n and present(v.at("name_en",default:"")))
      let name=if en{if u!=none{u.name_en}}else{n}
      if present(name){out.push(if units.len()>1{[#(i+1). #name]}else{name})}
    }
    out.join(if en{"; "}else{"；"})
  }
  row(meta.title,face:zh-strong,fs:22pt,weight:"bold",where:center,gap:20pt,sticky:true)
  if present(val("subtitle")){row([——#val("subtitle")],fs:14pt,where:center,sticky:true)}
  if authors.len()>0{
    row(authors.map(a=>a.name).join("　"),face:zh-kai,fs:14pt,where:center,gap:18pt)

  }
  let codes=()
  for (k,l) in (("clc","中图分类号："),("document_code","文献标识码："),("article_number","文章编号：")){
    if present(val(k)){codes.push([#strong(l)#val(k)])}
  }
  if present(sect("abstract")) or meta.keywords_list.len()>0 or codes.len()>0{
    block(width:100%,inset:(left:8mm,right:8mm,top:3pt,bottom:3pt),above:6pt,below:12pt,{
      line(length:100%,stroke:.5pt)
      if present(sect("abstract")){row([#strong[摘要：]#sect("abstract")],fs:10.5pt)}
      if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],fs:10.5pt)}
      if codes.len()>0{row(codes.join(h(1.5em)),fs:10.5pt)}
      line(length:100%,stroke:.5pt)
    })
  }
  let details=()
  if not meta.is_blind{
    for (k,l) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系方式：")){
      if present(val(k)){details.push([#l#val(k)])}
    }
    if units.len()>0{details.push([工作单位：#org-text()])}
  }
  if details.len()>0{
    context{
      let note=block(width:100%,{
        line(length:35%,stroke:.5pt)
        for d in details{row(d,fs:9pt,gap:3pt)}
      })
      if measure(note,width:159.2mm).height < 70mm{
        place(bottom,float:true,clearance:7pt,note)
      }else{note}
    }
  }
  // Editorial instructions specify circled notes renewed each page.
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:9pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()>0{
      let a=n.last()
      if n.len()==1{numbering("一、",a)}
      else if n.len()==2{[（#numbering("一",a)）]}
      else if n.len()==3{[#a.]}
      else if n.len()==4{[(#a)]}
      else{numbering("①",a)}
    }
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(font:zh-kai,weight:"regular",size:12pt)
  show heading.where(level:2):set block(inset:(left:2em))
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show: oni-figures.with(layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:4pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if present(sect("body")){sect("body")}
  if present(sect("appendix")){render-appendix(sect("appendix"))}
  if not meta.is_blind and present(sect("acknowledgements")){heading(numbering:none)[致谢];sect("acknowledgements")}
  if present(sect("bib_manual")){
    heading(numbering:none)[参考文献]
    sect("bib_manual")
  }
  if present(val("title_en")) or present(sect("abstract-en")) or meta.keywords_en_list.len()>0{
    if present(val("title_en")){
      row(val("title_en"),face:latin-serif,fs:14pt,weight:"bold",where:center,gap:12pt,sticky:true)
      if authors.len()>0{
        row(authors.map(a=>author-name(a,en:true)).join(", "),face:latin-serif,fs:11pt,where:center)
        let u=org-text(en:true)
        if present(u){row([(#u)],face:latin-serif,fs:10.5pt,where:center)}
      }
    }
    if present(sect("abstract-en")){row([#strong[Abstract: ]#sect("abstract-en")],face:latin-serif,fs:10.5pt)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif,fs:10.5pt)}
  }
}
