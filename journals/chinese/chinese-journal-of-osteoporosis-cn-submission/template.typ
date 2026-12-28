#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let filled(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k,default:"")
  let part(k) = slots.at(k,default:none)
  let named = not meta.is_blind
  let people = if named {meta.authors} else {()}
  let raw = people.map(a=>a.at("affiliation_list",default:())).flatten()
  let units = raw.map(u=>u.name).filter(filled).dedup()

  // The published editorial network-first specimen is a single-column A4 accepted manuscript.
  // Its actual 10.5 pt text and 23.4 pt baselines are preserved where the 2026 guide is silent.
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,top:72pt,bottom:72pt),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12.9pt,spacing:12.9pt,justify:true)
  let line(c,face:zh-serif,bold:false,at:left,pitch:23.4pt,gap:8pt,sticky:false) = block(width:100%,above:0pt,below:gap,sticky:sticky,{
    set text(font:face,size:10.5pt,weight:if bold {"bold"} else {"regular"})
    set par(first-line-indent:0pt,leading:pitch - 10.5pt,spacing:pitch - 10.5pt,justify:at==left)
    align(at,c)
  })
  let display-author(a,en:false) = {
    let alias=a.at("name_en",default:"")
    let name=if en and filled(alias) {alias} else {a.name}
    let ids=a.at("affiliation_list",default:()).map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(u=>u==x)+1))
    let equal=if a.at("equal_contribution",default:false) {"#"} else {""}
    let corr=if a.at("corresponding",default:false) {"*"} else {""}
    let suffix=(if units.len()>1 {ids.join(",")} else {""})+equal+corr
    [#name#if suffix!="" {super(suffix)}]
  }
  let equal=people.any(a=>a.at("equal_contribution",default:false))
  let numbers=()
  if filled(get("clc")) {numbers.push([中图分类号：#get("clc")])}
  if filled(get("document_code")) {numbers.push([文献标识码：#get("document_code")])}
  if filled(get("article_type")) {line(get("article_type"),bold:true,at:right,gap:6pt)}
  line(meta.title,bold:true,at:center,gap:12.9pt,sticky:true)
  if people.len()>0 {line(people.map(a=>display-author(a)).join("　"),at:center,gap:12.9pt)}
  if numbers.len()>0 {line(numbers.join(h(2em)),gap:4pt)}
  for (i,u) in units.enumerate() {
    line(if units.len()>1 {[#(i+1). #u]} else {u},gap:12.9pt)
  }
  if named {
    let corr=people.filter(a=>a.at("corresponding",default:false)).map(a=>a.name)
    if filled(get("corresponding_info")) {line([\*通信作者：#get("corresponding_info")],gap:4pt)}
    else if corr.len()>0 {line([\*通信作者：#corr.join("、")],gap:4pt)}
    if equal {line([\#：共同第一作者],gap:4pt)}
    if filled(get("funding")) {line([基金项目：#get("funding")],gap:4pt)}
    if filled(get("first_author_contact")) {line([第一作者联系方式：#get("first_author_contact")],gap:4pt)}
    if filled(get("author_bio")) {line([作者简介：#get("author_bio")],gap:4pt)}
  }
  if filled(part("abstract")) {line([#strong[摘要：]#part("abstract")],gap:12.9pt)}
  if meta.keywords_list.len()>0 {line([#strong[关键词：]#meta.keywords_list.join("；")],gap:14pt)}
  if filled(get("title_en")) {line(get("title_en"),face:latin-serif,bold:true,at:center,gap:12.9pt,sticky:true)}
  if people.len()>0 and filled(get("title_en")) {line(people.map(a=>display-author(a,en:true)).join(", "),face:latin-serif,at:center,pitch:20.4pt,gap:12.9pt)}
  for (i,u) in units.enumerate() {
    let item=raw.find(v=>v.name==u and filled(v.at("name_en",default:"")))
    if item!=none {line(if units.len()>1 {[#(i+1). #item.name_en]} else {item.name_en},face:latin-serif,gap:12.9pt)}
  }
  if named {
    if filled(get("corresponding_en")) {line([\*Corresponding author: #get("corresponding_en")],face:latin-serif,gap:4pt)}
    if equal {line([\#: Co-first author],face:latin-serif,gap:4pt)}
  }
  if filled(part("abstract-en")) {line([#strong[Abstract: ]#part("abstract-en")],face:latin-serif,pitch:18.1pt,gap:12.9pt)}
  if meta.keywords_en_list.len()>0 {line([#strong[Key words: ]#meta.keywords_en_list.join("; ")],face:latin-serif,gap:12.9pt)}

  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:12.9pt,spacing:12.9pt,justify:false)
  show heading:set block(above:12.9pt,below:12.9pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.8em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
  show figure.caption:set align(center)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  // 2026 guide: captions in both languages; default engine's three-line tables.
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))

  part("body")
  if filled(part("appendix")) {
    let app-label = [附录]
    let app = part("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    app
  }
  if named and filled(part("acknowledgements")) {heading(numbering:none)[致谢];part("acknowledgements")}
  if filled(part("bibliography")) {
    line([【参考文献】],bold:true,at:center,gap:12.9pt,sticky:true)
    render-bib(part("bibliography"),size:10.5pt,leading:12.9pt,entry-spacing:12.9pt)
  }
}
