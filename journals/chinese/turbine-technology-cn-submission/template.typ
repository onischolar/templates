#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let present(v) = v not in (none,"",[],[ ])
  let field(k) = meta.at(k,default:"")
  let part(k) = slots.at(k,default:none)
  let authors = if meta.is_blind {()} else {meta.authors}
  let rawunits = authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units = rawunits.map(u=>u.name).filter(present).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let centerline(contents,face:zh-serif,size:10.5pt,weight:"regular",after:5pt,sticky:true) = block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:face,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:false)
    align(center,contents)
  })
  let author(a,en:false) = {
    let translated=a.at("name_en",default:"")
    if en and present(translated) {translated} else {a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in units).dedup()
    if units.len()>1 and ids.len()>0 {super(ids.map(u=>str(units.position(n=>n==u)+1)).join(","))}
  }
  let orgs(en:false) = {
    let out=()
    for (i,n) in units.enumerate() {
      let entry=rawunits.find(u=>u.name==n and present(u.at("name_en",default:"")))
      let v=if en {if entry!=none {entry.name_en}} else {n}
      if present(v) {out.push(if units.len()>1 {[#(i+1). #v]} else {v})}
    }
    out.join(if en {"; "} else {"；"})
  }
  let abstractline(label,contents,en:false) = block(width:100%,inset:(left:4mm,right:4mm),above:0pt,below:4.5pt,{
    set text(font:if en {latin-serif} else {zh-serif},size:10pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:true)
    text(font:if en {latin-serif} else {zh-strong},weight:"bold",label)
    contents
  })
  centerline(meta.title,face:zh-strong,size:18pt,weight:"bold",after:9pt)
  if authors.len()>0 {
    centerline(authors.map(a=>author(a)).join("，"),face:zh-kai,size:12pt)
    if units.len()>0 {centerline([（#orgs()）],size:9.5pt,sticky:false)}
  }
  if not meta.is_blind {
    let notes=()
    for (key,label) in (("received_date","收稿日期："),("revised_date","修回日期："),("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者简介：")) {
      if present(field(key)) {notes.push([#label#field(key)])}
    }
    if notes.len()>0 {
      place(bottom,float:true,clearance:7pt,block(width:100%,{
        set text(font:zh-serif,size:9pt)
        set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
        line(length:35%,stroke:.5pt)
        for n in notes {n;parbreak()}
      }))
    }
  }
  if present(part("abstract")) {abstractline("摘要：",part("abstract"))}
  if meta.keywords_list.len()>0 {abstractline("关键词：",meta.keywords_list.join("；"))}
  if present(field("clc")) or present(field("document_code")) {
    block(width:100%,inset:(left:4mm,right:4mm),below:5pt,{
      set text(size:9.5pt)
      set par(first-line-indent:0pt,justify:false)
      if present(field("clc")) {text(font:zh-strong)[分类号：];field("clc")}
      if present(field("document_code")) {h(2em);text(font:zh-strong)[文献标识码：];field("document_code")}
    })
  }
  if present(field("title_en")) {
    centerline(field("title_en"),face:latin-serif,size:14pt,weight:"bold",after:6pt)
    if authors.len()>0 {
      centerline(authors.map(a=>author(a,en:true)).join(", "),face:latin-serif,size:11pt)
      let u=orgs(en:true)
      if present(u) {centerline([( #u )],face:latin-serif,size:9.5pt,sticky:false)}
    }
  }
  if present(part("abstract-en")) {abstractline("Abstract: ",part("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0 {abstractline("Key words: ",meta.keywords_en_list.join("; "),en:true)}
  let body=part("body")
  let first=if present(body) {body.at("children",default:(body,)).find(x=>x.func()==heading and x.at("depth",default:1)==1)} else {none}
  let off=if first!=none and first.body in ([引言],[前言],[绪论]) {1} else {0}
  set heading(numbering:(..n)=>{
    let v=n.pos()
    if v.len()>0 {(v.first()-off,..v.slice(1)).map(str).join(".")}
  })
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading.where(level:1):set block(above:6pt,below:5.25pt,sticky:true)
  show heading.where(level:2):set block(above:6pt,below:5.25pt,sticky:true)
  let inline-title(it)=context {
    let number=if it.numbering!=none {numbering(it.numbering,..counter(heading).at(it.location()))} else {[]}
    [#h(-21pt)#text(font:zh-strong,size:10.5pt)[#number#h(1em)#it.body#h(1em)]]
  }
  show heading.where(level:3):it=>inline-title(it)
  show heading.where(level:4):it=>inline-title(it)
  show heading.where(level:5):it=>inline-title(it)
  set figure(numbering:"1")
  show figure:set block(above:5.25pt,below:5.25pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.75pt,spacing:4.75pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  if present(body) {oni-run-in-headings(body,levels:(3,4,5))}
  if present(part("appendix")) {
    let appendix-content = part("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        oni-run-in-headings(appendix-content,levels:(3,4,5))
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not meta.is_blind and present(part("acknowledgements")) {heading(numbering:none)[致谢];part("acknowledgements")}
  if present(part("bibliography")) {
    block(width:100%,above:6pt,below:4.5pt,sticky:true,text(font:zh-strong,size:10pt)[参 考 文 献])
    set par(justify:false)
    render-bib(part("bibliography"),size:9pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if not meta.is_blind and present(field("contact_address")) {
    block(width:100%,above:6pt,{
      set text(font:zh-kai,size:10pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      text(font:zh-strong)[稿件联系人：]
      field("contact_address")
    })
  }
}
