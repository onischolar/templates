#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],[ ])
  let get(k)=meta.at(k,default:"")
  let section(k)=slots.at(k,default:none)
  let authors=if meta.is_blind { () } else {meta.authors}
  let affiliations=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let unitnames=affiliations.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:27mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,fs:10.5pt,font:zh-serif,w:"regular",al:left,after:6pt,sticky:false)=block(width:100%,below:after,sticky:sticky,{
    set text(font:font,size:fs,weight:w)
    set par(first-line-indent:0pt,leading:fs*.5,spacing:fs*.5,justify:al == left)
    align(al,c)
  })
  let person(a,en:false)={
    let tr=a.at("name_en",default:"")
    if en and has(tr) {tr} else {a.name}
    let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(n=>n in unitnames).dedup()
    if unitnames.len()>1 and ids.len()>0 {super(ids.map(n=>str(unitnames.position(v=>v == n)+1)).join(","))}
    if a.at("corresponding",default:false) {super("*")}
  }
  let units(en:false)={
    let out=()
    for (i,n) in unitnames.enumerate() {
      let tr=affiliations.find(u=>u.name == n and has(u.at("name_en",default:"")))
      let v=if en {if tr!=none {tr.name_en}} else {n}
      if has(v) {out.push(if unitnames.len()>1 { [#(i+1). #v] } else {v})}
    }
    out.join(if en {"; "} else {"；"})
  }
  let foot-info=()
  if not meta.is_blind {
    for (k,label) in (("author_bio","作者简介："),("funding","基金项目："),("corresponding_info","通信作者："),("contact_address","联系信息：")) {
      if has(get(k)) {foot-info.push([#strong[#label]#get(k)])}
    }
  }
  let info-area()=block(width:100%,{
    line(length:40%,stroke:.5pt)
    for d in foot-info {row(d,fs:9pt,after:3pt)}
  })
  context {
    if foot-info.len()>0 and measure(info-area(),width:156mm).height < 55mm {
      place(bottom,float:true,clearance:8pt,info-area())
    }
  }
  row(meta.title,font:zh-strong,fs:20pt,w:"bold",al:center,after:12pt,sticky:true)
  if has(get("subtitle")) {row([——#get("subtitle")],font:zh-kai,fs:14pt,al:center,after:11pt,sticky:true)}
  if authors.len()>0 {
    row(authors.map(a=>person(a)).join("，"),font:zh-kai,fs:12pt,al:center,sticky:true)
    if unitnames.len()>0 {row([（#units()）],al:center,after:9pt)}
  }
  if has(section("abstract")) {row([#strong[摘　要：]#section("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(get("clc")) or has(get("document_code")) {
    row({
      if has(get("clc")) {[中图分类号：#get("clc")]}
      if has(get("document_code")) {h(2em);[文献标识码：#get("document_code")]}
    },fs:9pt,after:10pt)
  }
  if has(get("title_en")) or has(section("abstract-en")) or meta.keywords_en_list.len()>0 {
    if has(get("title_en")) {row(get("title_en"),font:latin-serif,fs:14pt,w:"bold",al:center,after:9pt,sticky:true)}
    if authors.len()>0 {
      row(authors.map(a=>person(a,en:true)).join(", "),font:latin-serif,fs:11pt,al:center,sticky:true)
      let tr=units(en:true)
      if has(tr) {row([(#tr)],font:latin-serif,al:center,after:8pt)}
    }
    if has(section("abstract-en")) {row([#strong[Abstract: ]#section("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,after:11pt)}
  }
  context {
    if foot-info.len()>0 and measure(info-area(),width:156mm).height >= 55mm {info-area()}
  }
  let heading-number(..a)={
    let n=a.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  }
  set heading(numbering:heading-number)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(font:zh-kai,weight:"bold")
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:9pt,below:8pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set block(inset:(left:2em))
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show: oni-figures.with(layout:p=>{
    p.words
    if p.kind==table {
      block(width:100%,sticky:true,below:5pt,align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none {block(width:100%,above:3pt,align(left,text(size:.85em,p.note)))}
    p.footnotes
  })
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  if has(section("body")) {section("body")}
  if has(section("appendix")) {
    let appendix-content = section("appendix")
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
  if not meta.is_blind and has(section("acknowledgements")) {heading(numbering:none)[致谢];section("acknowledgements")}
  if has(section("bibliography")) {
    heading(numbering:none)[参考文献]
    render-bib(section("bibliography"),size:10.5pt,leading:4pt,entry-spacing:4pt)
  }
}
