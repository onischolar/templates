#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let present(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let all-aff=authors.map(a=>a.affiliation_list).flatten()
  let units=all-aff.map(u=>u.name).filter(present).dedup()
  let display-names(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let numbers=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and present(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and numbers.len()>0 {super(numbers.join(","))}]
  }).join(if en {", "}else{"，"})
  let display-units(en:false)=units.enumerate().map(((i,n))=>{
    let u=all-aff.find(v=>v.name==n and present(v.at("name_en",default:"")))
    [#if units.len()>1 {[#(i+1). ]}#if en and u!=none {u.name_en}else{n}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  row(meta.title,size:18pt,font:zh-strong,weight:"bold",where:center,sticky:true)
  if authors.len()>0 {row(display-names(),where:center,sticky:true)}
  if units.len()>0 {row([（#display-units()）],size:10.5pt,where:center)}
  if present(s("abstract")) {row([#strong[\[摘要\]]　#s("abstract")],size:10.5pt)}
  if meta.keywords_list.len()>0 {row([#strong[\[关键词\]]　#meta.keywords_list.join("；")],size:10.5pt)}
  let index=()
  if present(m("classification")) {index.push([\[中图分类号\]　#m("classification")])}
  if present(m("document_code")) {index.push([\[文献标志码\]　#m("document_code")])}
  if index.len()>0 {row(index.join(h(1em)),size:10.5pt)}
  if present(m("title_en")) {row(m("title_en"),size:16pt,font:latin-serif,weight:"bold",where:center,sticky:true,above:6pt)}
  if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(display-names(en:true),font:latin-serif,where:center,sticky:true)}
  if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row([(#display-units(en:true))],font:latin-serif,size:10.5pt,where:center)}
  if present(s("abstract-en")) {row([#strong[\[Abstract\]]　#s("abstract-en")],font:latin-serif,size:10.5pt)}
  if meta.keywords_en_list.len()>0 {row([#strong[\[Keywords\]]　#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  if named and ("funding","author_bio","corresponding_bio").any(k=>present(m(k))) {
    footnote(numbering:n=>[\*],{
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
      if present(m("funding")) {[基金项目：#m("funding")];parbreak()}
      if present(m("author_bio")) {[作者简介：#m("author_bio")];parbreak()}
      if present(m("corresponding_bio")) {[通信作者：#m("corresponding_bio")]}
    })
  }
  set heading(numbering:"1.1",supplement:[节])
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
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
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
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
  if named and present(s("acknowledgements")) {row([#strong[致谢：]#s("acknowledgements")])}
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if present(refs) {
    row([\[参考文献\]],font:zh-strong,weight:"bold",sticky:true,above:6pt)
    render-bib(refs,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
