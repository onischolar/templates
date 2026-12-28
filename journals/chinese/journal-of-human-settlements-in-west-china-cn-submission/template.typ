#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(table-align:left)
  let has(v)=v not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let people=if meta.is_blind{()}else{meta.authors}
  let units=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let names=units.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  // The initial submission is a readable single-column A4 manuscript.
  // Publication artwork, QR codes, running publication data and folios are editorial matter.
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.75pt,spacing:5.75pt,justify:true)
  let person(a,en:false)={
    let english=a.at("name_en",default:"")
    if en and has(english){english}else{a.name}
    let belongs=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in names).dedup()
    if names.len()>1 and belongs.len()>0{super(belongs.map(n=>str(names.position(v=>v==n)+1)).join(","))}
    if a.at("corresponding",default:false){super([\*])}
  }
  let left-line(body,font:zh-serif,size:10.5pt,weight:"regular",after:5.75pt,sticky:true)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5.75pt,spacing:5.75pt,justify:false)
    align(left,body)
  })
  let summary(label,body,en:false)=block(width:100%,above:0pt,below:5.75pt,{
    set text(font:if en{latin-serif}else{zh-kai},size:9.5pt)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:true)
    text(font:if en{latin-serif}else{zh-strong},weight:"bold",label)
    body
  })
  if has(val("doi")){left-line([DOI: #val("doi")],font:latin-serif,size:9pt,weight:"bold")}
  let note-lines=()
  if not meta.is_blind{
    for (key,label) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通讯作者："),("contact_address","联系方式：")){
      if has(val(key)){note-lines.push([#label#val(key)])}
    }
  }
  set footnote(numbering:n=>str(calc.max(1,n - if note-lines.len()>0{1}else{0})))
  set footnote.entry(separator:line(length:35%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  left-line(meta.title,font:zh-strong,size:20pt,weight:"bold",after:7pt)
  if note-lines.len()>0{footnote(numbering:_=>[],note-lines.join(linebreak()))}
  if has(val("title_en")){left-line(val("title_en"),font:latin-serif,size:14pt,after:7pt)}
  if people.len()>0{
    left-line(people.map(a=>person(a)).join("　"),font:zh-kai,size:12pt)
    let en-people=people.filter(a=>has(a.at("name_en",default:"")))
    if en-people.len()>0{left-line(en-people.map(a=>person(a,en:true)).join(", "),font:latin-serif,size:11pt)}
    if names.len()>0{
      let lines=()
      for (i,n) in names.enumerate(){
        let matching=units.find(u=>u.name==n and has(u.at("name_en",default:"")))
        let prefix=if names.len()>1{[#(i+1). ]}else{[]}
        let english=if matching != none {text(" / ")+matching.name_en}else{[]}
        lines.push(prefix+n+english)
      }
      left-line(lines.join(linebreak()),font:zh-serif,size:9.5pt,sticky:false)
    }
  }
  if has(part("abstract")){summary("摘　要：",part("abstract"))}
  if meta.keywords_list.len()>0{summary("关键词：",meta.keywords_list.join("；"))}
  if has(val("clc")){summary("中图分类号　",val("clc"))}
  if has(val("document_code")){summary("文献标识码　",val("document_code"))}
  if has(part("abstract-en")){summary("Abstract: ",part("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0{summary("Keywords: ",meta.keywords_en_list.join("; "),en:true)}
  let manuscript=part("body")
  let first=if has(manuscript){manuscript.at("children",default:(manuscript,)).find(h=>h.func()==heading and h.at("depth",default:1)==1)}else{none}
  let shift=if first!=none and first.body in ([引言],[绪论],[前言]){1}else{0}
  let hnumber(..args)={
    let v=args.pos()
    if v.len()>0{(v.first() - shift,..v.slice(1)).map(str).join(".")}
  }
  set heading(numbering:hnumber)
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:5.75pt,spacing:5.75pt)
  show heading:set block(above:6pt,below:5.75pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:5.75pt,below:5.75pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  // The journal uses left-aligned bilingual table titles and centered bilingual figure captions.
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]),layout: parts =>{
    parts.words
    if parts.kind==table{
      block(width:100%,sticky:true,above:0pt,below:4pt,{
        show figure.caption:set align(left)
        align(left,parts.captions)
      })
      align(left,parts.body)
    }else{
      align(center,parts.body)
      block(width:100%,above:4pt,below:0pt,{
        show figure.caption:set align(center)
        align(center,parts.captions)
      })
    }
    if parts.note!=none{
      block(width:100%,above:3pt,align(left,text(font:zh-serif,size:8.5pt,parts.note)))
    }
    parts.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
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
  if not meta.is_blind and has(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  if has(part("bibliography")){
    heading(numbering:none)[参考文献：]
    set text(font:zh-kai,size:8.5pt)
    set par(justify:false)
    render-bib(part("bibliography"),size:8.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if has(part("figure-sources")){
    heading(numbering:none)[图表来源：]
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    part("figure-sources")
  }
  if not meta.is_blind and has(val("received_date")){
    block(width:100%,above:6pt,align(right,text(size:9pt,[收稿日期：#val("received_date")])))
  }
}
