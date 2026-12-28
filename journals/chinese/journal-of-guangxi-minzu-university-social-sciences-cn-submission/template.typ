#import "/__oni__/prelude.typ": *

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
  let filled(x) = x not in (none, "", [], [ ])
  let value(k) = meta.at(k, default: "")
  let part(k) = slots.at(k, default: none)
  let authors = if meta.is_blind { () } else { meta.authors }
  set document(title: meta.title, author: authors.map(a => a.name))
  let short-title = if filled(value("running_title")) { value("running_title") } else { meta.title }
  set page(
    paper: "a4", margin: (x: 18mm, top: 29mm, bottom: 22mm),
    numbering: "1", number-align: bottom + right,
    header: context {
      if counter(page).get().first() > 1 {
        set text(font: zh-kai, size: 9pt)
        set par(first-line-indent: 0pt, leading: 3pt)
        let byline = if authors.len() > 0 { authors.map(a => a.name).join("，") } else { [] }
        align(right, [#if filled(byline) { [#byline／] }#short-title])
        line(length: 100%, stroke: 0.4pt)
      }
    },
  )
  set text(font: zh-serif, size: 10.5pt, lang: "zh", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 2em, all: true), leading: 6.5pt, spacing: 6.5pt, justify: true)
  set footnote.entry(indent:0pt,gap:3pt,clearance:9pt,separator:line(length:20%,stroke:.4pt))
  show footnote.entry: set text(font:zh-fangsong,size:9pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)

  let paragraph(c,size:10.5pt,font:zh-serif,weight:"regular",direction:left,gap:5pt,keep:false,inset:0pt) = block(width:100%,below:gap,sticky:keep,inset:(x:inset),{
    set text(size:size,font:font,weight:weight)
    set par(first-line-indent:0pt,leading:6.5pt,spacing:4pt,justify:direction==left)
    align(direction,c)
  })
  let units = authors.map(a => a.at("affiliation_list",default:())).flatten()
  let affiliation(en:false) = units.map(u=>if en{u.at("name_en",default:"")}else{u.name}).filter(filled).dedup().join(if en{"; "}else{"；"})
  let names(en:false) = authors.map(a=>{
    let e = a.at("name_en",default:"")
    if en and filled(e){e}else{a.name}
  }).join(if en{", "}else{"，"})
  paragraph(meta.title,size:18pt,font:zh-strong,direction:center,gap:14pt,keep:true)
  if filled(value("subtitle")){
    paragraph([——#value("subtitle")],size:14pt,font:zh-fangsong,direction:center,gap:7pt,keep:true)
  }
  if authors.len()>0{
    paragraph([□#names()],size:11pt,font:zh-kai,direction:center,gap:14pt,keep:true)
  }
  if filled(part("abstract")){
    paragraph([［摘　要］#part("abstract")],font:zh-kai,inset:6mm,keep:meta.keywords_list.len()>0)
  }
  if meta.keywords_list.len()>0{
    paragraph([［关键词］#meta.keywords_list.join("；")],font:zh-kai,inset:6mm)
  }
  if authors.len()>0{
    let bio=value("author_bio")
    let ins=affiliation()
    if filled(bio) or filled(ins){
      paragraph([［作者简介］#if filled(bio){bio}#if filled(bio) and filled(ins){[；]}#ins],font:zh-kai,inset:6mm)
    }
  }
  let codes=()
  for (k,l) in (("clc","中图分类号"),("document_code","文献标识码"),("article_number","文章编号")){
    if filled(value(k)){codes.push([［#l］#value(k)])}
  }
  if codes.len()>0{paragraph(codes.join(h(1.2em)),font:zh-kai,inset:6mm,gap:10pt)}
  if not meta.is_blind{
    let info=()
    for (k,l) in (("funding","基金项目"),("corresponding_info","通信作者"),("contact_address","联系信息")){
      if filled(value(k)){info.push([#l：#value(k)])}
    }
    if info.len()>0{
      let block-info=block(width:100%,{
        set text(font:zh-fangsong,size:9pt)
        set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
        line(length:20%,stroke:.4pt)
        for p in info{p;parbreak()}
      })
      context{if measure(block-info,width:174mm).height < 55mm{place(bottom,float:true,clearance:8pt,block-info)}else{block-info}}
    }
  }

  set heading(numbering:(..nums)=>{
    let a=nums.pos()
    if a.len()==1{numbering("一、",a.last())}
    else if a.len()==2{[（#numbering("一",a.last())）]}
    else if a.len()==3{numbering("1.",a.last())}
    else{[（#a.last()）]}
  })
  show heading: set text(font:zh-strong,size:10.5pt,weight:"regular")
  show heading: set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt,justify:false)
  show heading: set block(above:7pt,below:6pt,sticky:true)
  show heading.where(level:1): set text(size:12pt)
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set align(left)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show table.cell:set text(font:zh-serif,size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:false)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,sticky:true,below:6pt,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:3pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if filled(part("body")){part("body")}
  if filled(part("appendix")){render-appendix(part("appendix"))}
  if not meta.is_blind and filled(part("acknowledgements")){heading(numbering:none)[致谢];part("acknowledgements")}
  if filled(part("bib_manual")){heading(numbering:none)[补充文献];part("bib_manual")}

  if filled(value("title_en")) or filled(part("abstract-en")) or meta.keywords_en_list.len()>0{
    if filled(value("title_en")){paragraph(value("title_en"),size:15pt,font:latin-serif,weight:"bold",direction:center,gap:7pt,keep:true)}
    if filled(value("subtitle_en")){paragraph([—#value("subtitle_en")],size:12pt,font:latin-serif,direction:center,keep:true)}
    if authors.len()>0{
      paragraph(names(en:true),size:12pt,font:latin-serif,direction:center,keep:true)
      if filled(affiliation(en:true)){paragraph(emph([( #affiliation(en:true) )]),font:latin-serif,direction:center)}
    }
    if filled(part("abstract-en")){paragraph([#strong[Abstract: ]#part("abstract-en")],font:latin-serif,keep:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{paragraph([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
