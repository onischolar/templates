#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let present(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let orgs=aff.map(u=>u.name).filter(present).dedup()
  let name-list(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in orgs).dedup().map(n=>str(orgs.position(x=>x==n)+1))
    [#if en and present(a.at("name_en",default:"")) {a.name_en}else{a.name}#if orgs.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{"，"})
  let org-list(en:false)=orgs.enumerate().map(((i,n))=>{
    let e=aff.find(u=>u.name==n and present(u.at("name_en",default:"")))
    [#if orgs.len()>1 {[#(i+1). ]}#if en and e!=none {e.name_en}else{n}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let frame(c,size:12pt,font:zh-serif,weight:"regular",align-to:left,sticky:false,above:0pt,below:6pt)=block(width:100%,sticky:sticky,above:above,below:below,{
    set text(size:size,font:font,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:align-to==left)
    align(align-to,c)
  })
  frame(meta.title,size:18pt,font:zh-strong,weight:"bold",align-to:center,sticky:true)
  if authors.len()>0 {frame(name-list(),align-to:center,sticky:true)}
  if orgs.len()>0 {frame([（#org-list()）],size:10.5pt,align-to:center)}
  if present(s("abstract")) {frame([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {frame([#strong[关键词：]#meta.keywords_list.join("；")],size:10.5pt)}
  if present(m("classification")) {frame([中图分类号：#m("classification")],size:10.5pt)}
  if present(m("title_en")) {frame(m("title_en"),font:latin-serif,size:16pt,weight:"bold",align-to:center,sticky:true,above:6pt)}
  if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {frame(name-list(en:true),font:latin-serif,align-to:center,sticky:true)}
  if orgs.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {frame([(#org-list(en:true))],font:latin-serif,size:10.5pt,align-to:center)}
  if present(s("abstract-en")) {frame([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0 {frame([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  if signed {
    if present(m("funding")) {frame([基金项目：#m("funding")],size:9pt)}
    if present(m("funding_en")) {frame([Funding: #m("funding_en")],font:latin-serif,size:9pt)}
    if present(m("author_bio")) {frame([作者简介：#m("author_bio")],size:9pt)}
    if present(m("corresponding_bio")) {frame([通信作者：#m("corresponding_bio")],size:9pt)}
  }
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"（1）",supplement:[式],number-align:right)
  s("body")
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if present(s("appendix")) {render-appendix(s("appendix"))}
  if signed and present(s("acknowledgements")) {frame([#strong[致谢：]#s("acknowledgements")])}
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if present(refs) {
    frame([参考文献],font:zh-strong,weight:"bold",sticky:true,above:6pt)
    render-bib(refs,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
