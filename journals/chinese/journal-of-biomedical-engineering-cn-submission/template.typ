#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  let has(v)=v not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let people=if meta.is_blind {()}else {meta.authors}
  let units=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let names=units.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  // Initial manuscripts use Chinese Song and Times-family English, single column, 1.5 spacing.
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let author(a,en:false)={
    let raw=a.at("name_en",default:"")
    if en and has(raw) {raw}else{a.name}
    let belongs=a.at("affiliation_list",default:()).map(b=>b.name).filter(n=>n in names).dedup()
    if names.len()>1 and belongs.len()>0{super(belongs.map(x=>str(names.position(n=>n==x)+1)).join(","))}
    if a.at("corresponding",default:false){super([\*])}
  }
  let affiliations(en:false)={
    let results=()
    for (idx,n) in names.enumerate(){
      let matching=units.find(u=>u.name==n and has(u.at("name_en",default:"")))
      let content=if en{if matching!=none{matching.name_en}else{none}}else{n}
      if has(content){results.push(if names.len()>1{[#(idx+1). #content]}else{content})}
    }
    results.join(linebreak())
  }
  let top-line(body,font:zh-serif,size:10.5pt,weight:"regular",after:5.25pt,sticky:true)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
    align(center,body)
  })
  let summary(label,data,en:false)=block(width:100%,above:0pt,below:5.25pt,{
    set text(font:if en{latin-serif}else{zh-serif},size:10.5pt)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:true)
    text(font:if en{latin-serif}else{zh-strong},weight:"bold",label)
    data
  })
  let footnote-info=()
  if not meta.is_blind{
    for (key,label) in (("received_date","收稿日期："),("revised_date","修回日期："),("funding","基金项目："),("funding_en","Foundation: "),("corresponding_info","通信作者："),("author_bio","作者简介："),("review_author","审校人：")){
      if has(val(key)){footnote-info.push([#label#val(key)])}
    }
  }
  let foot-added=footnote-info.len()>0
  set footnote(numbering:n=>str(calc.max(1,n - if foot-added{1}else{0})))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry: set text(font:zh-serif,size:9pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  top-line(meta.title,font:zh-strong,size:16pt,weight:"bold",after:8pt)
  if people.len()>0{
    top-line(people.map(a=>author(a)).join("，"),size:12pt)
    if names.len()>0{top-line(affiliations(),size:10.5pt,sticky:false)}
  }
  if foot-added{footnote(numbering:_=>[],footnote-info.join(linebreak()))}
  if has(part("abstract")){summary("摘要：",part("abstract"))}
  if meta.keywords_list.len()>0{summary("关键词：",meta.keywords_list.join("；"))}
  let indicators=()
  for (key,label) in (("doi","DOI："),("clc","中图分类号："),("document_code","文献标志码：")){
    if has(val(key)){indicators.push([#label#val(key)])}
  }
  if indicators.len()>0{summary("",indicators.join(h(1.25em)))}
  if has(val("title_en")){
    top-line(val("title_en"),font:latin-serif,size:14pt,weight:"bold",after:7pt)
    if people.len()>0{
      top-line(people.map(a=>author(a,en:true)).join(", "),font:latin-serif,size:11pt)
      let en-org=affiliations(en:true)
      if has(en-org){top-line(en-org,font:latin-serif,size:10pt,sticky:false)}
    }
  }
  if has(part("abstract-en")){summary("Abstract: ",part("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0{summary("Key words: ",meta.keywords_en_list.join("; "),en:true)}
  // The 2026 article uses 0 引言 and normal Arabic section hierarchy.
  let manuscript=part("body")
  let first=if has(manuscript){manuscript.at("children",default:(manuscript,)).find(h=>h.func()==heading and h.at("depth",default:1)==1)}else{none}
  let shift=if first!=none and first.body in ([引言],[绪论],[前言]){1}else{0}
  let hnumber(..args)={
    let v=args.pos()
    if v.len()>0{(v.first() - shift,..v.slice(1)).map(str).join(".")}
  }
  set heading(numbering:hnumber)
  show heading: set text(font:zh-strong,weight:"bold",size:10.5pt)
  show heading.where(level:1): set text(size:12pt)
  show heading.where(level:3): set text(font:zh-serif)
  show heading: set par(first-line-indent:0pt,justify:false,leading:5.25pt,spacing:5.25pt)
  show heading: set block(above:6pt,below:5.25pt,sticky:true)
  set figure(numbering:"1")
  show figure: set block(above:5.25pt,below:5.25pt)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:h(.6em))
  show figure.caption: set text(font:zh-serif,size:10pt,weight:"bold")
  show figure.caption: set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show figure.caption: set align(center)
  show table.cell: set text(font:zh-serif,size:9.5pt)
  show table.cell: set par(first-line-indent:0pt,leading:4.75pt,spacing:4.75pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  set math.equation(numbering:"(1)",number-align:end)
  show math.equation.where(block:true): set block(above:5.25pt,below:5.25pt)
  if has(manuscript){manuscript}
  if has(part("appendix")){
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
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if not meta.is_blind and has(part("acknowledgements")){
    heading(numbering:none)[致谢]
    part("acknowledgements")
  }
  if has(val("ethics")){heading(numbering:none)[伦理声明];val("ethics")}
  if has(val("conflict_zh")){heading(numbering:none)[利益冲突];val("conflict_zh")}
  if has(part("bibliography")){
    heading(numbering:none)[参考文献]
    set par(justify:false)
    render-bib(part("bibliography"),size:9.5pt,leading:5pt,entry-spacing:5pt)
  }
}
