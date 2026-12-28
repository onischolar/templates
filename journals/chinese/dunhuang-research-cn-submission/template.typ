#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures.with(layout:p=>{
    let title=block(width:100%,sticky:p.above,align(center,p.caption))
    let item=if p.kind==image {align(center,p.body)}else{p.body}
    if p.above {
      p.words
      title
      item
    }else{
      item
      title
    }
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })
  let g(k)=meta.at(k,default:"")
  let get(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(u=>u.name).filter(has).dedup()
  let en-unit(u)={
    let m=affiliations.find(x=>x.name==u and has(x.at("name_en",default:none)))
    if m!=none {m.name_en}else{""}
  }
  let author(a,english:false)={
    let name=if english {a.at("name_en",default:"")}else{a.name}
    let indexes=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#name#if units.len()>1 and indexes.len()>0 {super(indexes.join(","))}]
  }
  let unit-row(english:false)=units.enumerate().filter(((i,u))=>not english or has(en-unit(u))).map(((i,u))=>[
    #if units.len()>1 {[(#(i+1)) ]}#if english {en-unit(u)}else{u}
  ]).join(if english {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"· 1 ·",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,c)
  })
  row(meta.title,size:18pt,weight:"bold",where:center,below:10pt)
  if authors.len()>0 {row(authors.map(a=>author(a)).join("　"),size:12pt,where:center)}
  if units.len()>0 {row([（#unit-row()）],size:10.5pt,where:center,below:6pt)}
  if has(get("abstract")) {row([#strong[内容摘要：]#get("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(g("clc")) or has(g("document_code")) {
    row([#if has(g("clc")) {[中图分类号：#g("clc")]}#if has(g("document_code")) {[　文献标识码：#g("document_code")]}])
  }
  {
    set text(font:latin-serif,lang:"en")
    if has(g("title_en")) {row(g("title_en"),font:latin-serif,size:15pt,weight:"bold",where:center,above:9pt,below:5pt)}
    let translated=authors.filter(a=>has(a.at("name_en",default:none)))
    if translated.len()>0 {row(translated.map(a=>author(a,english:true)).join("  "),font:latin-serif,size:11pt,where:center)}
    if units.any(u=>has(en-unit(u))) {row([(#unit-row(english:true))],font:latin-serif,size:10pt,where:center,below:5pt)}
    if has(get("abstract-en")) {row([#strong[Abstract:] #get("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif,below:6pt)}
  }
  let fields=(("funding","基金项目"),("author_bio","作者简介"),("correspondence","通信信息"))
  if named and fields.any(((key,title))=>has(g(key))) {
    let notes=block(width:100%,{
      line(length:35%,stroke:0.5pt)
      for (key,title) in fields {
        if has(g(key)) {row([#title：#g(key)],size:9pt)}
      }
    })
    context {
      if measure(notes,width:160mm).height < 180pt {
        place(bottom,float:true,clearance:6pt,notes)
      }else{notes}
    }
  }
  set heading(numbering:(..nums)=>{
    let n=nums.pos()
    if n.len()==1 {numbering("一　",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  },supplement:[节])
  show heading:set block(sticky:true,above:7pt,below:5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set block(inset:(left:2em))
  show heading.where(level:3):set block(inset:(left:2em))
  show heading.where(level:4):set block(inset:(left:2em))
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(font:zh-serif,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,stroke:0.4pt)
  show table.cell:set align(left+top)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  
  show footnote.entry:it=>{show super:s=>s.body;it}
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  get("body")
  if named and has(get("acknowledgements")) {
    heading(numbering:none)[致谢]
    get("acknowledgements")
  }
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
  if has(get("appendix")) { render-appendix(get("appendix")) }
  if has(get("bibliography")) or has(get("bib_manual")) {
    row([参考文献：],weight:"bold",above:7pt)
    render-bib(get("bibliography"),size:9pt,leading:4.5pt,hanging-indent:2em)
  }
}
