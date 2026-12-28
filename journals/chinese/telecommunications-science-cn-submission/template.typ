#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-caption-en-above
  let actual(x)=x not in (none,"",[],[ ])
  let val(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let authors=if meta.is_blind{()}else{meta.authors}
  let all-units=authors.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=all-units.map(x=>x.name).filter(actual).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  // The editorial Word file has a 15.6 pt document grid and 1.5 line spacing.
  set page(paper:"a4",margin:(x:20mm,top:16mm,bottom:15mm),numbering:none)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12.9pt,spacing:12.9pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,w:"regular",pos:left,after:8pt,keep:false)=block(width:100%,below:after,sticky:keep,{
    set text(font:font,size:size,weight:w)
    set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:pos==left)
    align(pos,c)
  })
  let author-names(en:false)=authors.map(a=>{
    let e=a.at("name_en",default:"")
    if en and actual(e){e}else{a.name}
    let ids=a.at("affiliation_list",default:()).map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    if units.len()>1 and ids.len()>0{super(ids.join(","))}
  }).join(if en{", "}else{"，"})
  let affiliation-lines(en:false)={
    let rows=()
    for (i,u) in units.enumerate(){
      let e=all-units.find(x=>x.name==u and actual(x.at("name_en",default:"")))
      let value=if en{if e!=none{e.name_en}}else{u}
      if actual(value){rows.push(if units.len()>1{[#(i+1). #value]}else{value})}
    }
    rows
  }
  row(meta.title,size:14pt,w:"bold",pos:center,after:12pt,keep:true)
  if authors.len()>0{
    row(author-names(),pos:center,keep:true)
    let a=affiliation-lines()
    if a.len()>0{row([（#a.join([；#linebreak()])）],pos:center,after:12pt)}
  }
  if actual(part("abstract")){row([#strong[摘　要：]#part("abstract")],keep:meta.keywords_list.len()>0)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  let codes=()
  for(k,l) in (("clc","中图分类号："),("document_code","文献标识码：")){
    if actual(val(k)){codes.push([#strong(l)#val(k)])}
  }
  if codes.len()>0{row(codes.join(h(2em)))}
  if actual(val("title_en")) or actual(part("abstract-en")) or meta.keywords_en_list.len()>0{
    if actual(val("title_en")){row(val("title_en"),font:latin-serif,size:14pt,w:"bold",pos:center,keep:true)}
    if authors.len()>0{
      row(author-names(en:true),font:latin-serif,pos:center,keep:true)
      let a=affiliation-lines(en:true)
      if a.len()>0{row(a.join([;#linebreak()]),font:latin-serif,pos:center)}
    }
    if actual(part("abstract-en")){row([#strong[Abstract: ]#part("abstract-en")],font:latin-serif,keep:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join(", ")],font:latin-serif,after:13pt)}
  }
  if not meta.is_blind{
    let f=()
    if actual(val("received_date")){f.push([#strong[收稿日期：]#val("received_date")])}
    if actual(val("revised_date")){f.push([#strong[修回日期：]#val("revised_date")])}
    for(k,l) in (("corresponding_info","通信作者："),("funding","基金项目："),("funding_en","Foundation Items: "),("contact_address","联系方式：")){
      if actual(val(k)){f.push([#strong(l)#val(k)])}
    }
    if f.len()>0{
      let note=block(width:100%,{
        line(length:30%,stroke:.5pt)
        set text(size:9pt,font:zh-serif)
        set par(first-line-indent:0pt,leading:5pt,spacing:4pt,justify:false)
        for x in f{x;parbreak()}
      })
      context{if measure(note,width:170mm).height < 50mm{place(bottom,float:true,clearance:8pt,note)}else{note}}
    }
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set align(left)
  show heading:set par(first-line-indent:0pt,leading:9pt,spacing:9pt,justify:false)
  show heading:set block(above:12.9pt,below:9pt,sticky:true)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show table.cell:set text(size:10pt)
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
  if actual(part("body")){part("body")}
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
  if actual(part("appendix")){ render-appendix(part("appendix")) }
  if not meta.is_blind and actual(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  if actual(part("bibliography")){
    row([参考文献：],size:14pt,w:"bold",keep:true)
    {set par(justify:false);render-bib(part("bibliography"),size:10.5pt,leading:8pt,entry-spacing:8pt)}
  }
  if not meta.is_blind and (actual(val("author_bio")) or actual(part("author-photos"))){
    row([\[作者简介\]],size:12pt,w:"bold",keep:true)
    if actual(val("author_bio")){row(val("author_bio"),size:12pt)}
    if actual(part("author-photos")){
      set figure(numbering:none)
      show figure.caption: none
      part("author-photos")
    }
  }
}
