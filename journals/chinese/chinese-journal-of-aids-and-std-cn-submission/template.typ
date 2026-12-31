#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  let meta = if meta.is_blind { meta + (ai_statement: meta.at("ai_statement_blind", default: "")) } else { meta }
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
  row(meta.title,face:zh-strong,size:16pt,weight:"bold",where:center,gap:9pt,sticky:true)
  if authors.len()>0 {
    row(authors.map(a=>author(a)).join("，"),face:zh-serif,size:10.5pt,where:center,sticky:true)
    if units.len()>0 {row([（#orgs()）],size:10.5pt,where:center,gap:9pt)}
  }
  if not meta.is_blind {
    let notes=()
    for (k,label) in (("received_date","收稿日期："),("revised_date","修回日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("other_bio","其他作者："),("contact_address","联系方式：")){
      if has(field(k)){notes.push([#text(font:zh-strong,label)#field(k)])}
    }
    if notes.len()>0 {
      place(bottom,float:true,clearance:7pt,block(width:100%,{
        set text(font:zh-serif,size:9pt)
        set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
        line(length:3cm,stroke:.5pt)
        for n in notes{n;parbreak()}
      }))
    }
  }
  if has(part("abstract")){row([#text(font:zh-strong,weight:"bold")[摘要：]#part("abstract")])}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")])}
  let codes=()
  for (k,label) in (("clc","中图分类号："),("document_code","文献标识码："),("doi","DOI: ")){
    if has(field(k)){codes.push([#text(font:zh-strong,label)#field(k)])}
  }
  if codes.len()>0{row(codes.join(h(1.5em)),size:10pt,gap:9pt)}
  if has(field("title_en")){
    row(field("title_en"),face:latin-serif,size:12pt,weight:"bold",where:left,gap:8pt,sticky:true)
    if authors.len()>0{
      row(authors.map(a=>author(a,en:true)).join(", "),face:latin-serif,size:10.5pt,where:left)
      let u=orgs(en:true)
      if has(u){row([( #u )],face:latin-serif,size:10pt,where:left,gap:8pt)}
    }
  }
  if not meta.is_blind {
    if has(field("corresponding_en")){row([#strong[Corresponding author:] #field("corresponding_en")],face:latin-serif,size:9pt)}
    if has(field("funding_en")){row([#strong[Funding:] #field("funding_en")],face:latin-serif,size:9pt)}
  }
  if has(part("abstract-en")){row([#strong[Abstract:] #part("abstract-en")],face:latin-serif,size:10.5pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif,size:10.5pt)}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()<=3{n.map(str).join(".")}
    else{numbering("1)",n.last())}
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(font:zh-serif)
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
  for (k,label) in (("ethics_statement","伦理声明："),("registration","注册号：")){
    if has(field(k)){row([#strong[#label]#field(k)],size:10.5pt)}
  }
  if not meta.is_blind and has(field("contribution")){row([#strong[作者贡献声明：]#field("contribution")],size:10.5pt)}
  if has(field("ai_statement")){row([#strong[AI使用声明：]#field("ai_statement")],size:10.5pt)}
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if has(part("appendix")){ render-appendix(part("appendix")) }
  if not meta.is_blind and has(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  if has(part("bibliography")){
    row([参考文献],face:zh-strong,size:12pt,weight:"bold",gap:6pt,sticky:true)
    set par(justify:false)
    render-bib(part("bibliography"),size:10pt,leading:5pt,entry-spacing:5pt)
  }
}
