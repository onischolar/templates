#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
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
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%9B%BD%E9%99%85%E5%AE%89%E5%85%A8%E7%A0%94%E7%A9%B6/%E5%9B%BD%E9%99%85%E5%AE%89%E5%85%A8%E7%A0%94%E7%A9%B6.csl")
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  show:oni-figures.with(layout:parts=>{
    let captions=block(width:100%,sticky:parts.above,align(center,[#parts.words#parts.captions]))
    if parts.above{captions;parts.body}else{parts.body;captions}
    if parts.note!=none{block(width:100%,above:.35em,align(left,text(size:.85em,parts.note)))}
    parts.footnotes
  })
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let known=authors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(has).dedup()
  let mails=authors.map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:28mm,y:25mm),numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,bold:false,a:left,above:6pt,below:6pt,sticky:false)=if has(c){
    block(width:100%,sticky:sticky,above:above,below:below,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:a==left)
      align(a,c)
    })
  }
  let bracket-label(t)=text(font:zh-strong,weight:"bold",[【#t】])
  let circ(n)={
    if n<=20{str.from-unicode(0x245f+n)}
    else if n<=35{str.from-unicode(0x3251 + n - 21)}
    else if n<=50{str.from-unicode(0x32b1 + n - 36)}
    else{numbering("(1)",n)}
  }
  // The current official guide restarts the circled footnote counter on each page.
  show footnote.entry:set text(font:zh-serif,size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  row(meta.title,size:22pt,font:zh-strong,bold:true,a:center,above:10pt,below:11pt,sticky:true)
  if has(p("subtitle")){row([——#p("subtitle")],font:zh-kai,size:15pt,a:center,sticky:true)}
  if authors.len()>0{
    row(authors.map(a=>a.name).join("　"),font:zh-kai,size:14pt,a:center,above:12pt,below:12pt,sticky:true)
  }
  if has(s("abstract")){row([#bracket-label("内容摘要")#h(.5em)#s("abstract")],font:zh-kai)}
  if meta.keywords_list.len()>0{row([#bracket-label("关键词")#h(.5em)#meta.keywords_list.join("　")],font:zh-kai)}
  if not meta.is_blind{
    if has(p("author_bio")) or known.len()>0{
      row([#bracket-label("作者简介")#h(.5em)#if has(p("author_bio")){p("author_bio")}#if known.len()>0{
        if has(p("author_bio")){h(.5em)}
        authors.map(a=>{
          let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
          if units.len()>0{[#a.name，#units.join("；")]}
        }).filter(has).join("；")
      }],font:zh-kai)
    }
    if has(p("contact")) or mails.len()>0{
      row([#bracket-label("联系方式")#h(.5em)#if has(p("contact")){p("contact")}#if mails.len()>0{h(.5em);mails.join("；")}],font:zh-serif,size:11pt)
    }
    if has(p("funding")){row([#bracket-label("基金项目")#h(.5em)#p("funding")],size:11pt)}
  }
  if has(p("clc")) or has(p("document_code")){
    row([#if has(p("clc")){[#bracket-label("中图分类号")#h(.4em)#p("clc")]}#if has(p("document_code")){h(2em);[#bracket-label("文献标识码")#h(.4em)#p("document_code")]}],size:11pt,below:10pt)
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.first())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{n.map(str).join(".")}
  })
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:12pt,below:7pt,sticky:true)
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-serif,size:12pt)
  show heading.where(level:3):set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:it=>block(width:100%,sticky:true,[
    #if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}
    #it.body
  ])
  show heading.where(level:1):set align(center)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:9pt,below:9pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set figure.caption(separator:h(1em))
  // The journal's ordinary tables have fine horizontal and internal vertical rules.
  set table(stroke:(x,y)=>(top:.45pt,bottom:.45pt,left:if x>0{.45pt}else{none},right:none),align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  if has(s("body")){s("body")}
  if has(s("appendix")){render-appendix(s("appendix"))}
  if not meta.is_blind and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  if other-style and slots.at("bibliography", default: none) not in (none, [], [ ]) {
    parbreak()
    slots.at("bibliography", default: none)
  } else if not other-style and slots.at("bib_manual", default: none) not in (none, [], [ ]) {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
  if has(p("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    row(p("title_en"),size:15pt,font:latin-serif,bold:true,a:center,above:14pt)
    if authors.len()>0{
      row(authors.map(a=>a.at("name_en",default:"")).filter(has).join(", "),font:latin-serif,a:center)
    }
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
