#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],[ ])
  let v(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let people=if meta.is_blind { () } else {meta.authors}
  let affiliations=people.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=affiliations.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  // The official submission portal explicitly asks for A4, 20 mm side and 25 mm vertical margins,
  // a 22 pt title, 14 pt second tier, 10.5 pt third tier and main text, single-spaced full width.
  set page(paper:"a4",margin:(x:20mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:2.1pt,spacing:2.1pt,justify:true)
  let front(c,fs:10.5pt,face:zh-serif,w:"regular",al:left,after:5pt,sticky:false)=block(width:100%,below:after,sticky:sticky,{
    set text(font:face,size:fs,weight:w)
    set par(first-line-indent:0pt,leading:fs*.25,spacing:fs*.25,justify:al == left)
    align(al,c)
  })
  let author(a,en:false)={
    let tr=a.at("name_en",default:"")
    if en and has(tr) {tr} else {a.name}
    let ids=a.at("affiliation_list",default:()).map(x=>x.name).filter(n=>n in units).dedup()
    if units.len()>1 and ids.len()>0 {super(ids.map(n=>str(units.position(x=>x == n)+1)).join(","))}
    if a.at("corresponding",default:false) {super("*")}
  }
  let unit-list(en:false)={
    let out=()
    for (i,n) in units.enumerate() {
      let tr=affiliations.find(x=>x.name == n and has(x.at("name_en",default:"")))
      let val=if en {if tr!=none {tr.name_en}} else {n}
      if has(val) {out.push(if units.len()>1 { [#(i+1). #val] } else {val})}
    }
    out.join(if en {"; "}else{"；"})
  }
  let notes=()
  if not meta.is_blind {
    for (k,label) in (("funding","基金项目："),("author_bio","作者简介："),("mentor_bio","导师简介："),("corresponding_info","通信作者："),("contact_address","联系信息：")) {
      if has(v(k)) {notes.push([#strong[#label]#v(k)])}
    }
  }
  let footblock()=block(width:100%,{
    line(length:38%,stroke:.5pt)
    for n in notes {front(n,fs:9pt,after:3pt)}
  })
  context {
    if notes.len()>0 and measure(footblock(),width:170mm).height < 55mm {
      place(bottom,float:true,clearance:7pt,footblock())
    }
  }
  front(meta.title,fs:22pt,face:zh-strong,w:"bold",al:center,after:12pt,sticky:true)
  if people.len()>0 {
    front(people.map(a=>author(a)).join("，"),fs:12pt,face:zh-kai,al:center,sticky:true)
    if units.len()>0 {front([（#unit-list()）],al:center,after:8pt)}
  }
  if has(s("abstract")) {front([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {front([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(v("clc")) {front([中图分类号：#v("clc")],fs:10.5pt,after:8pt)}
  context {
    if notes.len()>0 and measure(footblock(),width:170mm).height >= 55mm {footblock()}
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt,justify:false)
  show heading:set block(above:6pt,below:5pt,sticky:true)
  show heading:set align(left)
  set figure(numbering:"1")
  show figure:set block(above:5pt,below:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show: oni-figures.with(layout:p=>{
    p.words
    if p.kind==table {
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none {block(width:100%,above:3pt,align(left,text(size:.85em,p.note)))}
    p.footnotes
  })
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  if has(s("body")) {s("body")}
  if has(s("appendix")) {
    let appendix-content = s("appendix")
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
  if not meta.is_blind and has(s("acknowledgements")) {heading(numbering:none)[致谢];s("acknowledgements")}
  if has(s("bibliography")) {
    heading(numbering:none)[参考文献]
    render-bib(s("bibliography"),size:10.5pt,leading:2.5pt,entry-spacing:2.5pt)
  }
  if has(v("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    if has(v("title_en")) {front(v("title_en"),fs:14pt,face:latin-serif,w:"bold",al:center,after:8pt,sticky:true)}
    if people.len()>0 {
      front(people.map(a=>author(a,en:true)).join(", "),face:latin-serif,fs:11pt,al:center,sticky:true)
      let org=unit-list(en:true)
      if has(org) {front([(#org)],face:latin-serif,al:center)}
    }
    if has(s("abstract-en")) {front([#strong[Abstract: ]#s("abstract-en")],face:latin-serif)}
    if meta.keywords_en_list.len()>0 {front([#strong[Key words: ]#meta.keywords_en_list.join("; ")],face:latin-serif)}
  }
}
