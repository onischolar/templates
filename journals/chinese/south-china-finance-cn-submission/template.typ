#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let value(k)=meta.at(k,default:none)
  let present(v)=v!=none and v!=""
  let units=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(present).dedup()
  let marks(a)=a.affiliation_list.map(u=>u.name).dedup().filter(u=>u in units).map(u=>str(units.position(x=>x==u)+1))
  let display(body,size:14pt,pitch:24.15pt,indent:28pt,family:zh-serif,locale:"zh",just:true)={
    set text(font:family,size:size,lang:locale,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:(amount:indent,all:true),leading:pitch - size,spacing:pitch - size,justify:just)
    body
  }
  let field(label,content)=if present(content) {block(above:5pt,[#strong(label)#content])}
  let title(t)=align(center,block(sticky:true,below:12pt,display(text(weight:"bold",t),size:16pt,pitch:22pt,indent:0pt)))
  let section(t)=block(sticky:true,above:11pt,below:6pt,text(weight:"bold",t))
  let contact=(("通讯作者：","corresponding_name"),("手机号码：","contact_mobile"),("通讯地址：","contact_address"),
    ("邮政编码：","contact_postcode"),("Email：","contact_email"),("基金项目：","funding"))
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    numbering(if a.len()==1 {"一、"}else if a.len()==2 {"（一）"}else if a.len()==3 {"1."}else{"（1）"},a.last())
  })
  show heading:it=>context block(sticky:true,above:12pt,below:7pt,display(text(weight:"bold",[
    #if it.numbering!=none {counter(heading).display(it.numbering);h(.28em)}#it.body
  ]),indent:0pt,just:false))
  set figure(gap:8pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:12pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt)
  set table(stroke:(x,y)=>if y==0 {(top:1pt,bottom:.5pt)}else{none},inset:(x:6pt,y:4pt),align:center)
  show table:it=>block(stroke:(bottom:1pt),display(it,size:12pt,pitch:17pt,indent:0pt))
  set math.equation(numbering:"(1)",number-align:end)
  show math.equation.where(block:true):it=>block(inset:(left:28pt),align(left,it))
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  if named and (authors.len()>0 or present(value("title_en")) or present(value("author_credentials")) or contact.any(((_,k))=>present(value(k)))) {
    title(meta.title)
    if present(value("title_en")) {align(center,block(sticky:true,below:12pt,
      display(text(weight:"bold",value("title_en")),size:14pt,pitch:19pt,indent:0pt,family:latin-serif,locale:"en")))}
    {
      show:display.with(size:12pt,pitch:18pt,indent:0pt)
      for a in authors {
        let author-detail=(a.at("education",default:none),a.at("academic_title",default:none)).filter(present)
        let unit-nums=marks(a)
        block(above:5pt,[#a.name#if units.len()>1 and unit-nums.len()>0 {super(unit-nums.join(","))}
          #if author-detail.len()>0 {[，#author-detail.join("，")]}])
      }
      if units.len()>0 {
        for (i,u) in units.enumerate() {block(above:3pt,[#if units.len()>1 {[#(i+1). ]}#u])}
      }
      field("作者学历、职称：",value("author_credentials"))
      for (s,k) in contact {field(s,value(k))}
    }
    pagebreak(weak:true)
  }
  title(meta.title)
  {
    show:display.with(indent:0pt)
    field("摘要：",slots.at("abstract",default:none))
    if meta.keywords_list.len()>0 {field("关键词：",meta.keywords_list.join("；"))}
    field("中图分类号：",value("clc"))
  }
  display(slots.body)
  if slots.at("bibliography",default:none) not in (none,[],[ ]) {
    section([参考文献])
    show:display.with(size:12pt,pitch:18pt,indent:0pt,just:false)
    {set par(first-line-indent:0pt,hanging-indent:1.25em);slots.at("bib_manual", default: none)}
    for e in slots.bib_entries.filter(e=>e.lang!="zh")+slots.bib_entries.filter(e=>e.lang=="zh") {
      block(width:100%,inset:(left:1.25em),below:4pt,{
        set par(first-line-indent:(amount:-1.25em,all:true))
        if e.target!=none {[#metadata(none)#label(e.target)]}
        e.body
      })
    }
  }
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    counter(heading).update(0)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#lab A]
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
  if "appendix" in slots {
    render-appendix(slots.appendix,heading-style:section,flow:display)
  }
}
