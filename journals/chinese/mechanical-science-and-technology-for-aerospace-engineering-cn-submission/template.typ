#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(v)=v not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let institutions=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let names=institutions.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:.85em,bottom-edge:.15em)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let name-with-unit(a,en:false)={
    let english=a.at("name_en",default:"")
    if en and has(english){english}else{a.name}
    let belongs=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in names).dedup()
    if names.len()>1 and belongs.len()>0{super(belongs.map(n=>str(names.position(v=>v==n)+1)).join(","))}
    if a.at("corresponding",default:false){super([\*])}
  }
  let units(en:false)={
    let lines=()
    for (i,n) in names.enumerate(){
      let u=institutions.find(v=>v.name==n and has(v.at("name_en",default:"")))
      let val=if en{if u!=none{u.name_en}else{none}}else{n}
      if has(val){lines.push(if names.len()>1{[#(i+1). #val]}else{val})}
    }
    lines.join(linebreak())
  }
  let centered(body,size:10.5pt,font:zh-serif,weight:"regular",after:5.25pt,sticky:true)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(size:size,font:font,weight:weight)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
    align(center,body)
  })
  let labeled(label,body,en:false)=block(width:100%,above:0pt,below:5.25pt,{
    set text(font:if en{latin-serif}else{zh-serif},size:10pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
    text(font:if en{latin-serif}else{zh-strong},weight:"bold",label)
    body
  })
  let notes=()
  if not meta.is_blind{
    for (key,label) in (("received_date","收稿日期："),("revised_date","修回日期："),("funding","基金项目："),("author_bio","第一作者简介："),("corresponding_info","通讯作者："),("contact_address","通讯地址：")){
      if has(field(key)){notes.push([#label#field(key)])}
    }
  }
  set footnote(numbering:n=>str(calc.max(1,n - if notes.len()>0{1}else{0})))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  if has(field("doi")){labeled("DOI: ",field("doi"),en:true)}
  centered(meta.title,size:16pt,font:zh-strong,weight:"bold",after:8pt)
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}
  if authors.len()>0{
    centered(authors.map(a=>name-with-unit(a)).join("，"),size:12pt)
    if names.len()>0{centered(units(),size:10pt,sticky:false)}
  }
  if has(slot("abstract")){labeled("摘要：",slot("abstract"))}
  if meta.keywords_list.len()>0{labeled("关键词：",meta.keywords_list.join("；"))}
  let codes=()
  for (key,label) in (("clc","中图分类号："),("document_code","文献标识码：")){
    if has(field(key)){codes.push([#label#field(key)])}
  }
  if codes.len()>0{labeled("",codes.join(h(1.5em)))}
  if has(field("title_en")){
    centered(field("title_en"),size:14pt,font:latin-serif,weight:"bold",after:7pt)
    if authors.len()>0{
      centered(authors.map(a=>name-with-unit(a,en:true)).join(", "),size:11pt,font:latin-serif)
      let orgs=units(en:true)
      if has(orgs){centered(orgs,size:10pt,font:latin-serif,sticky:false)}
    }
  }
  if has(slot("abstract-en")){labeled("Abstract: ",slot("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0{labeled("Key words: ",meta.keywords_en_list.join("; "),en:true)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading:set block(above:6pt,below:5.25pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:5.25pt,below:5.25pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  if has(slot("body")){slot("body")}
  if has(slot("appendix")){{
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
  if not meta.is_blind and has(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  if has(slot("bibliography")){
    heading(numbering:none)[参考文献]
    set par(justify:false)
    render-bib(slot("bibliography"),size:9pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
