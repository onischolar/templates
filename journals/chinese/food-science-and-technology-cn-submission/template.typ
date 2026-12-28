#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let has(v)=v not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let authors=if meta.is_blind {()} else {meta.authors}
  let raw=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=raw.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(contents,face:zh-serif,size:11pt,weight:"regular",where:left,gap:6pt,sticky:false)=block(width:100%,above:0pt,below:gap,sticky:sticky,{
    set text(font:face,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:where==left)
    align(where,contents)
  })
  let author(a,en:false)={
    let n=a.at("name_en",default:"")
    if en and has(n){n}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in units).dedup()
    if units.len()>1 and ids.len()>0{super(ids.map(n=>str(units.position(u=>u==n)+1)).join(","))}
    if a.at("corresponding",default:false){super("*")}
  }
  let orgs(en:false)={
    let out=()
    for (i,n) in units.enumerate(){
      let e=raw.find(u=>u.name==n and has(u.at("name_en",default:"")))
      let v=if en{if e!=none{e.name_en}}else{n}
      if has(v){out.push(if units.len()>1{[#(i+1). #v]}else{v})}
    }
    out.join(if en{"; "}else{"；"})
  }
  if not meta.is_blind and has(field("paper_statement")){
    row([#strong[论文说明：]#field("paper_statement")],size:10.5pt,gap:9pt)
  }
  row(meta.title,face:zh-strong,size:18pt,weight:"regular",where:center,gap:12pt,sticky:true)
  if authors.len()>0 {
    row(authors.map(a=>author(a)).join("，"),face:zh-serif,size:11pt,where:center,sticky:true)
    if units.len()>0 {row([（#orgs()）],face:zh-kai,size:10.5pt,where:center,gap:9pt)}
  }
  if not meta.is_blind {
    let notes=()
    for (k,label) in (("received_date","收稿日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","*通信作者："),("contact_address","联系方式：")){
      if has(field(k)){notes.push([#text(font:zh-strong,label)#field(k)])}
    }
    if notes.len()>0 {
      place(bottom,float:true,clearance:7pt,block(width:100%,{
        set text(font:zh-serif,size:9pt)
        set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
        line(length:35%,stroke:.5pt)
        for n in notes{n;parbreak()}
      }))
    }
  }
  if has(part("abstract")){row([#text(font:zh-strong,weight:"bold")[摘要：]#part("abstract")],face:zh-kai,size:10.5pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],face:zh-kai,size:10.5pt)}
  let codes=()
  for (k,label) in (("doi","DOI: "),("clc","中图分类号："),("document_code","文献标志码："),("article_number","文章编号：")){
    if has(field(k)){codes.push([#text(font:zh-strong,label)#field(k)])}
  }
  if codes.len()>0{row(codes.join(h(1.5em)),size:10pt,gap:9pt)}
  if not meta.is_blind and has(field("article_citation")){row([#strong[引文格式：]#field("article_citation")],size:10pt)}
  if has(field("title_en")){
    row(field("title_en"),face:latin-sans,size:14pt,weight:"regular",where:center,gap:8pt,sticky:true)
    if authors.len()>0{
      row(authors.map(a=>author(a,en:true)).join(", "),face:latin-sans,size:11pt,where:center)
      let u=orgs(en:true)
      if has(u){row([( #u )],face:latin-serif,size:10pt,where:center,gap:8pt)}
    }
  }
  if has(part("abstract-en")){row([#strong[Abstract:] #part("abstract-en")],face:latin-serif,size:10.5pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif,size:10.5pt)}
  let body=part("body")
  let first=if has(body){body.at("children",default:(body,)).find(x=>x.func()==heading and x.at("depth",default:1)==1)}else{none}
  let offset=if first!=none and first.body in ([引言],[前言],[绪论]){1}else{0}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()>0{(n.first()-offset,..n.slice(1)).map(str).join(".")}
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading:set block(above:6pt,below:5.25pt,sticky:true)
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  if has(part("body")){part("body")}
  if has(part("appendix")){{
      let ap-content=part("appendix")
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
  if not meta.is_blind and has(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  if has(part("bibliography")){
    row([参考文献],face:zh-strong,size:12pt,weight:"bold",gap:6pt,sticky:true)
    set par(justify:false)
    render-bib(part("bibliography"),size:10pt,leading:5pt,entry-spacing:5pt)
  }
}
