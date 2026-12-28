#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let field(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let names=affiliations.map(u=>u.name).filter(has).dedup()
  let english(n)=affiliations.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let authors-line(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:""))).map(a=>{
    let links=a.affiliation_list.map(u=>names.position(n=>n==u.name)).filter(i=>i!=none).map(i=>str(i+1)).dedup()
    [#if en {a.name_en}else{a.name}#if names.len()>1 and links.len()>0 {super(links.join(","))}#if a.at("corresponding",default:false) {super("*")}]
  }).join(if en {[, ]}else{[，]})
  let institutions(en:false)=names.enumerate().filter(((i,n))=>not en or english(n)!=none).map(((i,n))=>[
    #if names.len()>1 { [#(i+1). ] }
    #if en {english(n).name_en}else{n}
  ]).join(if en {[; ]}else{[；]})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:20mm,bottom:16mm,left:16mm,right:16mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:2.1pt,spacing:2.1pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,bold:false,where:left,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:if bold {"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:0.2em,spacing:0.2em,justify:where==left)
    align(where,c)
  })
  // The supplied submission Word lists the editorial details before the title.
  if named {
    if has(field("funding")) {row([#strong[基金项目：]#field("funding")],size:7.5pt)}
    if has(field("author_bio")) {row([#strong[作者简介：]#field("author_bio")],size:7.5pt)}
    for a in authors {
      if has(a.at("email",default:"")) {row([#a.name　Email：#a.email],size:7.5pt)}
    }
    if has(field("correspondence")) {row([#strong[联系人、地址和邮编：]#field("correspondence")],size:7.5pt)}
    if has(field("contributions")) {row([#strong[作者贡献声明：]#field("contributions")],size:7.5pt,below:4pt)}
  }
  row(meta.title,size:18pt,bold:true,where:center,above:6pt,sticky:true)
  if has(field("subtitle")) {row([——#field("subtitle")],size:16pt,where:center,sticky:true)}
  if authors.len()>0 {row(authors-line(),size:14pt,font:zh-kai,where:center,above:3pt,below:7.8pt,sticky:true)}
  if names.len()>0 {row([（#institutions()）],size:9pt,where:center)}
  if has(part("abstract")) {row([#text(font:zh-strong,weight:"bold")[摘要：]#part("abstract")],size:9pt,font:zh-kai,above:4pt)}
  if meta.keywords_list.len()>0 {row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:9pt,font:zh-kai)}
  if has(field("classification")) or has(field("document_code")) or (named and has(field("article_number"))) {
    row([
      #if has(field("classification")) {[#text(font:zh-strong)[中图分类号：]#field("classification")　]}
      #if has(field("document_code")) {[#text(font:zh-strong)[文献标识码：]#field("document_code")　]}
      #if named and has(field("article_number")) {[#text(font:zh-strong)[文章编号：]#field("article_number")]}
    ],size:9pt,below:4pt)
  }
  let body=part("body")
  let headings=if body==none {()}else{body.fields().at("children",default:(body,)).filter(v=>v.func()==heading)}
  let first=headings.at(0,default:none)
  let intro=first!=none and first.body in ([引言],[前言],[绪论])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro {
      if n.len()==1 and n.first()==1 {return []}
      n.at(0)-=1
    }
    numbering("1.1",..n)
  },supplement:[节])
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-kai)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:4pt,below:3pt,sticky:true)
  set math.equation(numbering:"(1)",supplement:[式])
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(font:zh-strong,size:7.5pt)
  show figure.where(kind:table):it=>{
    show figure.caption:set text(font:zh-strong,size:9pt)
    it
  }
  show figure.caption:set par(first-line-indent:0pt,leading:2pt)
  show figure.caption:set align(center)
  show figure:set block(above:4pt,below:4pt)
  // This journal requires complete cell borders, unlike a three-line table.
  set table(align:left+top,stroke:0.5pt)
  show table.cell:set table.cell(stroke:0.5pt)
  show table.cell:set align(left+top)
  show table:set text(font:zh-serif,size:7.5pt)
  show table:set par(first-line-indent:0pt,leading:2pt,justify:false)
  body
  if has(part("appendix")) {{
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
  if named and has(part("acknowledgements")) {heading(numbering:none)[致谢];part("acknowledgements")}
  let refs=if has(part("bibliography")) {part("bibliography")}else{part("bib_manual")}
  if has(refs) {
    row([参考文献],font:zh-strong,size:10.5pt,bold:true,where:center,above:5pt,below:3pt,sticky:true)
    set par(justify:false)
    render-bib(refs,size:9pt,leading:2pt,entry-spacing:2pt)
  }
  // Latest October 2026 instructions explicitly put references before English abstract.
  if has(field("title_en")) or has(part("abstract-en")) or meta.keywords_en_list.len()>0 {
    set text(font:latin-serif,lang:"en")
    if has(field("title_en")) {row(field("title_en"),size:12pt,font:latin-serif,bold:true,where:center,above:7pt,sticky:true)}
    if has(field("subtitle_en")) {row([—#field("subtitle_en")],size:9pt,font:latin-serif,where:center,sticky:true)}
    if authors.any(a=>has(a.at("name_en",default:""))) {row(authors-line(en:true),size:10.5pt,font:latin-serif,where:center,sticky:true)}
    if names.any(n=>english(n)!=none) {row(text(style:"italic",[(#institutions(en:true))]),size:9pt,font:latin-serif,where:center,sticky:true)}
    if has(part("abstract-en")) {row([#strong[Abstract:] #part("abstract-en")],size:9pt,font:latin-serif,above:3pt)}
    if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],size:9pt,font:latin-serif)}
  }
}
