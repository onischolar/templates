#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let exists(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let english-authors = authors.filter(a => exists(a.at("name_en", default: "")))
  let units=authors.map(a=>a.at("affiliation_list",default:())).flatten().map(a=>a.name).filter(exists).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:28mm,y:25.4mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  // Journal sample uses per-page circled notes, with location from the actual body anchor.
  set footnote.entry(separator:line(length:28%,stroke:.5pt),indent:0pt,clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let band(c,font:zh-serif,size:11pt,w:"regular",pos:left,after:6pt,keep:false)=block(width:100%,below:after,sticky:keep,{
    set text(font:font,size:size,weight:w)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:pos==left)
    align(pos,c)
  })
  band(meta.title,font:zh-serif,size:26pt,w:"bold",pos:center,after:15pt,keep:exists(val("subtitle")) or authors.len()>0)
  if exists(val("subtitle")){band([——#val("subtitle")],size:16pt,pos:center,keep:authors.len()>0)}
  if authors.len()>0{band(authors.map(a=>a.name).join("　"),font:zh-kai,size:14pt,pos:center,after:12pt)}
  if exists(slot("abstract")){band([#text(font:zh-strong)[【内容提要】]#slot("abstract")],font:zh-fangsong,size:11pt)}
  if meta.keywords_list.len()>0{band([#text(font:zh-strong)[【关键词】]#meta.keywords_list.join("；")],font:zh-fangsong,size:11pt)}
  if not meta.is_blind{
    let info=()
    if units.len()>0{info.push(units.join("；"))}
    if exists(val("author_bio")){info.push(val("author_bio"))}
    if info.len()>0{band([#strong[【作者】]#info.join("；")],size:10.5pt)}
    if exists(val("citation_info")){band([#strong[【引用】]#val("citation_info")],size:10.5pt)}
    let foot=(("funding","基金项目："),("contact_address","联系方式："),("corresponding_info","通信作者：")).filter(x=>exists(val(x.first())))
    if foot.len()>0{
      let note=block(width:100%,{
        line(length:32%,stroke:.5pt)
        for (k,l) in foot{band([#strong(l)#val(k)],size:9pt,after:3pt)}
      })
      context{if measure(note,width:154mm).height < 52mm{place(bottom,float:true,clearance:8pt,note)}else{note}}
    }
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()>0{
      let a=n.last()
      if n.len()==1{[#numbering("一",a)　]}
      else if n.len()==2{[（#numbering("一",a)）]}
      else if n.len()==3{numbering("1.",a)}
      else{[(#a)]}
    }
  })
  show heading:set text(font:zh-strong,size:11pt)
  show heading.where(level:1):set text(size:13pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:8pt,below:7pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set block(inset:(left:2em))
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell:set text(size:9.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:7pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:4pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if exists(slot("body")){slot("body")}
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
  if exists(slot("appendix")){ render-appendix(slot("appendix")) }
  if not meta.is_blind and exists(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  if exists(slot("bib_manual")){band([补充参考文献],font:zh-strong,keep:true);slot("bib_manual")}
  if exists(val("title_en")) or exists(slot("abstract-en")) or meta.keywords_en_list.len()>0 or english-authors.len() > 0{
    if exists(val("title_en")){band(val("title_en"),font:latin-serif,size:13pt,w:"bold",pos:left,after:8pt,keep:english-authors.len()>0)}
    if english-authors.len()>0{band(english-authors.map(a=>a.name_en).join(", "),font:latin-serif,size:11pt,w:"bold",pos:left)}
    if exists(slot("abstract-en")){band([#strong[[Abstract] ]#slot("abstract-en")],font:latin-serif,size:11pt)}
    if meta.keywords_en_list.len()>0{band([#strong[[Keywords] ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  }
}
