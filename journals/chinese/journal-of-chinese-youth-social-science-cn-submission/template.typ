#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let filled(x)=x not in (none,"",[],[ ])
  let value(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let units=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:23mm,top:25mm,bottom:25mm),numbering:"· 1 ·",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set footnote.entry(indent:0pt,gap:3pt,clearance:9pt,separator:line(length:28%,stroke:.45pt))
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  let paragraph(c,size:10.5pt,font:zh-serif,weight:"regular",alignment:left,gap:5pt,keep:false,inset:0pt)=block(width:100%,sticky:keep,below:gap,inset:(x:inset),{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:alignment==left)
    align(alignment,c)
  })
  let byline(en:false)=authors.map(a=>{
    let tr=a.at("name_en",default:"")
    if en and filled(tr){tr}else{a.name}
  }).join(if en{", "}else{"　"})
  let institute(en:false)=units.map(u=>if en{u.at("name_en",default:"")}else{u.name}).filter(filled).dedup().join(if en{"; "}else{"；"})
  if filled(value("section")){paragraph(value("section"),size:10.5pt,font:zh-strong,alignment:right,gap:10pt)}
  paragraph(meta.title,size:22pt,font:zh-strong,alignment:center,gap:12pt,keep:true)
  if authors.len()>0{
    paragraph(byline(),size:14pt,font:zh-kai,alignment:center,keep:true)
    if filled(institute()){paragraph([（#institute()）],size:10.5pt,font:zh-kai,alignment:center,gap:10pt,keep:true)}
  }
  if filled(part("abstract")){paragraph([#text(font:zh-strong)[【摘要】]#part("abstract")],font:zh-kai,inset:10mm,keep:meta.keywords_list.len()>0)}
  if meta.keywords_list.len()>0{paragraph([#text(font:zh-strong)[【关键词】]#meta.keywords_list.join("　")],font:zh-kai,inset:10mm,gap:10pt)}
  let info=if meta.is_blind{()}else{
    (("received_date","收稿日期："),("author_bio","作者简介："),("funding","基金项目："),("corresponding_info","通信作者："),("contact_address","联系信息：")).filter(x=>filled(value(x.first())))
  }
  if info.len()>0{
    let notes=block(width:100%,{
      set text(font:zh-serif,size:9pt)
      set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
      line(length:35%,stroke:.5pt)
      for (k,l) in info{[#text(font:zh-strong)[#l]#value(k)];parbreak()}
    })
    context{if measure(notes,width:164mm).height < 55mm{place(bottom,float:true,clearance:8pt,notes)}else{notes}}
  }
  set heading(numbering:(..nums)=>{
    let n=nums.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{numbering("1.",n.last())}
    else{[（#n.last()）]}
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"regular")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set block(above:9pt,below:6pt,sticky:true)
  show heading.where(level:2):set block(above:7pt,below:5pt,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  let runin(it)=context{
    let n=if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))}else{[]}
    [#text(font:zh-serif,weight:"regular")[#n#h(.5em)#it.body]#h(1em)]
  }
  show heading.where(level:3):it=>runin(it)
  show heading.where(level:4):it=>runin(it)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell:set text(font:zh-serif,size:10.5pt)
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
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if filled(part("body")){oni-run-in-headings(part("body"),levels:(3,4))}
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
  if filled(part("appendix")){
    render-appendix(part("appendix"),flow:x=>oni-run-in-headings(x,levels:(3,4)))
  }
  if not meta.is_blind and filled(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  if filled(part("bibliography")){
    paragraph([【参考文献】],font:zh-strong,size:10.5pt,keep:true)
    {set par(justify:false);render-bib(part("bibliography"),size:10pt,leading:4pt,entry-spacing:4pt)}
  }
  // Current sample has no English summary; if supplied, keep the author's full translation.
  if filled(value("title_en")) or filled(part("abstract-en")) or meta.keywords_en_list.len()>0{
    if filled(value("title_en")){paragraph(value("title_en"),size:15pt,font:latin-serif,weight:"bold",alignment:center,keep:true)}
    if authors.len()>0{
      paragraph(byline(en:true),font:latin-serif,alignment:center,keep:true)
      if filled(institute(en:true)){paragraph(institute(en:true),font:latin-serif,alignment:center)}
    }
    if filled(part("abstract-en")){paragraph([#strong[Abstract: ]#part("abstract-en")],font:latin-serif,keep:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{paragraph([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
