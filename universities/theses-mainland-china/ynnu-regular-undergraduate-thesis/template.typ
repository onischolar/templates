#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    if p.above{
      block(sticky:true,p.captions)
      v(4pt)
      p.body
    }else{
      p.body
      p.captions
    }
    if p.note!=none{p.note}
    p.footnotes
  })
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let science=g("discipline")!="humanities"
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let paper=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:31.7mm,right:31.7mm))
  set document(title:g("title"),author:names)
  set page(..paper,header:none,footer:none,numbering:none)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  let centered(c,fs:15pt,font:zh-serif,bold:true,below:0pt)=block(width:100%,sticky:true,below:below,{
    set text(font:font,size:fs,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:fs/4,spacing:0pt,justify:false)
    align(center,c)
  })
  let numer(..n)={
    let a=n.pos()
    let i=a.last()
    if science{numbering("1.1",..a)}
    else if a.len()==1{[#numbering("一",i)、]}
    else if a.len()==2{[（#numbering("一",i)）]}
    else if a.len()==3{numbering("1.",i)}
    else if a.len()==4{numbering("(1)",i)}
    else if a.len()==5{numbering("①",i)}
    else{numbering("a.",i)}
  }
  set heading(numbering:numer)
  show heading:it=>{
    set text(font:zh-serif,size:12pt,weight:"bold")
    set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
    block(width:100%,above:6pt,below:3pt,sticky:true,
      if science{it}else{pad(left:24pt,it)})
  }
  let nodes(c)=if c.has("children"){c.children}else{(c,)}
  if nodes(slots.body).any(x=>x.func()==heading){
    centered([目　录],below:12pt)
    {
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      outline(title:none,depth:3,indent:1em)
    }
    pagebreak(weak:true)
  }
  if has("abstract"){
    centered(g("title"))
    if g("subtitle")!=""{centered([——#g("subtitle")],fs:12pt)}
    v(15pt)
    {
      set par(first-line-indent:(amount:2em,all:true),leading:2pt,spacing:2pt,justify:true)
      [#strong[摘要：]#s("abstract")]
      if meta.keywords_list.len()>0{parbreak();[#strong[关键词：]#meta.keywords_list.join("；")]}
    }
  }
  if has("abstract") and nodes(slots.body).len()>0{pagebreak(weak:true)}
  counter(page).update(1)
  set page(..paper,footer:context align(center,text(font:latin-serif,size:10.5pt,counter(page).display("1"))),numbering:none)
  if not has("abstract"){
    centered(g("title"),below:12pt)
    if g("subtitle")!=""{centered([——#g("subtitle")],fs:12pt)}
  }
  set figure(numbering:"1",gap:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption:set text(font:zh-kai,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.where(kind:table):it=>{
    show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
    it
  }
  set table(align:left+top,inset:5pt)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",supplement:[式])
  set footnote(numbering:"①")
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  slots.body
  if has("acknowledgements") and not meta.is_blind{
    heading([致谢],numbering:none)
    s("acknowledgements")
  }
  if has("bibliography") or has("bib_manual"){
    heading([参考文献],numbering:none)
    if slots.bib_entries.len()>0{
      if has("bib_manual"){s("bib_manual")}
      set text(size:10.5pt)
      oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:4pt,entry-spacing:4pt)
    }else if has("bibliography"){
      render-bib(s("bibliography"),size:10.5pt,leading:4pt,entry-spacing:4pt)
    }else if has("bib_manual"){s("bib_manual")}
  }
  if has("abstract-en") or g("title_en")!=""{
    v(15pt)
    if g("title_en")!=""{centered(g("title_en"),fs:12pt,font:latin-serif)}
    if has("abstract-en"){
      set text(font:latin-serif,lang:"en")
      set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt)
      [#strong[Abstract: ]#s("abstract-en")]
      if meta.keywords_en_list.len()>0{parbreak();[#strong[Keywords: ]#meta.keywords_en_list.join("; ")]}
    }
  }
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[附录 #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())})
    if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
    s("appendix")
  }
}
