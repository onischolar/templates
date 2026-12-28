#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let supplied(x) = x not in (none,"",[],[ ])
  let val(k) = meta.at(k,default:"")
  let slot(k) = slots.at(k,default:none)
  let contributors = if meta.is_blind { () } else { meta.authors }
  let org-records = contributors.map(a=>a.at("affiliation_list",default:())).flatten()
  let org-names = org-records.map(a=>a.name).filter(supplied).dedup()
  set document(title:meta.title,author:contributors.map(a=>a.name))
  // The university's two-page submission template uses A4, about 20 mm margins and right-hand footer page numbers.
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:bottom+right)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let line-entry(body,font-face:zh-serif,sz:9pt,weight:"regular",al:left,gap:5.25pt,sticky:false,italic:false) = block(width:100%,below:gap,sticky:sticky,{
    set text(font:font-face,size:sz,weight:weight,style:if italic {"italic"} else {"normal"})
    set par(first-line-indent:0pt,leading:sz/2,spacing:sz/2,justify:al == left)
    align(al,body)
  })
  let person(a,en:false) = {
    let trans = a.at("name_en",default:"")
    if en and supplied(trans) { trans } else { a.name }
    let ids = a.at("affiliation_list",default:()).map(x=>x.name).filter(n=>n in org-names).dedup()
    if org-names.len() > 1 and ids.len() > 0 { super(ids.map(n=>str(org-names.position(x=>x == n)+1)).join(",")) }
  }
  let organizations(en:false) = {
    let out = ()
    for (i,n) in org-names.enumerate() {
      let a = org-records.find(x=>x.name == n and supplied(x.at("name_en",default:"")))
      let str-org = if en { if a != none { a.name_en } } else { n }
      if supplied(str-org) { out.push(if org-names.len() > 1 { [#(i+1). #str-org] } else { str-org }) }
    }
    out.join(if en {"; "} else {"；"})
  }
  // 小标宋 has no portable equivalent in the common font groups; bold serif preserves its title weight and size.
  line-entry(meta.title,font-face:zh-serif,sz:24pt,weight:"bold",al:center,gap:12pt,sticky:true)
  if contributors.len() > 0 {
    line-entry(contributors.map(a=>person(a)).join("，"),font-face:zh-fangsong,sz:14pt,al:center,gap:10pt,sticky:true)
    if org-names.len() > 0 {
      line-entry([（#organizations()）],font-face:zh-fangsong,sz:10.5pt,al:center,gap:10pt)
    }
  }
  if supplied(slot("abstract")) { line-entry([#strong[摘　要：]#slot("abstract")],font-face:zh-kai,gap:3pt) }
  if meta.keywords_list.len() > 0 { line-entry([#strong[关键词：]#meta.keywords_list.join("；")],font-face:zh-kai,gap:9pt) }
  if supplied(val("clc")) { line-entry([#strong[中图分类号：]#val("clc")],font-face:zh-kai,gap:8pt) }
  if not meta.is_blind {
    for (key,label) in (("funding","基金项目："),("author_bio","作者简介："),("corresponding_info","通信作者："),("contact_address","联系信息：")) {
      if supplied(val(key)) { line-entry([#strong[#label]#val(key)],font-face:zh-kai,gap:8pt) }
    }
  }
  let levels(..n) = {
    let a=n.pos()
    if a.len() == 1 { numbering("一、",a.first()) }
    else if a.len() == 2 { numbering("（一）",a.at(1)) }
    else if a.len() == 3 { numbering("1.",a.at(2)) }
    else { numbering("（1）",a.last()) }
  }
  set heading(numbering:levels)
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(font:zh-serif,weight:"regular")
  show heading.where(level:4):set text(font:zh-serif,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading:set block(above:10.5pt,below:8pt,sticky:true)
  show heading:set align(left)
  show heading.where(numbering:levels):it=>pad(left:21pt,it)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.75pt,spacing:3.75pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    p.words
    if p.kind == table {
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    } else {
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note != none { block(width:100%,above:3pt,align(left,text(size:7.5pt,p.note))) }
    p.footnotes
  })
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  if supplied(slot("body")) { slot("body") }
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
  if supplied(slot("appendix")) { render-appendix(slot("appendix")) }
  if not meta.is_blind and supplied(slot("acknowledgements")) {
    heading(numbering:none)[致谢]
    slot("acknowledgements")
  }
  if supplied(slot("bibliography")) {
    block(width:100%,sticky:true,above:9pt,below:5pt,text(font:zh-kai,size:9pt,weight:"bold")[参考文献：])
    set text(font:zh-kai)
    render-bib(slot("bibliography"),size:9pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if supplied(val("title_en")) or supplied(slot("abstract-en")) or meta.keywords_en_list.len() > 0 {
    if supplied(val("title_en")) { line-entry(val("title_en"),font-face:latin-serif,sz:14pt,weight:"bold",al:center,gap:10pt,sticky:true) }
    if contributors.len() > 0 {
      line-entry(contributors.map(a=>person(a,en:true)).join(", "),font-face:latin-serif,sz:10.5pt,al:center,sticky:true)
      let eng = organizations(en:true)
      if supplied(eng) { line-entry([(#eng)],font-face:latin-serif,sz:9pt,al:center,italic:true,gap:9pt) }
    }
    if supplied(slot("abstract-en")) { line-entry([#strong[Abstract: ]#slot("abstract-en")],font-face:latin-serif,sz:10.5pt) }
    if meta.keywords_en_list.len() > 0 { line-entry([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font-face:latin-serif,sz:10.5pt) }
  }
}
