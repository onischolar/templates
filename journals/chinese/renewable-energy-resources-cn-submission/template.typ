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
  let english-authors = authors.filter(a => has(a.at("name_en", default: "")))
  let people(en:false)=(if en { english-authors } else { authors }).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{"，"})
  let orgs(en:false)=units.enumerate().map(((i,u))=>[
    #if units.len()>1 {[#(i+1). ]}#if en {en-unit(u)}else{u}
  ]).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:10pt,bottom-edge:0pt)
  set page(width:210mm,height:286mm,margin:(left:20mm,right:20mm,top:24.9mm,bottom:15mm),
    header:context {
      let n=counter(page).get().first()
      if n>1 {
        set text(font:zh-serif,size:9pt)
        set par(first-line-indent:0pt)
        let short=if authors.len()>0 {authors.first().name+if authors.len()>1 {"，等 "}else{" "}}else{""}
        align(center,if calc.rem(n,2)==0 {[可再生能源]}else{[#short#meta.title]})
        line(length:100%,stroke:.4pt)
      }
    },
    footer:context {
      let n=counter(page).get().first()
      set par(first-line-indent:0pt)
      align(if calc.rem(n,2)==0 {left}else{right},[—#n—])
    })
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  let row(c,size:10pt,font:zh-serif,weight:"regular",style:"normal",where:left,leading:5pt,above:0pt,below:0pt,sticky:false)=block(width:100%,sticky:sticky,above:above,below:below,{
    set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:where==left)
    align(where,c)
  })
  row(meta.title,size:16pt,font:zh-strong,weight:"bold",where:center,sticky:true,above:19pt,below:16pt)
  if authors.len()>0 {row(people(),size:12pt,where:center,sticky:true,above:2pt,below:3pt)}
  if units.len()>0 {row([（#orgs()）],size:9pt,where:center,below:14pt)}
  block(inset:(x:5mm),{
    if has(s("abstract")) {row([#strong[摘　要：]#s("abstract")],leading:6pt,below:16pt)}
    if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")],leading:6pt,below:16pt)}
  })
  let body=s("body")
  let heads=if body==none {()}else{body.fields().at("children",default:(body,)).filter(c=>c.func()==heading)}
  let first=heads.at(0,default:none)
  let intro=first!=none and first.body in ([引言],[前言],[绪论])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro {n.at(0)-=1}
    n.map(str).join(".")
  },supplement:[节])
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set text(size:11pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set text(font:zh-serif,size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"（1）",supplement:[式],number-align:right)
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
    render-appendix(s("appendix"),heading-style:v=>row(v,font:zh-strong,weight:"bold",sticky:true,above:6pt,below:6pt))
  }
  if signed and has(s("acknowledgements")) {row([#strong[致谢：]#s("acknowledgements")],above:6pt)}
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if has(refs) {
    row([参考文献：],size:12pt,font:zh-strong,weight:"bold",above:6pt,below:6pt,sticky:true)
    set par(justify:false)
    render-bib(refs,size:8.5pt,leading:4.1pt,entry-spacing:4.1pt)
  }
  if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:12pt,weight:"bold",where:center,above:24pt,below:8pt,sticky:true)}
  if english-authors.len() > 0 {row(people(en:true),font:latin-serif,size:10.5pt,style:"italic",where:center,sticky:true,below:4pt)}
  if units.len()>0 and (english-authors.len() > 0 or affiliations.any(a => has(a.at("name_en", default: "")))) {row([(#orgs(en:true))],font:latin-serif,size:8pt,where:center,below:6pt)}
  if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],size:8pt,font:latin-serif,leading:6.5pt,above:6pt)}
  if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],size:8pt,font:latin-serif,leading:6.5pt,above:6pt)}
  if signed {
    if has(m("received_date")) {row([收稿日期：#m("received_date")],size:8pt,above:12pt)}
    if has(m("funding")) {row([基金项目：#m("funding")],size:8pt)}
    if has(m("author_bio")) {row([作者简介：#m("author_bio")],size:8pt)}
    if has(m("corresponding_bio")) {row([通信作者：#m("corresponding_bio")],size:8pt)}
  }
}
