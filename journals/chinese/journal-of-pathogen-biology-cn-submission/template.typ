#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let exists(x) = x not in (none, "", [], [ ])
  let field(k, default: "") = meta.at(k, default: default)
  let part(k) = slots.at(k, default: none)
  let research = field("article_kind",default:"research") == "research"
  let named = not meta.is_blind
  let people = if named { meta.authors } else { () }
  let entries = people.map(a => a.at("affiliation_list",default:())).flatten()
  let units = entries.map(x=>x.name).filter(exists).dedup()
  let names(a, en:false) = {
    let aff = a.at("affiliation_list",default:()).map(x=>x.name).filter(x=>x in units).dedup()
    let codes = aff.map(x=>str(units.position(y=>x==y)+1))
    let alias = a.at("name_en",default:"")
    let label = if en and exists(alias) {alias} else {a.name}
    let correspondent = if a.at("corresponding",default:false) { "**" } else { "" }
    [#label#if (units.len()>1 and codes.len()>0) or correspondent!="" {
      super((if units.len()>1 {codes.join(",")} else {""}) + correspondent)
    }]
  }
  let unit-lines(en:false) = {
    let out = ()
    for (i,u) in units.enumerate() {
      let a = entries.find(x=>x.name==u and exists(x.at("name_en",default:"")))
      let text = if en {if a!=none {a.name_en} else {none}} else {u}
      if exists(text) {
        if units.len()>1 {out.push([#(i+1). #text])}
        else {out.push(text)}
      }
    }
    out
  }
  // Source Word: A4, 1800 twips lateral / 1440 twips vertical, 10.5 pt Song and 1.25 line factor.
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(c,font:zh-serif,size:10.5pt,weight:"regular",at:left,pitch:15.75pt,after:5pt,sticky:false) = block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:at==left)
    align(at,c)
  })
  let funding = named and exists(field("funding"))
  row([#meta.title#if funding {super([\*])}],weight:"bold",at:center,pitch:15.75pt,after:5pt,sticky:true)
  if people.len()>0 {row(people.map(a=>names(a)).join("，"),at:center,after:4pt,sticky:units.len()>0)}
  let cn = unit-lines()
  if cn.len()>0 {row([（#cn.join("；")）],at:center,after:6pt)}
  if named {
    let firstnote = ()
    if funding { firstnote.push([\* #strong[【基金项目】]#field("funding")]) }
    if exists(field("corresponding_info")) {firstnote.push([\*\* #strong[【通讯作者】]#field("corresponding_info")])}
    if exists(field("author_bio")) {firstnote.push([#strong[【作者简介】]#field("author_bio")])}
    if firstnote.len()>0 {
      show footnote.entry:set text(font:zh-serif,size:10.5pt)
      show footnote.entry:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
      footnote(numbering:_=>[],firstnote.join(linebreak()))
    }
  }
  if exists(part("abstract")) {row([#strong[【摘要】] #part("abstract")],after:4pt)}
  if meta.keywords_list.len()>0 {row([#strong[【关键词】] #meta.keywords_list.join("；")],after:8pt)}
  if exists(field("title_en")) {row(field("title_en"),font:latin-serif,weight:"bold",after:5pt,sticky:true)}
  if people.len()>0 and exists(field("title_en")) {
    row(people.map(a=>names(a,en:true)).join(", "),font:latin-serif,after:3pt)
  }
  let enunits = unit-lines(en:true)
  if enunits.len()>0 {row([(#enunits.join("; "))],font:latin-serif,after:4pt)}
  if exists(part("abstract-en")) {row([#strong[【Abstract】] #part("abstract-en")],font:latin-serif,after:4pt)}
  if meta.keywords_en_list.len()>0 {row([#strong[【Key words】] #meta.keywords_en_list.join("; ")],font:latin-serif,after:8pt)}

  set heading(numbering:(..nums)=>{
    let ns = nums.pos()
    if research and ns.len()==1 {[]}
    else if research {numbering("1.1.1",..ns.slice(1))}
    else {numbering("1.1.1",..ns)}
  })
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading:set block(above:5.25pt,below:5.25pt,sticky:true)
  show heading.where(level:1):it=>{
    if research { align(center,it) } else {it}
  }
  // Research major headings have no printed numeral in the official Word specimen.
  show ref:it=>{
    if research and it.element!=none and it.element.func()==heading and it.element.level==1 {
      link(it.target,it.element.body)
    } else {it}
  }
  set figure(numbering:"1")
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))

  part("body")
  if exists(part("appendix")) { heading(numbering:none)[附录];part("appendix") }
  if named and exists(part("acknowledgements")) { heading(numbering:none)[致谢];part("acknowledgements") }
  if exists(part("bibliography")) {
    row([【参考文献】],weight:"bold",at:center,sticky:true)
    render-bib(part("bibliography"),size:10.5pt,leading:5.25pt)
  }
  // 2026 official requirement: supply table and figure sequences after the references.
  // In Markdown these are native custom slots, not a second copy of body content.
  part("tables")
  part("figures")
  if named and (exists(field("first_author_contact")) or exists(field("corresponding_contact"))) {
    if exists(field("first_author_contact")) {row([#strong[第一作者联系方式：]#field("first_author_contact")])}
    if exists(field("corresponding_contact")) {row([#strong[通讯作者联系方式：]#field("corresponding_contact")])}
  }
}
