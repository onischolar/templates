#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued: (i,last) => if i == 0 { none } else { block({ [（续）]; v(4pt) }) },repeat-caption: true)
  let has(v) = v not in (none, "", [])
  let m(k) = meta.at(k,default: "")
  let s(k) = slots.at(k,default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  let units = authors.map(a => a.at("affiliation_list",default: ())).flatten()
  let orgs = units.map(u => u.name).filter(has).dedup()
  let en-unit(n) = units.find(u => u.name == n and has(u.at("name_en",default: "")))
  let names(en: false) = authors.map(a => {
    let n = if en { a.at("name_en",default: "") } else { a.name }
    if en and not has(n) and a.name.match(regex("^\\p{Latin}[\\p{Latin} .'’-]+$")) != none { n = a.name }
    let ns = a.at("affiliation_list",default: ()).map(u => orgs.position(x => x == u.name)).filter(x => x != none).map(i => str(i+1)).dedup()
    if has(n) { [#n#if orgs.len()>1 and ns.len()>0 { super(ns.join(",")) }] }
  }).filter(has).join(if en { [, ] } else { [　] })
  let addresses(en: false) = orgs.enumerate().filter(((i,n)) => not en or en-unit(n) != none).map(((i,n))=>{
    let value = if en { en-unit(n).name_en } else { n }
    if orgs.len()>1 { [#(i+1). #value] } else { value }
  }).join(if en { [; ] } else { [；] })
  set document(title: meta.title, author: authors.map(a=>a.name))
  set page(paper: "a4", margin: (x: 25mm, y: 25mm), numbering: "1", number-align: bottom + center)
  set text(font: zh-serif, size: 12pt, lang: "zh", top-edge: 12pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em,all: true), leading: 6pt, spacing: 6pt, justify: true)
  let front(c, face: zh-serif, size: 11pt, weight: "regular", pos: left, space: 4pt) = if has(c) {
    block(width: 100%, above: space, below: space, {
      set text(font: face, size: size, weight: weight, top-edge: size, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt, justify: pos == left)
      align(pos,c)
    })
  }
  front(meta.title, size: 18pt, face: zh-strong, weight: "bold", pos: center, space: 8pt)
  if authors.len()>0 { front(names(), size: 12pt,pos: center) }
  if orgs.len()>0 { front([（#addresses()）],size: 10.5pt,pos: center) }
  if has(s("abstract")) { front([#text(font:zh-strong,weight:"bold")[摘要：]#s("abstract")]) }
  if meta.keywords_list.len()>0 { front([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")]) }
  if has(m("clc")) { front([中图分类号：#m("clc")],size:10.5pt) }
  if authors.len()>0 {
    if has(m("funding")) { front([基金项目：#m("funding")],size:10.5pt) }
    if has(m("author_bio")) { front([第一作者简介：#m("author_bio")],size:10.5pt) }
    if has(m("corresponding_bio")) { front([通信作者简介：#m("corresponding_bio")],size:10.5pt) }
    let emails=authors.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if emails.len()>0 { front([电子邮箱：#emails.join("；")],size:10.5pt) }
  }
  set heading(numbering:"1.1.1")
  show heading: set text(font:zh-strong,weight:"bold",size:12pt)
  show heading.where(level:1): set text(size:14pt)
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:6pt,below:6pt,sticky:true)
  set footnote(numbering:"1")
  show footnote.entry: set text(size:9pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set figure(numbering:"1",gap:4pt)
  show figure: set block(above:6pt,below:6pt)
  show figure.where(kind:image): set figure(supplement:[图])
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption: cap => block(width:100%,sticky:cap.position==top,{
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,cap)
    if cap.position==top { v(4pt) }
  })
  set table(align:center + top)
  show table.cell: set text(size:10.5pt)
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if has(s("appendix")){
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
  if authors.len()>0 and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  let refs=if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
  if has(refs){
    heading(numbering:none)[参考文献]
    set par(first-line-indent:0pt,justify:false)
    render-bib(refs,size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
  let has-english-content = (has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0
    or meta.authors.any(a => has(a.at("name_en", default: "")) or a.affiliation_list.any(u => has(u.at("name_en", default: "")))))
  if has-english-content {
    if has(m("title_en")){front(m("title_en"),face:latin-serif,size:15pt,weight:"bold",pos:center,space:8pt)}
    if has(names(en:true)){front(names(en:true),face:latin-serif,size:12pt,pos:center)}
    if has(addresses(en:true)){front([(#addresses(en:true))],face:latin-serif,size:10.5pt,pos:center)}
    if has(s("abstract-en")){front([#strong[Abstract:] #s("abstract-en")],face:latin-serif)}
    if meta.keywords_en_list.len()>0{front([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif)}
  }
}
