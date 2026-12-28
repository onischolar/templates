#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
    set footnote(numbering: page-footnotes("①"))
  let used(x) = x not in (none, "", [], [ ])
  let val(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  let mode = val("output_part")
  let blind = meta.is_blind
  let authors = if blind { () } else { meta.authors }
  let affs = authors.map(a => a.at("affiliation_list", default: ())).flatten()
  let units = affs.map(a => a.name).filter(used).dedup()
  set document(title:meta.title, author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:24mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let paragraph(body,font:zh-serif,size:11pt,weight:"regular",al:left,gap:5pt,sticky:false) = block(width:100%,below:gap,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:al==left)
    align(al,body)
  })
  let tag(s)=text(font:zh-strong,weight:"bold",[［#s］])
  let names(a,en:false)={
    let trans=a.at("name_en",default:"")
    if en and used(trans) { trans } else { a.name }
    let own=a.at("affiliation_list",default:()).map(x=>x.name).filter(x=>x in units).dedup()
    if units.len()>1 and own.len()>0{
      super(own.map(x=>str(units.position(n=>n==x)+1)).join(","))
    }
  }
  let addresses(en:false)={
    let result=()
    for (i,n) in units.enumerate(){
      let orig=affs.find(x=>x.name==n and used(x.at("name_en",default:"")))
      let print=if en{if orig!=none{orig.name_en}}else{n}
      if used(print){result.push(if units.len()>1{[#(i+1). #print]}else{print})}
    }
    result.join(if en{"; "}else{"；"})
  }
  // The editor requests author information on a separate page for anonymous peer review.
  if mode=="author-page"{
    paragraph([作者信息页],font:zh-strong,size:18pt,weight:"bold",al:center,gap:15pt,sticky:true)
    paragraph([#tag("篇名") #meta.title],size:12pt)
    if used(val("title_en")) { paragraph([#tag("英文篇名") #val("title_en")],size:12pt) }
    for a in authors {
      paragraph([#tag("姓名") #a.name],size:12pt)
      if used(a.at("name_en",default:"")) { paragraph([#tag("英文姓名") #a.name_en]) }
      for u in a.at("affiliation_list",default:()) {
        if used(u.name){paragraph([#tag("单位") #u.name])}
        if used(u.at("name_en",default:"")){paragraph([#tag("英文单位") #u.name_en])}
      }
      if used(a.at("email",default:"")){paragraph([#tag("电子邮箱") #a.email])}
    }
    for (k,l) in (("author_bio","作者简介"),("contact_address","联系方式"),("corresponding_info","补充联系信息"),("funding","基金项目")) {
      if used(val(k)){paragraph([#tag(l) #val(k)],size:12pt)}
    }
  }else{
    paragraph(meta.title,font:zh-strong,size:20pt,weight:"bold",al:center,gap:16pt,sticky:true)
    if used(val("subtitle")) { paragraph([——#val("subtitle")],size:14pt,al:center,sticky:true) }
    if authors.len()>0{
      paragraph(authors.map(a=>names(a)).join("　"),font:zh-sans,size:13pt,al:center,gap:8pt)
      if units.len()>0{paragraph([（#addresses()）],font:zh-fangsong,size:10.5pt,al:center,gap:12pt)}
    }
    if used(slot("abstract")) {
      paragraph([#tag("摘要") #slot("abstract")],size:10.5pt,font:zh-serif)
    }
    if meta.keywords_list.len()>0 {
      paragraph([#tag("关键词") #meta.keywords_list.join("；")],size:10.5pt)
    }
    let labels=()
    for (k,l) in (("clc","中图分类号"),("document_code","文献标识码"),("doi","DOI")) {
      if used(val(k)){labels.push([#tag(l) #val(k)])}
    }
    if labels.len()>0 { paragraph(labels.join(h(1.5em)),size:10.5pt,gap:12pt) }
    let info=()
    if not blind {
      for (k,l) in (("funding","基金项目"),("author_bio","作者简介"),("contact_address","联系方式"),("corresponding_info","补充联系信息")) {
        if used(val(k)){info.push([#tag(l) #val(k)])}
      }
    }
    if info.len()>0 {
      context {
        let notes=block(width:100%,{
          line(length:40%,stroke:.5pt)
          for a in info { paragraph(a,size:9pt,gap:3pt) }
        })
        if measure(notes,width:162mm).height < 65mm{place(bottom,float:true,clearance:7pt,notes)}
        else{notes}
      }
    }
    set footnote.entry(separator:line(length:42%,stroke:.5pt),clearance:9pt,indent:0pt,gap:3pt)
    show footnote.entry:set text(font:zh-serif,size:9pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()>0{
        let n=ns.last()
        if ns.len()==1{numbering("一、",n)}
        else if ns.len()==2{[（#numbering("一",n)）]}
        else if ns.len()==3{[#n.]}
        else{[（#n）]}
      }
    })
    show heading:set text(font:zh-strong,size:12pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    show heading:set block(above:7pt,below:7pt,sticky:true)
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set text(font:zh-fangsong,size:14pt,weight:"regular")
    show heading.where(level:2):set block(inset:(left:2em))
    show heading.where(level:3):set block(inset:(left:2em))
    show heading.where(level:3):set text(font:zh-serif,weight:"regular")
    show heading.where(level:4):set block(inset:(left:2em))
    set figure(numbering:"1")
    show figure:set block(above:6pt,below:6pt)
    show figure.where(kind:image):set figure(supplement:[图])
    show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(font:zh-serif,size:10.5pt)
    show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
    show table.cell:set text(font:zh-serif,size:10.5pt)
    show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
    show: oni-figures.with(layout:p=>{
      p.words
      if p.kind==table{
        block(width:100%,sticky:true,below:5pt,align(center,p.captions))
        align(center,p.body)
      }else{
        align(center,p.body)
        align(center,p.captions)
      }
      if p.note!=none{block(width:100%,above:3pt,align(left,text(size:.85em,p.note)))}
      p.footnotes
    })
    set math.equation(numbering:"(1)",number-align:end)
    if used(slot("body")){slot("body")}
    if used(slot("appendix")){render-appendix(slot("appendix"))}
    if not blind and used(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
    if used(slot("bibliography")){
      paragraph(tag("参考文献"),sticky:true,size:12pt)
      set par(justify:false)
      render-bib(slot("bibliography"),size:10.5pt,leading:4pt,entry-spacing:4pt)
    }
    if used(val("title_en")) or used(slot("abstract-en")) or meta.keywords_en_list.len()>0{
      if used(val("title_en")){paragraph(val("title_en"),font:latin-serif,size:15pt,al:center,gap:10pt,sticky:true)}
      if authors.len()>0{
        paragraph(authors.map(a=>names(a,en:true)).join(", "),font:latin-serif,size:11pt,al:center)
        let org=addresses(en:true)
        if used(org){paragraph([(#org)],font:latin-serif,size:10.5pt,al:center,gap:8pt)}
      }
      if used(slot("abstract-en")){paragraph([#strong[\[Abstract\]] #slot("abstract-en")],font:latin-serif,size:10.5pt)}
      if meta.keywords_en_list.len()>0{paragraph([#strong[\[Key words\]] #meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
    }
  }
}
