#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let value(k)=meta.at(k,default:none)
  let present(v)=v!=none and v!=""
  let flow(sz:12pt,pitch:20.4pt,face:zh-serif,locale:"zh",indent:24pt,just:true)=it=>{
    set text(font:face,size:sz,lang:locale,top-edge:sz,bottom-edge:0pt)
    set par(leading:pitch - sz,spacing:pitch - sz,first-line-indent:(amount:indent,all:true),justify:just)
    it
  }
  let field(k,v,follow:false)=if present(v) {block(sticky:follow,above:5pt,[#strong(k)#v])}
  let section(it)=block(sticky:true,above:12pt,below:7pt,text(font:zh-serif,size:14pt,weight:"bold",it))
  set page(paper:"a4",margin:(x:19.1mm,y:25.4mm),header:none,footer:none,numbering:none)
  set document(title:meta.title,author:authors.map(x=>x.name))
  
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  })
  show heading:it=>{
    let top=it.level==1
    let title=text(font:zh-serif,size:if top {14pt}else{12pt},weight:"bold",it)
    if top {align(center,block(sticky:true,above:20.4pt,below:8pt,title))}
    else {block(sticky:true,inset:(left:24pt),above:8pt,below:5pt,title)}
  }
  set table(stroke:none,inset:(x:4pt,y:3pt))
  show table:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:3.1pt,spacing:3.1pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline) {
      table(columns:t.columns,align:t.align,inset:t.inset,
        table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.45pt)),
        ..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[#h(.5em)])
  show figure.caption:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3.1pt,spacing:3.1pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set block(above:20.4pt,below:20.4pt)
  show figure.where(kind:image):set block(above:20.4pt,below:20.4pt)
  show:flow()
  if named and (authors.len()>0 or present(value("authors_information"))) {
    {
      show:flow(indent:0pt)
      align(center,section([作者信息页]))
      for a in authors {
        let units=a.affiliation_list.map(u=>u.name).filter(present).dedup()
        block(above:5pt,[#strong(a.name)#if units.len()>0 {[: #units.join("；")]}])
      }
      if present(value("authors_information")) {block(breakable:true,value("authors_information"))}
    }
    pagebreak(weak:true)
  }
  {
    show:flow(indent:0pt)
    align(center,block(sticky:true,below:10pt,text(font:zh-serif,size:18pt,weight:"bold",meta.title)))
    if present(value("subtitle")) {
      align(center,block(sticky:true,below:10pt,text(font:zh-serif,size:14pt,[——#value("subtitle")])))
    }
    if named and authors.len()>0 {
      align(center,block(sticky:true,below:10pt,authors.map(a=>a.name).join(h(1.5em))))
    }
    field("内容提要：",slots.at("abstract",default:none),follow:meta.keywords_list.len()>0)
    if meta.keywords_list.len()>0 {field("关键词：",meta.keywords_list.join("； "))}
    field("JEL 分类号：",value("jel"))
    field("中图分类号：",value("clc"))
    if named {field("作者简介：",value("authors_bio"));field("基金项目：",value("funding"))}
  }
  v(12pt)
  slots.body
  if named and "acknowledgements" in slots {section([致谢]);slots.acknowledgements}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    section([参考文献：])
    {
      show:flow(indent:0pt,just:false)
      set par(hanging-indent:20pt)
      render-bib((slots.at("bib_manual", default: none)))
      for e in slots.bib_entries {
        block(width:100%,breakable:true,below:8.4pt,{
          if e.target!=none {[#metadata(none)#label(e.target)]}
          e.body
        })
      }
    }
  }
  if present(value("title_en")) or "abstract-en" in slots or meta.keywords_en_list.len()>0 {
    show:flow(face:latin-serif,locale:"en",indent:0pt,just:false)
    if present(value("title_en")) {align(center,block(sticky:true,above:13pt,below:7pt,
      text(size:18pt,weight:"bold",value("title_en"))))}
    if named {
      let rows=authors.filter(a=>present(a.at("name_en",default:none))).map(a=>{
        let other=a.affiliation_list.map(u=>u.at("name_en",default:none)).filter(present).dedup()
        [#a.name_en#if other.len()>0 {[(#other.join("; "))]}]
      })
      if rows.len()>0 {align(center,block(below:7pt,rows.join(h(1em))))}
    }
    field("Abstract: ",slots.at("abstract-en",default:none),follow:meta.keywords_en_list.len()>0)
    if meta.keywords_en_list.len()>0 {field("Key words: ",meta.keywords_en_list.join(", "))}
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
    render-appendix(slots.appendix,heading-style:section)
  }
}
