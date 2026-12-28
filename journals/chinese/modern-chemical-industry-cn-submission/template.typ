#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let param(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let orgs=affiliations.map(u=>u.name).filter(filled).dedup()
  let author-line(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in orgs).dedup().map(n=>str(orgs.position(x=>x==n)+1))
    [#if en and filled(a.at("name_en",default:"")) {a.name_en}else{a.name}#if orgs.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{"，"})
  let org-line(en:false)=orgs.enumerate().map(((i,n))=>{
    let u=affiliations.find(v=>v.name==n and filled(v.at("name_en",default:"")))
    [#if orgs.len()>1 {[#(i+1). ]}#if en and u!=none {u.name_en}else{n}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let para(c,font:zh-serif,size:12pt,weight:"regular",where:left,above:0pt,below:6pt,sticky:false)=block(width:100%,sticky:sticky,above:above,below:below,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  para(meta.title,font:zh-strong,size:18pt,weight:"bold",where:center,sticky:true)
  if authors.len()>0 {para(author-line(),where:center,sticky:true)}
  if orgs.len()>0 {para([（#org-line()）],size:10.5pt,where:center)}
  if filled(part("abstract")) {para([#strong[摘要：]#part("abstract")])}
  if meta.keywords_list.len()>0 {para([#strong[关键词：]#meta.keywords_list.join("；")])}
  if filled(param("classification")) {para([中图分类号：#param("classification")],size:10.5pt)}
  if filled(param("title_en")) {para(param("title_en"),font:latin-serif,size:16pt,weight:"bold",where:center,sticky:true,above:6pt)}
  if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {para(author-line(en:true),font:latin-serif,where:center,sticky:true)}
  if orgs.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {para([(#org-line(en:true))],font:latin-serif,size:10.5pt,where:center)}
  if filled(part("abstract-en")) {para([#strong[Abstract:] #part("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0 {para([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  if signed {
    if filled(param("funding")) {para([基金项目：#param("funding")],size:10.5pt)}
    if filled(param("author_bio")) {para([第一作者简介：#param("author_bio")],size:10.5pt)}
    if filled(param("corresponding_bio")) {para([通信作者：#param("corresponding_bio")],size:10.5pt)}
  }
  let body=part("body")
  let heads=if body==none {()}else{body.fields().at("children",default:(body,)).filter(x=>x.func()==heading)}
  let first=heads.at(0,default:none)
  let next-head=heads.at(1,default:none)
  let intro=first!=none and first.body in ([引言],[前言],[绪论]) and (next-head==none or next-head.fields().at("level",default:next-head.fields().at("depth",default:1))==1)
  set heading(numbering:(..a)=>{
    let n=a.pos()
    if intro {if n.first()==1 {return []};n.at(0)-=1}
    n.map(str).join(".")
  },supplement:[节])
  show heading.where(level:1):h=>if intro and h.body in ([引言],[前言],[绪论]) {[]}else{h}
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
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
  if filled(body) {body}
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
  if signed and filled(part("acknowledgements")) {para([#strong[致谢：]#part("acknowledgements")])}
  let manual=part("bib_manual")
  let refs=part("bibliography")
  if filled(refs) {
    para([参考文献],font:zh-strong,weight:"bold",sticky:true,above:6pt)
    render-bib(refs,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
