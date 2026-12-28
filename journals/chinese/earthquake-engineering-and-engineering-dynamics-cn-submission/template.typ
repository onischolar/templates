#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let filled(x) = x not in (none,"",[],[ ])
  let m(k) = meta.at(k,default:"")
  let content(k) = slots.at(k,default:none)
  let named = not meta.is_blind
  let authors=if named {meta.authors} else {()}
  let items=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=items.map(u=>u.name).filter(filled).dedup()
  let author(a,en:false) = {
    let alias=a.at("name_en",default:"")
    let label=if en and filled(alias) {alias} else {a.name}
    let ids=a.at("affiliation_list",default:()).map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(u=>u==x)+1))
    [#label#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }
  let organisations(en:false) = {
    let places=()
    for (i,u) in units.enumerate() {
      let item=items.find(v=>v.name==u and filled(v.at("name_en",default:"")))
      let name=if en {if item!=none {item.name_en} else {none}} else {u}
      if filled(name) {places.push(if units.len()>1 {[#(i+1). #name]} else {name})}
    }
    places
  }
  // Official Word single-column A4, margins 1134/1474 twips and 5号 Song body,
  // paragraph spacing at least 16 pt. Printed issue is not copied as a publication masthead.
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:56.7pt,y:73.7pt),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  let row(c,face:zh-serif,size:10.5pt,bold:false,at:left,pitch:16pt,gap:6pt,sticky:false,inset:0pt) = block(width:100%,above:0pt,below:gap,sticky:sticky,inset:(x:inset),{
    set text(font:face,size:size,weight:if bold {"bold"} else {"regular"})
    set par(first-line-indent:0pt,leading:calc.max(0pt,pitch - size),spacing:calc.max(0pt,pitch - size),justify:at==left)
    align(at,c)
  })
  if filled(m("innovation")) {row([#strong[创新点：]#m("innovation")],size:10.5pt,gap:12pt)}
  row(meta.title,face:zh-strong,size:20pt,at:center,pitch:28pt,gap:16pt,sticky:true)
  if authors.len()>0 {row(authors.map(a=>author(a)).join("，"),size:14pt,at:center,pitch:20pt,gap:6pt)}
  let cn=organisations()
  if cn.len()>0 {row([（#cn.join("；")）],size:9pt,at:center,pitch:14pt,gap:12pt)}
  // Page-one footer from the actual manuscript specimen. It contains only supplied fields.
  let has-note=named and ("received_date","revised_date","funding","funding_en","author_bio","corresponding_info").any(k=>filled(m(k)))
  set footnote(numbering:n=>str(calc.max(1,n - if has-note {1} else {0})))
  if named {
    let note=()
    let dates=()
    if filled(m("received_date")) {dates.push([#strong[收稿日期：]#m("received_date")])}
    if filled(m("revised_date")) {dates.push([#strong[修回日期：]#m("revised_date")])}
    if dates.len()>0 {note.push(dates.join("；"))}
    if filled(m("funding")) {note.push([#strong[基金项目：]#m("funding")])}
    if filled(m("funding_en")) {note.push([#strong[Supported by: ]#m("funding_en")])}
    if filled(m("author_bio")) {note.push([#strong[作者简介：]#m("author_bio")])}
    if filled(m("corresponding_info")) {note.push([#strong[通信作者：]#m("corresponding_info")])}
    if note.len()>0 {
      show footnote.entry:set text(font:zh-serif,size:8pt)
      show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
      footnote(numbering:_=>[],note.join(linebreak()))
    }
  }
  if filled(content("abstract")) {row([#text(font:zh-strong)[摘 要：]#content("abstract")],size:9pt,pitch:16pt,inset:23pt,gap:2pt)}
  if meta.keywords_list.len()>0 {row([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:9pt,pitch:16pt,inset:23pt,gap:2pt)}
  let codes=()
  if filled(m("clc")) {codes.push([#text(font:zh-strong)[中图分类号：]#m("clc")])}
  if filled(m("document_code")) {codes.push([#text(font:zh-strong)[文献标志码：]#m("document_code")])}
  if codes.len()>0 {row(codes.join(h(2em)),size:9pt,pitch:16pt,inset:23pt,gap:14pt)}
  if filled(m("title_en")) {row(m("title_en"),face:latin-serif,size:14pt,bold:true,at:center,pitch:20pt,gap:12pt,sticky:true)}
  if authors.len()>0 and filled(m("title_en")) {row(authors.map(a=>author(a,en:true)).join(", "),face:latin-serif,size:12pt,at:center,pitch:18pt,gap:6pt)}
  let en=organisations(en:true)
  if en.len()>0 {row([(#en.join("; "))],face:latin-serif,size:9pt,at:center,pitch:14pt,gap:12pt)}
  if filled(content("abstract-en")) {row([#strong[Abstract: ]#content("abstract-en")],face:latin-serif,size:10.5pt,pitch:16pt,gap:4pt)}
  if meta.keywords_en_list.len()>0 {row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],face:latin-serif,size:10.5pt,pitch:16pt,gap:12pt)}

  // The current 2026 issue prints the introductory heading as 0, then chapter 1.
  set heading(numbering:(..n)=>{
    let s=n.pos()
    s.at(0)=s.first()-1
    numbering("1.1.1",..s)
  })
  show heading:set text(font:zh-strong,size:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  show heading:set block(above:8pt,below:5.5pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  set figure(numbering:"1")
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.8em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))

  content("body")
  if filled(content("appendix")) {{
      let ap-content=content("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  if named and filled(content("acknowledgements")) {heading(numbering:none)[致谢];content("acknowledgements")}
  if filled(content("bibliography")) {
    heading(numbering:none)[参考文献：]
    render-bib(content("bibliography"),size:9pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
