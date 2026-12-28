#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

// A bare appendix still needs a semantic title. Its visible label is already the numbering.
#let oni-bare-app-cn = [附录#metadata("oni-bare-appendix")]
#let oni-bare-app-en = [Appendix#metadata("oni-bare-appendix")]
#let oni-is-bare-app(body) = body == oni-bare-app-cn or body == oni-bare-app-en
#let oni-app-visible(body) = if oni-is-bare-app(body) { [] } else { body }
#let oni-app-outline(it) = if it.element.func() == heading and oni-is-bare-app(it.element.body) {
  show link: set text(fill: black)
  link(it.element.location(), it.indented(it.prefix(), [#text(" ")#box(width:1fr,it.fill) #text("\u{2060}")#it.page()]))
} else { it }
#let oni-app-label(it, gap: 0pt) = { context numbering(it.numbering, ..counter(heading).at(it.location())); if gap > 0pt { v(gap) } }
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let blind=meta.is_blind
  let lead=6pt
  let next()=pagebreak(weak:true)
  let centerline(c)=block(width:100%,above:0pt,below:0pt,align(center,c))
  let section(c,listed:true)=heading(level:1,numbering:none,outlined:listed,c)
  let head=block(width:100%,above:0pt,below:0pt,{
    if not blind{centerline(text(font:zh-serif,size:10.5pt)[国防科技大学本科毕业论文])}
    v(1pt)
    line(length:100%,stroke:.75pt)
    v(1pt)
    line(length:100%,stroke:.75pt)
  })
  let foot(fmt)=context block(width:100%,above:0pt,below:0pt,{
    line(length:100%,stroke:.5pt)
    v(3pt)
    centerline(text(font:zh-serif,size:10.5pt,[第 #numbering(fmt,counter(page).get().first()) 页]))
  })
  set document(title:meta.title,author:if blind{()}else{meta.authors.map(a=>a.name)})
  set page(paper:"a4",margin:(left:30mm,right:30mm,top:31mm,bottom:31mm),header:head,header-ascent:6mm,footer-descent:6mm,numbering:"I",footer:foot("I"))
  set text(font:zh-serif,size:12pt,lang:"zh",region:"CN",top-edge:1em,bottom-edge:0pt,fill:black)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  show heading:set text(font:zh-sans,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:10pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:16pt,below:16pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:2):set block(above:14pt,below:12pt)
  show heading.where(level:3):set text(size:12pt)
  show heading.where(level:4):set text(size:12pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set figure.caption(separator:h(1em))
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show link:set text(fill:black)
  if has(s("body")) or has(s("appendix")){
    section([目 录],listed:false)
    {
      show outline.entry:set text(size:12pt)
      show outline.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      show outline.entry.where(level:1):set block(above:5pt,below:0pt)
      show outline.entry: oni-app-outline
    outline(title:none,depth:3,indent:2em)
    }
    next()
  }
  set page(numbering:"i",footer:foot("i"))
  counter(page).update(1)
  let abs(en:false)={
    section(if en{[ABSTRACT]}else{[摘 要]})
    if en{
      set text(font:latin-serif,lang:"en")
      s("abstract-en")
    }else{s("abstract")}
    let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
    if kw.len()>0{
      v(2em)
      block({
        set par(first-line-indent:0pt,justify:false)
        text(font:if en{latin-serif}else{zh-sans},weight:"bold",if en{[KEY WORDS: ]}else{[关键词：]})
        kw.join(if en{", "}else{"；"})
      })
    }
  }
  if has(s("abstract")){abs();next()}
  if has(s("abstract-en")){abs(en:true);next()}
  set page(numbering:"1",footer:foot("1"))
  counter(page).update(1)
  counter(heading).update(0)
  let chapter-number(..a)=if a.pos().len()==1{[第 #a.pos().first() 章]}else{numbering("1.1",..a.pos())}
  let appendix-number(..a)=if a.pos().len()==1{[附录 #numbering("A",a.pos().first())]}else{numbering("A.1",..a.pos())}
  let chapter-body(c,app:false)={
    set heading(numbering:if app{appendix-number}else{chapter-number})
    let n(p)=if app{[#numbering("A",counter(heading).get().first())-#p]}else{[#counter(heading).get().first()-#p]}
    set math.equation(numbering:p=>[公式（#n(p)）],supplement:[])
    show figure.where(kind:image):set figure(numbering:n,supplement:[图])
    show figure.where(kind:table):set figure(numbering:n,supplement:[表])
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      if app and oni-is-bare-app(it.body) { oni-app-label(it, gap: 10pt) } else { it }
    }
    c
  }
  chapter-body(s("body"))
  if not blind and has(s("acknowledgements")){
    next()
    section([致谢])
    s("acknowledgements")
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    section([参考文献])
    if has(s("bibliography")){
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:2em)
    }else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    let a=s("appendix")
    let children=if a.has("children"){a.children}else{(a,)}
    if children.any(x=>x.func()==heading and x.depth==1){chapter-body(a,app:true)}
    else{chapter-body([#heading(level:1,oni-bare-app-cn) #a],app:true)}
  }
  if not has(s("body")) and not has(s("abstract")) and not has(s("abstract-en")) and not has(s("appendix")) and not has(s("bibliography")) and not has(s("bib_manual")) and not has(s("acknowledgements")){
    centerline(text(font:zh-sans,size:16pt,meta.title))
  }
}
