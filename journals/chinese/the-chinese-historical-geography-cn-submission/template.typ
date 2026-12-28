#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:)) = {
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
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（续）];v(4pt)})},repeat-caption:true)
  set footnote(numbering: page-footnotes("①"))
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:31.75mm,right:31.75mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4.3pt,spacing:4.3pt,justify:true)
  set footnote.entry(separator:line(length:37mm,stroke:.5pt),gap:3pt,clearance:8pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:it=>{show super:x=>x.body;it}
  let row(c,face:zh-serif,size:10.5pt,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:4.3pt,spacing:4.3pt,justify:pos==left)
      align(pos,c)
    })
  }
  row(meta.title,size:20pt,weight:"bold",pos:center,above:12pt,below:8pt,sticky:true)
  if has(m("subtitle")){row([——#m("subtitle")],size:15pt,weight:"bold",pos:center,sticky:true)}
  if has(s("abstract")){
    row([#text(font:zh-strong,weight:"bold")[【摘　要】]#s("abstract")],face:zh-kai,size:10pt)
  }
  if meta.keywords_list.len()>0{
    row([#text(font:zh-strong,weight:"bold")[【关键词】]#meta.keywords_list.join("；")],face:zh-kai,size:10pt)
  }
  let codes=()
  if has(m("clc")){codes.push([#strong[【中图分类号】]#m("clc")])}
  if has(m("document_code")){codes.push([#strong[【文献标志码】]#m("document_code")])}
  if codes.len()>0{row(codes.join(h(1em)),size:10pt,below:10pt)}
  set heading(numbering:(..v)=>{
    let n=v.pos()
    let patterns=("一、","（一）","1.","（1）","①")
    numbering(patterns.at(calc.min(n.len()-1,4)),n.last())
  })
  show heading.where(level:1):set text(font:zh-fangsong,size:14pt,weight:"regular")
  show heading.where(level:1):it=>block(width:100%,above:8pt,below:8pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    align(center,it)
  })
  show heading.where(level:2):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:2):it=>block(width:100%,above:6pt,below:6pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    pad(left:2em,it)
  })
  show heading.where(level:3):set text(font:zh-fangsong,size:10.5pt,weight:"regular")
  show heading.where(level:3):it=>block(width:100%,above:5pt,below:5pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    pad(left:2em,it)
  })
  show heading.where(level:4):it=>[#if it.numbering!=none{context counter(heading).display(it.numbering)}#it.body#h(.5em)]
  show heading.where(level:5):it=>[#if it.numbering!=none{context counter(heading).display(it.numbering)}#it.body#h(.5em)]
  show quote.where(block:true): q=>block(width:100%,{
    set text(font:zh-kai,size:10.5pt)
    set par(first-line-indent:(amount:2em,all:true))
    pad(left:2em,q.body)
  })
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:zh-strong,size:9pt,weight:"bold")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top},stroke:(x,y)=>(left:if x==0{none}else{.45pt},right:none,top:.45pt,bottom:.45pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  oni-run-in-headings(s("body"),levels:(4,5))
  if has(s("appendix")){render-appendix(s("appendix"))}
  if has(s("notes")){s("notes")}
  if has(s("bib_manual")){footnote(s("bib_manual"))}
  if has(m("title_en")){row(m("title_en"),face:latin-serif,size:14pt,weight:"bold",pos:center,sticky:true)}
  if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],face:latin-serif,size:11pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif,size:11pt)}
  if not meta.is_blind and (authors.len()>0 or has(m("funding")) or has(m("author_bio")) or has(m("contact")) or has(s("acknowledgements"))){
    pagebreak(weak:true)
    row(meta.title,size:16pt,weight:"bold",pos:center,sticky:true)
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has)).flatten().dedup()
    let names=authors.map(a=>{
      let ids=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).map(n=>str(units.position(x=>x==n)+1))
      [#a.name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
    })
    if names.len()>0{row([作者：#names.join("　")],size:13pt)}
    if units.len()>0{row([作者单位：#units.enumerate().map(((i,u))=>if units.len()>1{[#(i+1). #u]}else{u}).join("；")],face:zh-fangsong)}
    if has(m("funding")){row([基金项目：#m("funding")])}
    if has(m("author_bio")){row([作者简介：#m("author_bio")])}
    if has(m("contact")){row([联系方式：#m("contact")])}
    if has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
    let en=authors.map(a=>a.at("name_en",default:"")).filter(has)
    if en.len()>0{row([Authors: #en.join(", ")],face:latin-serif)}
    let english=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.at("name_en",default:"")).filter(has)).flatten().dedup()
    if english.len()>0{row([Institutions: #english.join("; ")],face:latin-serif)}
  }
}
