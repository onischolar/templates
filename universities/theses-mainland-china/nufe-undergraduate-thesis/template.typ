#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.captions
      if p.note!=none{p.note}
      p.body
    }else{
      p.body
      p.captions
      if p.note!=none{p.note}
    }
    p.footnotes
  })
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name).filter(n=>n!="")}
  let title=g("title")
  let paper=(paper:"a4",margin:(top:25mm,bottom:25mm,left:30mm,right:20mm))
  set document(title:title,author:names)
  set text(font:zh-fangsong,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:16pt,spacing:16pt,justify:true)
  let centered(c,fs:16pt,face:zh-sans,bold:true)=block(width:100%,sticky:true,{
    set text(font:face,size:fs,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:calc.max(4pt,28pt - fs),spacing:0pt,justify:false)
    align(center,c)
  })
  let head=block(width:100%,{
    set text(font:zh-fangsong,size:10.5pt)
    set par(first-line-indent:0pt,spacing:0pt,leading:3pt)
    align(right,[南京财经大学本科毕业论文（设计）])
  })
  set page(..paper,header:head,numbering:"1",number-align:center+bottom)
  let numer(..n)={
    let a=n.pos()
    let k=a.last()
    if a.len()==1{[#numbering("一",k)、]}
    else if a.len()==2{[（#numbering("一",k)）]}
    else if a.len()==3{numbering("1.",k)}
    else if a.len()==4{numbering("(1)",k)}
    else if a.len()==5{numbering("①",k)}
    else{numbering("1.",k)}
  }
  set heading(numbering:numer)
  show heading: h=>{
    let fs=if h.level==1{14pt}else{12pt}
    set text(size:fs,font:if h.level==1{zh-sans}else{zh-fangsong},weight:if h.level==1{"bold"}else{"regular"})
    set par(first-line-indent:0pt,justify:false,leading:28pt - fs,spacing:28pt - fs)
    block(width:100%,above:28pt - fs,below:16pt,sticky:true,
      if h.level==1{align(center,h)}else{pad(left:24pt,h)})
  }
  let nodes(c)=if c.has("children"){c.children}else{(c,)}
  if nodes(slots.body).any(x=>x.func()==heading){
    centered([目　录])
    v(14pt)
    {
      set par(first-line-indent:0pt,leading:16pt,spacing:16pt,justify:false)
      outline(title:none,depth:3,indent:1em)
    }
    pagebreak(weak:true)
  }
  centered(title,fs:22pt)
  if names.len()>0{centered(names.join("、"),fs:12pt,face:zh-fangsong,bold:false)}
  if has("abstract") or has("abstract-en"){
    {
      set text(size:10.5pt)
      set par(first-line-indent:0pt,leading:17.5pt,spacing:17.5pt)
      if has("abstract"){
        {show heading:it=>[];heading([中文摘要、关键词],level:1,numbering:none,outlined:true,bookmarked:true)}
        [#strong[摘要：]#s("abstract")]
        if meta.keywords_list.len()>0{parbreak();[#strong[关键词：]#meta.keywords_list.join("；")]}
      }
      if has("abstract-en"){
        set text(font:latin-serif)
        if g("title_en")!=""{centered(g("title_en"),fs:16pt,face:latin-serif)}
        {show heading:it=>[];heading([英文摘要、关键词],level:1,numbering:none,outlined:true,bookmarked:true)}
        [#strong[Abstract: ]#s("abstract-en")]
        if meta.at("keywords_en_list",default:()).len()>0{
          parbreak()
          [#strong[Keywords: ]#meta.at("keywords_en_list",default:()).join("; ")]
        }
      }
    }
    pagebreak(weak:true)
  }
  set footnote(numbering:"①")
  show footnote.entry:set text(font:zh-fangsong,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set text(font:zh-fangsong,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  set table(align:left+top,inset:5pt)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)",supplement:[式])
  if nodes(slots.body).any(x=>x.func()==heading){
    {show heading:it=>[];heading([正文],numbering:none,outlined:true)}
  }
  counter(heading).update(0)
  slots.body
  if has("bib_manual") or has("bibliography"){
    pagebreak(weak:true)
    heading([参考文献],numbering:none)
    {
      set text(font:zh-fangsong,size:10.5pt)
      if slots.bib_entries.len()>0{
        if has("bib_manual"){s("bib_manual")}
        set text(size:10.5pt)
        oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:17.5pt,entry-spacing:17.5pt)
      }else if has("bibliography"){
        render-bib(s("bibliography"),size:10.5pt,leading:17.5pt,entry-spacing:17.5pt)
      }else if has("bib_manual"){s("bib_manual")}
    }
  }
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[附录 #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())})
    if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
    s("appendix")
  }
  if has("acknowledgements") and not meta.is_blind{
    heading([致谢],numbering:none)
    s("acknowledgements")
  }
}
