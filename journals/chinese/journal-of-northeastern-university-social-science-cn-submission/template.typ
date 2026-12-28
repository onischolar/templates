#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let field(key) = meta.at(key, default: "")
  let content(key) = slots.at(key, default: none)
  let people = if meta.is_blind { () } else { meta.authors }
  let affiliations = people.map(p => p.at("affiliation_list", default: ())).flatten()
  let names = affiliations.map(a => a.name).filter(has).dedup()
  let body-size = 10.5pt
  set document(title: meta.title, author: people.map(p => p.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom+center)
  set text(font: zh-serif, size: body-size, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: body-size*.725, spacing: body-size*.725, justify: true)
  let row(x, fs: body-size, face: zh-serif, weight: "regular", al: left, after: 5.25pt, double: false, stick: false) = block(width:100%, below:after, sticky:stick, {
    let distance = if double { fs } else { fs/2 }
    set text(font:face, size:fs, weight:weight)
    set par(first-line-indent:0pt, leading:distance, spacing:distance, justify:al == left)
    align(al,x)
  })
  let person(p, en:false) = {
    let translation = p.at("name_en", default:"")
    if en and has(translation) { translation } else { p.name }
    let indices = p.at("affiliation_list", default:()).map(a => a.name).filter(n => n in names).dedup()
    if names.len() > 1 and indices.len() > 0 { super(indices.map(n=> str(names.position(x=> x == n)+1)).join(",")) }
  }
  let affiliations-row(en:false) = {
    let items = ()
    for (i,n) in names.enumerate() {
      let trans = affiliations.find(a=> a.name == n and has(a.at("name_en",default:"")))
      let value = if en { if trans != none { trans.name_en } } else { n }
      if has(value) { items.push(if names.len() > 1 { [#(i+1). #value] } else { value }) }
    }
    items.join(if en {"; "} else {"；"})
  }
  row(meta.title, fs:18pt, face:zh-strong, weight:"bold", al:center, after:10.5pt, stick:true)
  if people.len() > 0 {
    row(people.map(p=> person(p)).join("，"), fs:12pt, al:center, stick:true)
    if names.len() > 0 { row([（#affiliations-row()）], al:center) }
  }
  if has(content("abstract")) { row([#strong[摘　要：]#content("abstract")]) }
  if meta.keywords_list.len() > 0 { row([#strong[关键词：]#meta.keywords_list.join("；")]) }
  if has(field("clc")) { row([#strong[中图分类号：]#field("clc")]) }
  if not meta.is_blind {
    let details = ()
    for (key,label) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系信息：")) {
      if has(field(key)) { details.push([#strong[#label]#field(key)]) }
    }
    if details.len() > 0 {
      context {
        let notes = block(width:100%, {
          line(length:45%,stroke:.5pt)
          for item in details { row(item,fs:9pt,after:3pt) }
        })
        if measure(notes,width:160mm).height < 60mm { place(bottom,float:true,clearance:8pt,notes) } else { notes }
      }
    }
  }
  let heading-number(..nums) = {
    let n = nums.pos()
    if n.len() == 1 { numbering("一、", n.at(0)) }
    else if n.len() == 2 { numbering("（一）", n.at(1)) }
    else if n.len() == 3 { numbering("1.",n.at(2)) }
    else { numbering("（1）",n.last()) }
  }
  set heading(numbering:heading-number)
  show heading: set text(font:zh-strong,size:body-size,weight:"bold")
  show heading.where(level:1): set text(size:16pt)
  show heading.where(level:2): set text(size:14pt)
  show heading: set block(above:8pt,below:8pt,sticky:true)
  show heading: set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading: set align(left)
  set figure(numbering:"1")
  show figure: set block(above:5.25pt,below:5.25pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show: oni-figures.with(layout:p=> {
    p.words
    if p.kind == table {
      block(width:100%,sticky:true,below:5pt,align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note != none { block(width:100%,above:3pt,align(left,text(size:.85em,p.note))) }
    p.footnotes
  })
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  if has(content("body")) { content("body") }
  if has(content("appendix")) {
    let appendix-content = content("appendix")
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
  if not meta.is_blind and has(content("acknowledgements")) {
    heading(numbering:none)[致谢]
    content("acknowledgements")
  }
  if has(content("bibliography")) {
    heading(numbering:none)[参考文献]
    render-bib(content("bibliography"),size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)
  }
  // Submission instructions, not publication layout: English section follows references on its own page.
  if has(field("title_en")) or has(content("abstract-en")) or meta.keywords_en_list.len() > 0 {
    pagebreak(weak:true)
    if has(field("title_en")) { row(field("title_en"),fs:14pt,face:latin-serif,weight:"bold",al:center,double:true,stick:true) }
    if people.len() > 0 {
      row(people.map(p=> person(p,en:true)).join(", "),face:latin-serif,al:center,double:true)
      let orgs=affiliations-row(en:true)
      if has(orgs) { row([(#orgs)],face:latin-serif,al:center,double:true) }
    }
    if has(content("abstract-en")) { row([#strong[Abstract: ]#content("abstract-en")],face:latin-serif,double:true) }
    if meta.keywords_en_list.len() > 0 { row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],face:latin-serif,double:true) }
  }
}
