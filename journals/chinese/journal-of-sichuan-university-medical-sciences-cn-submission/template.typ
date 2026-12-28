#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let has(v)=v not in (none,"",[],[ ])
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let units=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let orgs=units.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let centered(body,face:zh-serif,size:11pt,weight:"regular",after:6pt,sticky:true,where:center)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:face,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:false)
    align(where,body)
  })
  let author(a,english:false)={
    let en=a.at("name_en",default:"")
    if english and has(en){en}else{a.name}
    let belong=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in orgs).dedup()
    if orgs.len()>1 and belong.len()>0{super(belong.map(n=>str(orgs.position(x=>x==n)+1)).join(","))}
    if a.at("corresponding",default:false){super([△])}
  }
  let institution(english:false)={
    let out=()
    for (i,n) in orgs.enumerate(){
      let entry=units.find(u=>u.name==n and has(u.at("name_en",default:"")))
      let v=if english{if entry!=none{entry.name_en}}else{n}
      if has(v){out.push(if orgs.len()>1{[#(i+1). #v]}else{v})}
    }
    out.join(if english{"; "}else{"；"})
  }
  let abstract-block(label,body,english:false)=block(width:100%,inset:(left:7mm,right:7mm),above:0pt,below:5pt,{
    set text(font:if english{latin-serif}else{zh-serif},size:10pt)
    set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
    text(font:if english{latin-serif}else{zh-strong},weight:"bold",label)
    body
  })
  centered(meta.title,face:zh-strong,size:17pt,weight:"bold",after:12pt)
  if authors.len()>0{
    centered(authors.map(a=>author(a)).join("　"),face:zh-fangsong,size:12.5pt,after:5pt)
    if orgs.len()>0{centered(institution(),size:9pt,sticky:false)}
  }
  if not meta.is_blind{
    let notes=()
    for (k,label) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","△ 通信作者："),("first_author_orcid","第一作者 ORCID："),("corresponding_orcid","通信作者 ORCID："),("contact_address","通讯地址："),("received_date","收稿日期："),("revised_date","修回日期：")){
      if has(get(k)){notes.push([#text(font:zh-strong,weight:"bold",label)#get(k)])}
    }
    if notes.len()>0{
      place(bottom,float:true,clearance:8pt,block(width:100%,{
        set text(font:zh-serif,size:9pt)
        set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
        line(length:35%,stroke:.5pt)
        for n in notes{n;parbreak()}
      }))
    }
  }
  if has(slot("abstract")){abstract-block("【摘要】　",slot("abstract"))}
  if meta.keywords_list.len()>0{abstract-block("【关键词】　",meta.keywords_list.join("　"))}
  if has(get("doi")){abstract-block("DOI: ",get("doi"),english:true)}
  if has(get("title_en")){
    centered(get("title_en"),face:latin-sans,size:16pt,weight:"bold",after:5pt)
    if authors.len()>0{
      centered(emph(authors.map(a=>author(a,english:true)).join(", ")),face:latin-serif,size:10.5pt,where:left,after:4pt,sticky:false)
      let u=institution(english:true)
      if has(u){centered(emph(u),face:latin-serif,size:9pt,where:left,after:4pt,sticky:false)}
    }
  }
  if not meta.is_blind and has(get("corresponding_en")){
    centered([△ Corresponding author: #get("corresponding_en")],face:latin-serif,size:9pt,where:left,sticky:false,after:3pt)
  }
  if not meta.is_blind and has(get("funding_en")){
    centered(get("funding_en"),face:latin-serif,size:9pt,where:left,sticky:false,after:5pt)
  }
  if has(slot("abstract-en")){abstract-block("[Abstract]　",slot("abstract-en"),english:true)}
  if meta.keywords_en_list.len()>0{abstract-block("[Key words]　",meta.keywords_en_list.join("  "),english:true)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:7pt,below:6pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  if has(slot("body")){slot("body")}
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
  if has(slot("appendix")){ render-appendix(slot("appendix")) }
  if not meta.is_blind and has(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  let disclosure(label,val,english:false)=block(width:100%,above:4pt,below:4pt,{
    set text(font:if english{latin-serif}else{zh-serif},size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:true)
    text(font:if english{latin-serif}else{zh-strong},weight:"bold",label)
    val
  })
  if not meta.is_blind {
    for (k,label,en) in (
      ("ethics_statement","伦理声明　",false),
      ("ethics_en","Ethics statement  ",true),
      ("contribution_zh","作者贡献声明　",false),
      ("contribution_en","Author Contribution  ",true),
      ("conflict_zh","利益冲突　",false),
      ("conflict_en","Declaration of Competing Interests  ",true),
    ){
      if has(get(k)){disclosure(label,get(k),english:en)}
    }
  }
  if has(slot("bibliography")){
    block(width:100%,above:7pt,below:5pt,sticky:true,align(center,text(font:zh-strong,size:10.5pt,weight:"bold")[参 考 文 献]))
    set par(justify:false)
    render-bib(slot("bibliography"),size:9pt,leading:5pt,entry-spacing:5pt)
  }
}
