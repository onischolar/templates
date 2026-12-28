#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let auth=if named {meta.authors}else{()}
  let raw=auth.map(a=>a.affiliation_list).flatten()
  let units=raw.map(x=>x.name).filter(has).dedup()
  let en-unit(u)={
    let a=raw.find(x=>x.name==u and has(x.at("name_en",default:none)))
    if a!=none {a.name_en}else{""}
  }
  let person(a,en:false)={
    let n=if en {a.at("name_en",default:"")}else{a.name}
    let ix=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    [#n#if units.len()>1 and ix.len()>0 {super(ix.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  let unit-line(en:false)=units.enumerate().filter(((i,u))=>not en or has(en-unit(u))).map(((i,u))=>[
    #if units.len()>1 {[(#(i+1)) ]}#if en {en-unit(u)}else{u}
  ]).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:auth.map(a=>a.name))
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:25mm,bottom:25mm),columns:1,numbering:"1",number-align:bottom+center)
  
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,c)
  })
  let front=block(width:100%,{
    row([#meta.title#if named and has(g("funding")) {super("*")}],size:18pt,font:zh-serif,weight:"bold",where:center,below:8pt)
    if auth.len()>0 {row(auth.map(a=>person(a)).join("，"),size:12pt,where:center)}
    if units.len()>0 {row([#unit-line()],size:9pt,where:center,below:5pt)}
    if has(s("abstract")) {row([#strong[摘要：]#s("abstract")],size:10pt)}
    if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("　")],size:10pt)}
    if has(g("clc")) {row([分类号：#g("clc")],size:9pt)}
  })
  let note-fields=(("funding","基金项目"),("author_bio","作者简介"),("correspondence","通信作者"))
  let notes=block(width:100%,{
    line(length:35%,stroke:0.5pt)
    for (key,label) in note-fields {
      if has(g(key)) {row([#label：#g(key)],size:8.5pt)}
    }
  })
  let has-notes=named and note-fields.any(((key,label))=>has(g(key)))
  front
  if has-notes {
    context {
      if measure(notes,width:160mm).height < 180pt {
        place(bottom,float:true,clearance:8pt,notes)
      } else {notes}
    }
  }
  set heading(numbering:"1.1",supplement:[节])
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(center,it))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show footnote.entry:set text(size:8.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  s("body")
  if named and has(s("acknowledgements")) {
    heading(numbering:none)[致谢]
    s("acknowledgements")
  }
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none)[参考文献]
    render-bib(s("bibliography"),size:9pt,leading:4.5pt,hanging-indent:12pt)
  }
  if named and has(g("contribution")) {
    heading(numbering:none)[作者贡献说明：]
    g("contribution")
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    if has(g("title_en")) {row(g("title_en"),font:latin-serif,size:14pt,weight:"bold",where:center,above:10pt)}
    let ea=auth.filter(a=>has(a.at("name_en",default:none)))
    if ea.len()>0 {row(ea.map(a=>person(a,en:true)).join(", "),font:latin-serif,size:11pt,where:center)}
    if units.any(u=>has(en-unit(u))) {row([(#unit-line(en:true))],font:latin-serif,size:9pt,where:center,below:4pt)}
    if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],font:latin-serif,size:10pt)}
    if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10pt)}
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
  if has(s("appendix")) { render-appendix(s("appendix")) }
}
