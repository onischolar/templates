#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let present(x)=x not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let authors=if meta.is_blind {()}else{meta.authors}
  let units=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let unit-names=units.map(u=>u.name).filter(present).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let line-row(c,size:12pt,face:zh-serif,weight:"regular",alignment:left,after:6pt,sticky:false)=block(width:100%,below:after,sticky:sticky,{
    set text(font:face,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:alignment==left)
    align(alignment,c)
  })
  let author-name(a,en:false)={
    let tr=a.at("name_en",default:"")
    if en and present(tr) {tr}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in unit-names).dedup()
    if unit-names.len()>1 and ids.len()>0 {super(ids.map(n=>str(unit-names.position(u=>u==n)+1)).join(","))}
  }
  let unit-text(en:false)={
    let lines=()
    for (i,n) in unit-names.enumerate(){
      let tr=units.find(u=>u.name==n and present(u.at("name_en",default:"")))
      let v=if en {if tr!=none {tr.name_en}}else{n}
      if present(v) {lines.push(if unit-names.len()>1 {[#(i+1). #v]}else{v})}
    }
    lines.join(if en {"; "}else{"；"})
  }
  line-row(meta.title,size:20pt,face:zh-strong,weight:"bold",alignment:center,after:10pt,sticky:true)
  if present(field("subtitle")) {
    line-row([——#field("subtitle")],size:14pt,face:zh-serif,alignment:center,after:9pt,sticky:true)
  }
  if authors.len()>0 {
    line-row(authors.map(a=>author-name(a)).join("　"),size:14pt,face:zh-kai,alignment:center,after:7pt,sticky:true)
    if unit-names.len()>0 {line-row([（#unit-text()）],size:10.5pt,alignment:center,after:8pt,sticky:present(slot("abstract")))}
  }
  if present(slot("abstract")) {
    line-row([#strong[摘　要：]#slot("abstract")],size:10.5pt,after:5pt,sticky:meta.keywords_list.len()>0)
  }
  if meta.keywords_list.len()>0 {line-row([#strong[关键词：]#meta.keywords_list.join("；")],size:10.5pt,after:5pt)}
  if not meta.is_blind {
    for (k,l) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系信息：")) {
      if present(field(k)) {line-row([#strong[#l]#field(k)],size:10.5pt,after:4pt)}
    }
  }

  // The official footnote rules use circled numbers; article pages restart at ①.
  set footnote.entry(separator:line(length:100%,stroke:.45pt),clearance:7pt,indent:0pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  let heading-num(..a)={
    let nums=a.pos()
    if nums.len()==1 {numbering("一",nums.last())}
    else if nums.len()==2 {numbering("（一）",nums.last())}
    else if nums.len()==3 {numbering("1.",nums.last())}
    else {numbering("（1）",nums.last())}
  }
  set heading(numbering:heading-num)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(font:zh-kai,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:9pt,below:8pt,sticky:true)
  show heading.where(level:1):set block(inset:(left:2em))
  show heading.where(level:2):set block(inset:(left:2em))
  show heading.where(level:3):set block(inset:(left:2em))
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show: oni-figures.with(layout:p=>{
    p.words
    if p.kind==table {
      block(width:100%,sticky:true,below:5pt,align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none {block(width:100%,above:3pt,align(left,text(size:.85em,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if present(slot("body")) {slot("body")}
  if present(slot("appendix")) {{
      let ap-content=slot("appendix")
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
  if not meta.is_blind and present(slot("acknowledgements")) {heading(numbering:none)[致谢];slot("acknowledgements")}
  // Since 2020, scholarly citations are mixed with explanatory notes; no automatic end list.
  if present(slot("bib_manual")) {heading(numbering:none)[参考文献];slot("bib_manual")}
  if present(field("title_en")) or present(slot("abstract-en")) or meta.keywords_en_list.len()>0 {
    if present(field("title_en")) {line-row(field("title_en"),size:14pt,face:latin-serif,weight:"bold",alignment:center,after:8pt,sticky:true)}
    if authors.len()>0 {
      line-row(authors.map(a=>author-name(a,en:true)).join(", "),size:11pt,face:latin-serif,alignment:center,sticky:true)
      let tr=unit-text(en:true)
      if present(tr) {line-row([(#tr)],size:10.5pt,face:latin-serif,alignment:center,sticky:present(slot("abstract-en")))}
    }
    if present(slot("abstract-en")) {line-row([#strong[Abstract: ]#slot("abstract-en")],size:10.5pt,face:latin-serif,sticky:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0 {line-row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],size:10.5pt,face:latin-serif)}
  }
}
