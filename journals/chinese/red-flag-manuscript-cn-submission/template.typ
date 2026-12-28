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
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（续）];v(4pt)})},repeat-caption:true)
  show: oni-figures
  let m(k) = meta.at(k,default:"")
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none,"",[])
  let signed = not meta.is_blind
  let authors = if signed {meta.authors} else {()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:26mm,right:26mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),clearance:8pt,gap:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let line-block(body,size:12pt,pos:left,face:zh-serif,weight:"regular",above:6pt,below:6pt,sticky:false) = if has(body) {
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,body)
    })
  }
  if has(m("column")) {line-block(m("column"),size:11pt,face:zh-strong,sticky:true)}
  line-block(meta.title,size:22pt,pos:center,face:zh-serif,weight:"bold",below:10pt,sticky:true)
  if has(m("subtitle")) {line-block(m("subtitle"),size:15pt,pos:center,weight:"bold",sticky:true)}
  if authors.len()>0 {line-block(authors.map(a=>a.name).join("　"),size:14pt,pos:center,face:zh-kai,below:12pt,sticky:true)}
  if has(s("abstract")) {line-block([#text(weight:"bold",font:zh-strong)[摘要：]#s("abstract")],size:11pt)}
  if meta.keywords_list.len()>0 {
    line-block([#text(weight:"bold",font:zh-strong)[关键词：]#meta.keywords_list.join("；")],size:11pt)
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1 {numbering("一、",n.first())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("(1)",n.last())}
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:8pt,below:8pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top {v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if has(s("appendix")) {
    render-appendix(s("appendix"))
  }
  if has(s("notes")) {s("notes")}
  if signed {
    if has(m("author_bio")) {line-block([（作者系#m("author_bio")）],size:11pt,face:zh-kai,pos:right)}
    else {
      let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name).filter(has)).flatten().dedup()
      if units.len()>0 {line-block([（作者单位：#units.join("；")）],size:11pt,face:zh-kai,pos:right)}
    }
    if has(m("funding")) {line-block([基金项目：#m("funding")],size:10.5pt)}
    if has(m("contact")) {line-block([联系方式：#m("contact")],size:10.5pt)}
    if has(s("acknowledgements")) {line-block([致谢：#s("acknowledgements")],size:10.5pt)}
  }
  if has(m("title_en")) or has(s("abstract-en")) {
    line-block(m("title_en"),size:14pt,face:latin-serif,weight:"bold",pos:center)
    if authors.len()>0 {
      let names=authors.map(a=>a.at("name_en",default:"")).filter(has)
      if names.len()>0 {line-block(names.join(", "),size:11pt,face:latin-serif,pos:center)}
    }
    if has(s("abstract-en")) {line-block([#text(weight:"bold")[Abstract: ]#s("abstract-en")],face:latin-serif,size:11pt)}
    if meta.at("keywords_en_list",default:()).len()>0 {
      line-block([#text(weight:"bold")[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif,size:11pt)
    }
  }
  let manual=s("bib_manual")
  if has(manual) or has(s("bibliography")) {
    heading(numbering:none)[参考文献]
    render-bib(s("bibliography"),leading:5pt,entry-spacing:5pt)
  }
}
