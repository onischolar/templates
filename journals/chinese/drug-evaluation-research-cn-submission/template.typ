#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(page,last)=>if page==0 {none}else{
    block(width:100%,align(left,[表 #counter(figure.where(kind:table)).display()（续）]))
  })
  let filled(v)=v not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let authors=if meta.is_blind {()} else {meta.authors}
  let rawunits=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=rawunits.map(u=>u.name).filter(filled).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let lineblock(contents,face:zh-serif,size:10pt,weight:"regular",inset:0mm,gap:5pt,sticky:true)=block(width:100%,above:0pt,below:gap,inset:(left:inset),sticky:sticky,{
    set text(font:face,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:false)
    align(left,contents)
  })
  let writer(a,en:false)={
    let n=a.at("name_en",default:"")
    if en and filled(n) {n} else {a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in units).dedup()
    if units.len()>1 and ids.len()>0 {super(ids.map(n=>str(units.position(u=>u==n)+1)).join(","))}
    if not en {
      if a.at("equal_contribution",default:false) {super("#")}
      if a.at("corresponding",default:false) {super("*")}
    }
  }
  let orglines(en:false)={
    for (i,n) in units.enumerate() {
      let match=rawunits.find(u=>u.name==n and filled(u.at("name_en",default:"")))
      let name=if en {if match!=none {match.name_en}} else {n}
      if filled(name){
        lineblock(if units.len()>1 {[#(i+1). #name]} else {name},face:if en {latin-serif} else {zh-serif},size:9pt,inset:4mm,gap:2pt,sticky:false)
      }
    }
  }
  let abstractline(label,content,en:false)=block(width:100%,above:0pt,below:4.5pt,{
    set text(font:if en {latin-serif} else {zh-serif},size:9pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
    text(font:if en {latin-serif} else {zh-strong},weight:"bold",label)
    content
  })
  lineblock(meta.title,face:zh-strong,size:15pt,weight:"regular",gap:10pt)
  if authors.len()>0 {
    lineblock(authors.map(a=>writer(a)).join("，"),face:zh-kai,size:10.5pt,inset:4mm,gap:5pt)
    if units.len()>0 {orglines();v(4pt)}
  }
  if not meta.is_blind {
    let notes=()
    for (k,label) in (("received_date","收稿日期："),("funding","基金项目："),("author_bio","作者简介："),("co_first","#共同第一作者："),("corresponding_info","*通信作者："),("contact_address","通讯地址：")) {
      if filled(field(k)) {notes.push([#text(font:zh-strong,label)#field(k)])}
    }
    if notes.len()>0 {
      place(bottom,float:true,clearance:7pt,block(width:100%,{
        set text(font:zh-serif,size:8pt)
        set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
        line(length:35%,stroke:.5pt)
        for n in notes {n;parbreak()}
      }))
    }
  }
  if filled(part("abstract")) {abstractline("摘 要：",part("abstract"))}
  if meta.keywords_list.len()>0 {abstractline("关键词：",meta.keywords_list.join("；"))}
  let codes=()
  for (k,label) in (("clc","中图分类号："),("document_code","文献标志码："),("article_number","文章编号：")){
    if filled(field(k)) {codes.push([#text(font:zh-strong,label)#field(k)])}
  }
  if codes.len()>0 {abstractline("",codes.join(h(1.5em)))}
  if filled(field("doi")) {abstractline("DOI: ",field("doi"),en:true)}
  if filled(field("title_en")){
    v(7pt)
    lineblock(field("title_en"),face:latin-serif,size:14pt,weight:"bold",gap:9pt)
    if authors.len()>0 {
      lineblock(authors.map(a=>writer(a,en:true)).join(", "),face:latin-serif,size:10.5pt,inset:4mm)
      orglines(en:true)
      v(4pt)
    }
  }
  if filled(part("abstract-en")) {abstractline("Abstract: ",part("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0 {abstractline("Key words: ",meta.keywords_en_list.join("; "),en:true)}
  let body=part("body")
  let first=if filled(body){body.at("children",default:(body,)).find(x=>x.func()==heading and x.at("depth",default:1)==1)}else{none}
  let introduction=first!=none and first.body in ([引言],[前言],[绪论])
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()>0{
      if introduction and n.first()==1 and n.len()==1 {none}
      else {(n.first()-if introduction {1}else{0},..n.slice(1)).map(str).join(".")}
    }
  })
  show heading.where(level:1):set text(font:zh-strong,size:11pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading.where(level:1):set block(above:6pt,below:5.25pt,sticky:true)
  show heading.where(level:2):set block(above:5.25pt,below:5.25pt,sticky:true)
  let inline-title(it)=context {
    let n=if it.numbering!=none {numbering(it.numbering,..counter(heading).at(it.location()))} else {[]}
    [#h(-21pt)#text(font:zh-strong,size:10.5pt)[#n#h(1em)#it.body]#h(1em)]
  }
  show heading.where(level:3):it=>inline-title(it)
  show heading.where(level:4):it=>inline-title(it)
  show heading.where(level:5):it=>inline-title(it)
  show ref:it=>{
    if introduction and it.element!=none and it.element.func()==heading and it.element.body==first.body {link(it.target,it.element.body)}
    else {it}
  }
  set figure(numbering:"1")
  show figure:set block(above:5.25pt,below:5.25pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  show: oni-caption-en-above
  set math.equation(numbering:"(1)",number-align:end)
  if filled(body) {oni-run-in-headings(body,levels:(3,4,5))}
  if filled(part("appendix")) {{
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
        oni-run-in-headings(run.join(),levels:(3,4,5))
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
  if not meta.is_blind and filled(part("acknowledgements")) {heading(numbering:none)[致谢];part("acknowledgements")}
  if not meta.is_blind {
    for (k,label) in (("ethics_statement","伦理声明　"),("aigc_statement","人工智能使用声明　"),("conflict_zh","利益冲突　")){
      if filled(field(k)) {
        block(width:100%,above:5pt,below:5pt,{
          set text(font:zh-kai,size:9.5pt)
          set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
          text(font:zh-strong,weight:"bold",label)
          field(k)
        })
      }
    }
  }
  if filled(part("bibliography")){
    block(width:100%,above:6pt,below:5pt,sticky:true,text(font:zh-strong,size:10pt,weight:"bold")[参考文献])
    set par(justify:false)
    render-bib(part("bibliography"),size:9pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
