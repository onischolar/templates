#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:))={
  let cont(page,last)={
    if page==0{return none}
    let fs=query(selector(figure.where(kind:table)).before(here()))
    if fs.len()==0{return [续表]}
    let f=fs.last()
    let i=counter(figure.where(kind:table)).at(f.location()).first()
    [续表 #numbering(f.numbering,i)]
  }
  show: oni-academic-defaults.with(continued:cont)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let lead=4pt
  let bychap=meta.at("chapter_figures",default:false)==true
  let sec(c,listed:true)=heading(c,level:1,numbering:none,outlined:listed)
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:if meta.is_blind{()}else{meta.authors.map(a=>a.name)})
  set page(paper:"a4",margin:(left:30mm,right:25mm,top:25mm,bottom:25mm),numbering:none)
  set text(font:zh-serif,size:10.5pt,lang:"zh",region:"CN",top-edge:1em,bottom-edge:0pt,fill:black)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:(..a)=>{
    let z=a.pos()
    if z.len()==1{numbering("1.",z.first())}else if z.len()<=3{numbering("1.1",..z)}else if z.len()==4{numbering("（1）",z.last())}else if z.len()==5{numbering("A",z.last())}else{numbering("a",z.last())}
  })
  show heading:set text(font:zh-serif,size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:5pt,sticky:true)
  show heading.where(level:1):set text(font:zh-sans,size:16pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:14pt,below:14pt,sticky:true)
  show heading.where(level:2):set text(font:zh-sans,size:14pt,weight:"regular")
  show heading.where(level:2):set par(first-line-indent:(amount:2em,all:true))
  show heading.where(level:3):set par(first-line-indent:(amount:2em,all:true))
  show heading.where(level:4):set par(first-line-indent:(amount:2em,all:true))
  show heading.where(level:5):set par(first-line-indent:(amount:2em,all:true))
  show heading.where(level:6):set par(first-line-indent:(amount:2em,all:true))
  set figure(gap:5pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:page-footnotes("1"))
  show footnote.entry:set text(size:9pt)
  show link:set text(fill:black)
  let abstract(en:false)={
    let title=if en{meta.at("title_en",default:"")}else{meta.title}
    let key=if en{meta.keywords_en_list}else{meta.keywords_list}
    if has(title){
      block(width:100%,above:14pt,below:14pt,align(center,text(font:if en{latin-serif}else{zh-sans},size:16pt,weight:"bold",if en{upper(title)}else{title})))
    }
    block(width:100%,below:14pt,align(center,text(font:if en{latin-serif}else{zh-sans},size:14pt,weight:"bold",if en{[ABSTRACT]}else{[摘要]})))
    if en{
      set text(font:latin-serif,lang:"en")
      s("abstract-en")
    }else{s("abstract")}
    if key.len()>0{
      v(10.5pt)
      block({set par(first-line-indent:0pt,justify:false);text(font:if en{latin-serif}else{zh-sans},size:12pt,weight:"bold",if en{[Keywords: ]}else{[关键词：]});key.join(if en{", "}else{"，"})})
    }
    next()
  }
  if has(s("abstract")){abstract()}
  if has(s("abstract-en")){abstract(en:true)}
  if has(s("body")){
    sec([目录],listed:false)
    {
      show outline.entry:set text(font:zh-serif,size:10.5pt)
      show outline.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      outline(title:none,depth:3,indent:1em)
    }
    next()
  }
  set page(numbering:"1",number-align:bottom+center,footer:auto)
  counter(page).update(1)
  counter(heading).update(0)
  let fig-num(n)=numbering("1-1",counter(heading).get().first(),n)
  if bychap{
    set figure(numbering:fig-num)
    set math.equation(numbering:n=>[(#fig-num(n))])
    show heading.where(level:1):it=>{
      if it.numbering!=none{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      it
    }
    s("body")
  }else{
    set figure(numbering:"1")
    set math.equation(numbering:"(1)")
    s("body")
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    next()
    sec([参考文献])
    if has(s("bibliography")){
      render-bib(s("bibliography"),size:10.5pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)
    }else{s("bib_manual")}
  }
  if has(s("appendix")){
    next()
    counter(heading).update(0)
    set heading(numbering:(..a)=>if a.pos().len()==1{[附录 #numbering("A",a.pos().first()) ]}else{numbering("A.1",..a.pos())})
    let raw=s("appendix")
    let rr=if raw.has("children"){raw.children}else{(raw,)}
    if bychap{
      set figure(numbering:n=>numbering("A-1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A-1",counter(heading).get().first(),n))])
      show heading.where(level:1):it=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }
      if not rr.any(x=>x.func()==heading and x.depth==1){heading(level:1,[附录]);raw}else{raw}
    }else{
      if not rr.any(x=>x.func()==heading and x.depth==1){heading(level:1,[附录]);raw}else{raw}
    }
  }
  if has(s("acknowledgements")) and not meta.is_blind{
    next()
    sec([谢辞])
    s("acknowledgements")
  }
}
