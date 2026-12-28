#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let names=authors.map(a=>a.name).join("　")
  let english=authors.map(a=>a.at("name_en",default:"")).filter(has).join(", ")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  // Native footnote elements preserve one shared endnote sequence and links.
  let target(n)=label("hlmxk-note-"+str(n))
  let circle(n)=numbering("①",n)
  let refs=slots.at("bib_entries",default:())
  let bib-targets=refs.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:it=>if it.dest in bib-targets {it.body}else{it}
  set footnote(numbering:circle)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(target(n),circle(n)))
  }
  let row(c,size:10.5pt,font:zh-serif,pos:left,weight:"regular",above:0pt,below:5pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,font:zh-serif,size:16pt,pos:center,below:9pt,sticky:true)
  if has(names) {row(names,pos:center,sticky:true)}
  if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:12pt,pos:center,sticky:true)}
  if has(english) {row(english,font:latin-serif,pos:center)}
  if has(s("abstract")) {row([#strong[内容提要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("　")])}
  if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0 {row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:(..args)=>{
    let n=args.pos()
    let k=n.last()
    if n.len()==1 {numbering("一",k)}
    else if n.len()==2 {numbering("（一）",k)}
    else if n.len()==3 {numbering("1",k)}
    else {numbering("（1）",k)}
  },supplement:[节])
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:5pt,sticky:true)
  show heading.where(level:1):set align(center)
  show quote.where(block:true):set text(font:zh-fangsong,size:10.5pt)
  show quote.where(block:true):set block(inset:(left:2em),above:15pt,below:15pt)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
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
  if has(s("appendix")) { render-appendix(s("appendix")) }
  if named and has(m("funding")) {row([#text("*")#m("funding")],above:8pt)}
  if named and has(s("acknowledgements")) {s("acknowledgements")}
  context {
    let notes=query(footnote)
    let manual=s("bib_manual")
    if notes.len()>0 or has(manual) {
      row([注释：],weight:"bold",above:8pt,sticky:true)
      for f in notes {
          let n=counter(footnote).at(f.location()).first()
          block(width:100%,{
            set text(size:10.5pt)
            set par(first-line-indent:0pt,hanging-indent:1.5em,leading:5pt,spacing:5pt)
            [#circle(n)#target(n) #f.body]
          })
        }
      if has(manual) {render-bib(manual,size:10.5pt,leading:5pt,entry-spacing:5pt)}
    }
  }
  if named and has(m("author_bio")) {row([作者简介：#m("author_bio")],above:8pt)}
  if named and has(m("postal_contact")) {row([联系信息：#m("postal_contact")])}
}
