#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  let supplied(value)=value not in (none,"",[],[ ])
  let field(key)=meta.at(key,default:"")
  let part(key)=slots.at(key,default:none)
  let authors=if meta.is_blind {()} else {meta.authors}
  let organizations=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let unit-names=organizations.map(a=>a.name).filter(supplied).dedup()
  let lead-name=if authors.len()>0 {authors.first().name + if authors.len()>1 {"等："}else{"："}}else{""}
  let short-title=if meta.title.len()>26 {"沉 积 学 报"}else{lead-name+meta.title}
  set document(title:meta.title,author:authors.map(a=>a.name))
  // Geometry and fonts follow the archived single-column accepted manuscript;
  // the 2026 official author–year format and recent journal paper set content order.
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),numbering:"1",number-align:bottom+center,header:context {
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,justify:false)
    if counter(page).get().first()==1 {
      align(center,[沉 积 学 报#linebreak()#text(font:latin-serif)[ACTA SEDIMENTOLOGICA SINICA]])
    } else {
      align(center,if calc.rem(counter(page).get().first(),2)==0 {short-title}else{[沉 积 学 报]})
    }
    line(length:100%,stroke:.45pt)
  })
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:12.9pt,spacing:12.9pt)
  let author-name(a,english:false)={
    let raw=a.at("name_en",default:"")
    if english and supplied(raw){
      let items=raw.split(" ").filter(supplied)
      if a.name.match(regex("[一-龥]"))!=none and items.len()>0 { (upper(items.first()),..items.slice(1)).join(" ") } else {raw}
    }else{a.name}
    let belong=a.at("affiliation_list",default:()).map(x=>x.name).filter(x=>x in unit-names).dedup()
    if belong.len()>0{super(belong.map(x=>str(unit-names.position(u=>u==x)+1)).join(","))}
    if a.at("corresponding",default:false){super([\*])}
  }
  let institutions(english:false)={
    let rows=()
    for (i,n) in unit-names.enumerate(){
      let obj=organizations.find(x=>x.name==n and supplied(x.at("name_en",default:"")))
      let label=if english{if obj!=none{obj.name_en}else{none}}else{n}
      if supplied(label){rows.push([#(i+1). #label])}
    }
    rows.join(linebreak())
  }
  let left-line(body,font:zh-serif,size:10.5pt,weight:"regular",after:6pt,sticky:true)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    align(left,body)
  })
  let abstract-line(label,body,english:false)=block(width:100%,above:0pt,below:4.5pt,{
    set text(font:if english{latin-serif}else{zh-serif},size:if english{9pt}else{9pt})
    set par(first-line-indent:0pt,leading:5.3pt,spacing:5.3pt,justify:true)
    text(font:if english{latin-serif}else{zh-strong},weight:"bold",label)
    body
  })
  let title-ids=()
  for (key,label) in (("article_code","文章编号："),("doi","DOI：")){
    if supplied(field(key)){title-ids.push([#label#field(key)])}
  }
  if title-ids.len()>0 {left-line(title-ids.join(h(1.5em)),font:zh-strong,size:10.5pt)}
  left-line(meta.title,font:zh-strong,size:18pt,weight:"bold",after:10pt)
  if authors.len()>0 {
    left-line(authors.map(a=>author-name(a)).join("，"),font:zh-fangsong,size:14pt,after:3pt)
    if unit-names.len()>0 {left-line(institutions(),size:7.5pt,after:9pt,sticky:false)}
  }
  let foot=()
  if not meta.is_blind {
    for (key,label) in (("received_date","收稿日期："),("revised_date","修回日期："),("accepted_date","录用日期："),("funding","基金项目："),("funding_en","Foundation: ")){
      if supplied(field(key)){foot.push([#label#field(key)])}
    }
  }
  let has-foot=foot.len()>0
  set footnote(numbering:n=>str(calc.max(1,n - if has-foot {1}else{0})))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:7pt,gap:3pt)
  show footnote.entry: set text(font:zh-serif,size:7.5pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  if has-foot {footnote(numbering:_=>[],foot.join(linebreak()))}
  if supplied(part("abstract")){abstract-line("摘 要  ",part("abstract"))}
  if meta.keywords_list.len()>0{abstract-line("关键词  ",meta.keywords_list.join("；"))}
  if not meta.is_blind {
    if supplied(field("author_bio")){abstract-line("第一作者  ",field("author_bio"))}
    if supplied(field("corresponding_info")){abstract-line("通信作者  ",field("corresponding_info"))}
  }
  let indexes=()
  for (key,label) in (("clc","中图分类号："),("document_code","文献标志码：")){
    if supplied(field(key)){indexes.push([#label#field(key)])}
  }
  if indexes.len()>0 {abstract-line("",indexes.join(h(1em)))}

  let doc=part("body")
  let first=if supplied(doc){doc.at("children",default:(doc,)).find(x=>x.func()==heading and x.at("depth",default:1)==1)}else{none}
  let offset=if first!=none and first.body in ([引言],[绪论],[前言]){1}else{0}
  let section-number(..values)={
    let v=values.pos()
    if v.len()>0 {((v.first() - offset),..v.slice(1)).map(str).join(".")}
  }
  set heading(numbering:section-number)
  show heading: set text(font:zh-strong,weight:"bold",size:10.5pt)
  show heading.where(level:1): set text(font:zh-serif,size:12pt,weight:"regular")
  show heading.where(level:3): set text(font:zh-serif,weight:"regular")
  show heading: set par(first-line-indent:0pt,leading:12.9pt,spacing:12.9pt,justify:false)
  show heading: set block(above:12.9pt,below:12.9pt,sticky:true)
  set figure(numbering:"1")
  show figure: set block(above:7pt,below:7pt)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption: set text(font:zh-strong,size:8pt,weight:"bold")
  show figure.caption: set par(first-line-indent:0pt,justify:false,leading:5.3pt,spacing:5.3pt)
  show figure.caption: set align(center)
  show table.cell: set text(font:zh-serif,size:7.5pt)
  show table.cell: set par(first-line-indent:0pt,leading:5.3pt,spacing:5.3pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  show math.equation.where(block:true): set block(above:7pt,below:7pt)
  if supplied(doc){doc}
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
  if supplied(part("appendix")){render-appendix(part("appendix"), bare:{heading(numbering:none)[附录]})}
  if not meta.is_blind and supplied(part("acknowledgements")){
    heading(numbering:none)[致谢]
    part("acknowledgements")
  }
  if supplied(field("data_availability")){
    block(width:100%,sticky:true,above:12.9pt,below:6pt,align(center,text(font:zh-strong,weight:"bold")[数据可用性声明]))
    field("data_availability")
  }
  if supplied(part("bibliography")){
    heading(numbering:none)[参考文献（References）]
    set par(justify:false)
    render-bib(part("bibliography"),size:7.5pt,leading:5.8pt,entry-spacing:5.8pt)
  }
  if supplied(field("title_en")){
    left-line(field("title_en"),font:latin-serif,size:16pt,weight:"bold",after:10pt,sticky:true)
    if authors.len()>0{
      left-line(authors.map(a=>author-name(a,english:true)).join(", "),font:latin-serif,size:11pt,after:4pt)
      let units=institutions(english:true)
      if supplied(units){left-line(units,font:latin-serif,size:8pt,weight:"bold",after:8pt,sticky:supplied(part("abstract-en")))}
    }
  }
  if supplied(part("abstract-en")){abstract-line("Abstract: ",part("abstract-en"),english:true)}
  if meta.keywords_en_list.len()>0{abstract-line("Key words: ",meta.keywords_en_list.join("; "),english:true)}
  if not meta.is_blind and supplied(field("corresponding_en")){abstract-line("Corresponding author: ",field("corresponding_en"),english:true)}
}
