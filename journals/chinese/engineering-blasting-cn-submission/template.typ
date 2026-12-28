#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let field(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let nonempty(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let addresses=authors.map(a=>a.affiliation_list).flatten()
  let distinct=addresses.map(a=>a.name).filter(nonempty).dedup()
  let author-text(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let refs=a.affiliation_list.map(u=>u.name).filter(n=>n in distinct).dedup().map(n=>str(distinct.position(x=>x==n)+1))
    [#if en and nonempty(a.at("name_en",default:"")) {a.name_en}else{a.name}#if distinct.len()>1 and refs.len()>0 {super(refs.join(","))}]
  }).join(if en {", "}else{"，"})
  let address-text(en:false)=distinct.enumerate().map(((i,n))=>{
    let u=addresses.find(x=>x.name==n and nonempty(x.at("name_en",default:"")))
    [#if distinct.len()>1 {[#(i+1). ]}#if en and u!=none {u.name_en}else{n}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let p(c,size:12pt,font:zh-serif,weight:"regular",where:left,sticky:false,above:0pt,below:6pt)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(size:size,font:font,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  p(meta.title,font:zh-strong,size:18pt,weight:"bold",where:center,sticky:true)
  if authors.len()>0 {p(author-text(),where:center,sticky:true)}
  if distinct.len()>0 {p([（#address-text()）],size:10.5pt,where:center)}
  if nonempty(slot("abstract")) {p([#strong[摘要：]#slot("abstract")],size:10.5pt)}
  if meta.keywords_list.len()>0 {p([#strong[关键词：]#meta.keywords_list.join("；")],size:10.5pt)}
  let indexes=()
  if nonempty(field("classification")) {indexes.push([中图分类号：#field("classification")])}
  if nonempty(field("document_code")) {indexes.push([文献标志码：#field("document_code")])}
  if indexes.len()>0 {p(indexes.join(h(1em)),size:10.5pt)}
  if nonempty(field("title_en")) {p(field("title_en"),size:16pt,font:latin-serif,weight:"bold",where:center,sticky:true,above:6pt)}
  if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {p(author-text(en:true),font:latin-serif,where:center,sticky:true)}
  if distinct.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {p([(#address-text(en:true))],font:latin-serif,size:10.5pt,where:center)}
  if nonempty(slot("abstract-en")) {p([#strong[Abstract:] #slot("abstract-en")],font:latin-serif,size:10.5pt)}
  if meta.keywords_en_list.len()>0 {p([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  if named and ("funding","author_bio","corresponding_bio").any(k=>nonempty(field(k))) {
    footnote(numbering:n=>[\*],{
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
      if nonempty(field("funding")) {[基金项目：#field("funding")];parbreak()}
      if nonempty(field("author_bio")) {[第一作者简介：#field("author_bio")];parbreak()}
      if nonempty(field("corresponding_bio")) {[通信作者：#field("corresponding_bio")]}
    })
  }
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:14pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"（1）",supplement:[式],number-align:right)
  slot("body")
  if nonempty(slot("appendix")) {{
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
  if named and nonempty(slot("acknowledgements")) {p([#strong[致谢：]#slot("acknowledgements")])}
  let manual=slot("bib_manual")
  let refs=slot("bibliography")
  if nonempty(refs) {
    p([参考文献],font:zh-strong,weight:"bold",above:6pt,sticky:true)
    render-bib(refs,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
