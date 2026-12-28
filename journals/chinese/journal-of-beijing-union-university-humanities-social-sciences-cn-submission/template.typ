#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("(1)"))
  let filled(x)=x not in (none,"",[],[ ])
  let f(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let people=if meta.is_blind{()}else{meta.authors}
  let all=people.map(p=>p.at("affiliation_list",default:())).flatten()
  let institutes=all.map(u=>u.name).filter(filled).dedup()
  set document(title:meta.title,author:people.map(p=>p.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let row(c,face:zh-serif,sz:11pt,w:"regular",pos:left,after:6pt,keep:false)=block(width:100%,below:after,sticky:keep,{
    set text(font:face,size:sz,weight:w)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
    align(pos,c)
  })
  let names(en:false)=people.map(p=>{
    let n=p.at("name_en",default:"")
    if en and filled(n){n}else{p.name}
  }).join(if en{"  "}else{"　"})
  let unit-line(en:false)={
    let out=()
    for n in institutes{
      let a=all.find(x=>x.name==n and filled(x.at("name_en",default:"")))
      let s=if en{if a!=none{a.name_en}}else{n}
      if filled(s){out.push(s)}
    }
    out.join(if en{"; "}else{"、"})
  }
  if filled(meta.title){row(meta.title,face:zh-strong,sz:20pt,pos:center,after:10pt,keep:filled(f("subtitle")) or people.len()>0)}
  if filled(f("subtitle")){row([——#f("subtitle")],sz:14pt,pos:center,keep:people.len()>0)}
  if people.len()>0{row(names(),sz:12pt,pos:center,after:9pt)}
  if filled(slot("abstract")){row([#strong[摘　要：]#slot("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if filled(f("clc")){row([#strong[中图分类号：]#f("clc")],sz:10pt)}
  // The submission instructions place funding and complete author details before the text.
  if not meta.is_blind{
    if filled(f("funding")){row([#strong[基金项目：]#f("funding")],sz:10pt)}
    if filled(f("author_bio")){row([#strong[作者简介：]#f("author_bio")],sz:10pt)}
    if filled(unit-line()){row([#strong[作者单位：]#unit-line()],sz:10pt)}
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{numbering("1.",n.last())}
    else if n.len()==4{[（#n.last()）]}
    else{numbering("①",n.last())}
  })
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set align(left)
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell:set text(font:zh-serif,size:9pt)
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
  if filled(slot("body")){slot("body")}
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
  if filled(slot("appendix")){ render-appendix(slot("appendix")) }
  if not meta.is_blind and filled(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  if filled(slot("bibliography")){
    row([参考文献：],face:zh-strong,keep:true)
    {set par(justify:false);render-bib(slot("bibliography"),size:10pt,leading:5pt,entry-spacing:5pt)}
  }
  if filled(f("title_en")) or filled(slot("abstract-en")) or meta.keywords_en_list.len()>0{
    if filled(f("title_en")){row(f("title_en"),face:latin-serif,sz:15pt,w:"bold",pos:center,keep:filled(f("subtitle_en")) or people.len()>0)}
    if filled(f("subtitle_en")){row(f("subtitle_en"),face:latin-serif,sz:12pt,pos:center)}
    if people.len()>0{
      row(names(en:true),face:latin-serif,sz:11.5pt,pos:center,keep:filled(unit-line(en:true)))
      if filled(unit-line(en:true)){row(unit-line(en:true),face:latin-serif,sz:10pt,pos:center)}
    }
    if filled(slot("abstract-en")){row([#strong[Abstract: ]#slot("abstract-en")],face:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif)}
  }
  if not meta.is_blind{
    if filled(f("contact_address")){row([#strong[联系方式：]#f("contact_address")],sz:10pt)}
    if filled(f("corresponding_info")){row([#strong[通信作者：]#f("corresponding_info")],sz:10pt)}
  }
}
