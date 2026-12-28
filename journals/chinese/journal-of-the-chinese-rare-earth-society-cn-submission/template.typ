#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(u=>u.name).filter(has).dedup()
  let en-unit(n)={
    let u=affiliations.find(u=>u.name==n and has(u.at("name_en",default:"")))
    if u==none {n}else{u.name_en}
  }
  let people(en:false)=authors.map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}#if a.at("corresponding",default:false) {super("*")}]
  }).join(if en {", "}else{"，"})
  let orgs(en:false)=units.enumerate().map(((i,u))=>[
    #if units.len()>1 {[#(i+1). ]}#if en {en-unit(u)}else{u}
  ]).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:22mm,right:18mm,top:33mm,bottom:22mm),columns:2,
    header:context {
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt)
      let n=counter(page).get().first()
      if n==1 {
        align(center,text(size:14pt,font:zh-sans)[中国稀土学报])
        align(center,text(font:latin-serif,size:7.5pt)[JOURNAL OF THE CHINESE RARE EARTH SOCIETY])
      }else{
        grid(columns:(1fr,2fr,1fr),align:(left,center,right),str(n),[中国稀土学报],[])
      }
      line(length:100%,stroke:.75pt)
    },header-ascent:30%)
  set columns(gutter:21.25pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
  set footnote.entry(separator:line(length:35%,stroke:.5pt),clearance:6pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:7.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",where:left,pitch:18pt,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(2pt,pitch - size),spacing:calc.max(2pt,pitch - size),justify:false)
    align(where,c)
  })
  let front=block(width:100%,{
    row(meta.title,size:18pt,font:zh-strong,weight:"bold",sticky:true,above:7pt,below:14pt)
    if authors.len()>0 {row(people(),size:14pt,font:zh-fangsong,sticky:true,below:4pt)}
    if units.len()>0 {row([（#orgs()）],font:zh-fangsong,below:8pt)}
    if has(s("abstract")) {row([#strong[摘要：]#s("abstract")],size:7.5pt)}
    if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")],size:9pt)}
    let codes=()
    if has(m("classification")) {codes.push([中图分类号：#m("classification")])}
    if has(m("document_code")) {codes.push([文献标志码：#m("document_code")])}
    if codes.len()>0 {row(codes.join([　　]),size:9pt)}
  })
  let dates=()
  if signed and has(m("received_date")) {dates.push([收稿日期：#m("received_date")])}
  if signed and has(m("revised_date")) {dates.push([修订日期：#m("revised_date")])}
  let native-mail=authors.filter(a=>a.at("corresponding",default:false)).map(a=>[ #a.name #a.at("email",default:"") ]).join([；])
  let note-lines=if signed {
    (
      if dates.len()>0 {dates.join([；])},
      if has(m("funding")) {[基金项目：#m("funding")]},
      if has(m("author_bio")) {[作者简介：#m("author_bio")]},
      if has(m("corresponding_bio")) {[\* 通讯联系人：#m("corresponding_bio")]}else if has(native-mail) {[\* 通讯联系人：#native-mail]},
    ).filter(has)
  }else{()}
  let notes=if note-lines.len()>0 {
    block(width:100%,{
      set text(font:zh-serif,size:7.5pt)
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
      line(length:35%,stroke:.5pt)
      note-lines.join(linebreak())
    })
  }else{[]}
  context {
    if oni-exceeds-page(front+notes,share:.86) {
      set page(columns:1)
      front
      if note-lines.len()>0 {notes}
    }else{
      place(top,scope:"parent",float:true,clearance:7pt,front)
      if note-lines.len()>0 {place(bottom,scope:"parent",float:true,clearance:7pt,notes)}
    }
  }
  let body=s("body")
  let heads=if body==none {()}else{body.fields().at("children",default:(body,)).filter(c=>c.func()==heading)}
  let first=heads.at(0,default:none)
  let intro=first!=none and first.body in ([引言],[前言],[绪论])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro {
      if n.first()==1 {return []}
      n.at(0)-=1
    }
    numbering("1.1",..n)
  },supplement:[节])
  show heading.where(level:1):it=>if intro and it.body in ([引言],[前言],[绪论]) {[]}else{it}
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set block(above:7.5pt,below:7.5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(font:zh-fangsong,size:14pt,weight:"regular")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:9pt,justify:false)
  show figure.where(kind:image):set align(center)
  show figure.where(kind:table):set align(left)
  show figure.where(kind:table):set par(justify:false)
  show figure:set block(above:7.5pt,below:7.5pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  if has(body) {body}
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
  if has(s("appendix")) {
    render-appendix(s("appendix"),heading-style:v=>row(v,weight:"bold",above:6pt,below:6pt,sticky:true))
  }
  if signed and has(s("acknowledgements")) {row([#strong[致谢：]#s("acknowledgements")],above:6pt)}
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if has(refs) {
    row([参考文献：],font:zh-strong,weight:"bold",sticky:true,above:6pt,below:6pt)
    set par(justify:false)
    render-bib(refs,size:9pt,leading:9pt,entry-spacing:9pt)
  }
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    set page(columns:1)
    if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:18pt,weight:"bold",above:7pt,below:14pt,sticky:true)}
    if authors.len()>0 {row(people(en:true),font:latin-serif,size:14pt,sticky:true,below:5pt)}
    if units.len()>0 {row([(#orgs(en:true))],font:latin-serif,below:6pt)}
    if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:7.5pt)}
    if meta.keywords_en_list.len()>0 {row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:7.5pt)}
  }
}
