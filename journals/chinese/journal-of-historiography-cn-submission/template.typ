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
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let valid(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named {meta.authors} else {()}
  // The manuscript itself must not show identifying information, even in the named export.
  set document(title:meta.title,author:())
  set page(paper:"a4",margin:(x:77.5pt,top:85pt,bottom:75pt),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  let row(c,font:zh-serif,size:10.5pt,weight:"regular",where:left,pitch:15.5pt,after:5pt,sticky:false)=block(width:100%,above:0pt,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:where==left)
    align(where,c)
  })
  // Reset footnote signs on each page, preserving native footnote anchors and entry rendering.
  set footnote.entry(separator:line(length:38%,stroke:.45pt),indent:0pt,clearance:9pt,gap:3pt)
  show footnote.entry:set text(font:zh-serif,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt,justify:true)
  row(meta.title,size:20pt,where:center,pitch:27pt,after:18pt,sticky:valid(s("abstract")))
  block(inset:(left:2em,right:2em),{
    if valid(s("abstract")) {row([#text(font:zh-strong)[［摘　要］]#s("abstract")],font:zh-kai,pitch:15.5pt)}
    if meta.keywords_list.len()>0 {row([#text(font:zh-strong)[［关键词］]#meta.keywords_list.join(h(1em))],font:zh-kai,pitch:15.5pt)}
    let codes=()
    for (k,label) in (("clc","中图分类号"),("document_code","文献标识码"),("article_number","文章编号")) {
      if valid(m(k)) {codes.push([#text(font:zh-strong)[［#label］]#m(k)])}
    }
    if codes.len()>0 {row(codes.join(h(.5em)),font:zh-kai,pitch:15.5pt,after:12pt)}
  })
  set heading(numbering:(..nums)=>{
    let a=nums.pos()
    if a.len()==1 {numbering("一、",a.last())}
    else if a.len()==2 {numbering("（一）",a.last())}
    else if a.len()==3 {numbering("1.",a.last())}
    else {numbering("(1)",a.last())}
  })
  show heading:set text(font:zh-serif,size:12pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:10.5pt,weight:"bold")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10.5pt)
  show heading:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  set figure.caption(separator:[: ])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  // The actual journal's table uses complete grid lines rather than a default three-line layout.
  show table:set table(stroke:.4pt)
  show table.cell:set text(font:zh-serif,size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  show: oni-caption-en-above
  s("body")
  if valid(s("appendix")) {render-appendix(s("appendix"))}
  // The official journal uses source footnotes, with no generated terminal bibliography.
  // A separately supplied manual list is preserved if an author intentionally entered one.
  if valid(s("bib_manual")) {
    heading(numbering:none)[参考文献]
    render-bib(s("bib_manual"),size:9pt,leading:4pt)
  }
  if valid(m("title_en")) {row(m("title_en"),font:latin-serif,size:12pt,weight:"bold",where:center,pitch:18pt,after:10pt,sticky:true)}
  if valid(s("abstract-en")) {row([#strong[［Abstract］]#s("abstract-en")],font:latin-serif,pitch:15.5pt)}
  if meta.keywords_en_list.len()>0 {row([#strong[［Key words］]#meta.keywords_en_list.join(h(1em))],font:latin-serif,pitch:15.5pt)}
  if named and (au.len()>0 or valid(m("author_bio")) or valid(m("contact")) or valid(m("identity_number")) or valid(m("funding")) or valid(s("acknowledgements")) or valid(s("biography"))) {
    pagebreak(weak:true)
    set page(header:none,footer:none)
    row([作者信息（另纸）],font:zh-strong,size:18pt,where:center,pitch:27pt,after:16pt)
    row([题名：#meta.title],size:12pt,pitch:18pt)
    for (i,a) in au.enumerate(){
      let en=a.at("name_en",default:"")
      let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(valid).dedup()
      row([作者 #(i+1)：#a.name#if valid(en) {[（#en）]}],size:12pt,pitch:18pt,sticky:units.len()>0)
      if units.len()>0 {row([工作单位：#units.join("；")],size:12pt,pitch:18pt)}
    }
    for (k,label) in (("author_bio","作者简介"),("identity_number","身份证号码"),("contact","联系方式"),("funding","基金项目"),("received_date","收稿日期")){
      if valid(m(k)) {row([#label：#m(k)],size:12pt,pitch:18pt)}
    }
    if valid(s("biography")) {row([作者履历：#s("biography")],size:12pt,pitch:18pt)}
    if valid(s("acknowledgements")) {row([致谢：#s("acknowledgements")],size:12pt,pitch:18pt)}
  }
}
