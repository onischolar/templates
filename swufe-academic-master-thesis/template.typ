// Printed artwork: OopsYao/swufethesis (LPPL 1.3c), from official university design.
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let sheet=(paper:"a4",margin:(left:34.5mm,right:34.5mm,top:39mm,bottom:34mm))
  let blank(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let br()=pagebreak(weak:true)
  let recto()=pagebreak(to:"odd",weak:true)
  let g(k)=meta.at(k,default:"")
  let b=meta.is_blind
  let p(k)=if b{""}else{g(k)}
  let names=if b{()}else{meta.authors.map(a=>a.name)}
  let root(it)=it.func()==heading and it.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let is-there(k)=k in slots and slots.at(k)!=[]
  let cent(c,n:18pt,ft:zh-serif,w:"bold")=align(center,{
    set par(first-line-indent:0pt,leading:n / 2,justify:false,spacing:0pt)
    text([#c],font:ft,size:n,weight:w)
  })
  let line(x,ft:zh-sans,n:15pt)=block(width:100%,inset:(x:3pt,bottom:3pt),stroke:(bottom:.55pt),cent(x,n:n,ft:ft,w:"regular"))
  let fields(data,ft:zh-sans,n:15pt)=align(center,block(width:96%,grid(columns:(if n==18pt{119pt}else{96pt},1fr),align:left+top,row-gutter:11pt,
    ..data.map(((k,v))=>(text(k,font:ft,size:n),line(v,ft:ft,n:n))).flatten())))
  let hno(..q)={
    let a=q.pos();let k=a.len();let j=a.last()
    if k==1{[#j．#h(.4em)]}else if k<=3{[#numbering("1.1",..a)#h(.5em)]}
    else if k==4{[（#j）#h(.5em)]}else{[(#j)#h(.5em)]}
  }
  let sect(t,listed:true,ft:zh-serif)={
    show heading:it=>block(width:100%,sticky:true,below:18pt,cent(it.body,n:22pt,ft:ft))
    heading(t,numbering:none,outlined:listed)
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:9.16pt,justify:true,spacing:9.16pt)
  blank({
    align(left,image("wordmark.png",height:19mm))
    v(15mm);align(center,image("master-title.png",width:107.3mm))
    v(1fr);cent(meta.title,n:22pt)
    if g("title_en")!=""{v(12pt);cent(g("title_en"),n:14pt,ft:latin-serif)}
    v(1fr)
    fields((([学位申请人：],names.join("、")),([指 导 教 师：],p("supervisor")),
      ([学 科 专 业：],g("discipline")),([学 位 类 别：],g("degree"))),ft:zh-serif,n:18pt)
    v(15mm)
  })
  recto()
  blank({
    let code(t,v)=grid(columns:(45pt,1fr),align:left+horizon,t,line(v,n:12pt))
    grid(columns:(1fr,1fr),column-gutter:36pt,row-gutter:10pt,
      code([分类号],g("clc")),code([密级],g("confidentiality")),code([U.D.C],g("udc")),[])
    v(1fr);cent(meta.title,n:18pt)
    if g("title_en")!=""{v(12pt);cent(g("title_en"),n:12pt,ft:latin-serif)}
    v(1fr)
    fields((([学位申请人：],names.join("、")),([学　　　号：],p("student_id")),([学 科 专 业：],g("discipline")),
      ([研 究 方 向：],g("field")),([指 导 教 师：],p("supervisor")),([定 稿 时 间：],g("date"))))
    v(16mm)
  })
  if not b{
    recto()
    if g("signed_declaration")!=""{oni-embed-pdf-pages(g("signed_declaration"),pages:(1,))}
    else{blank({
      cent([西南财经大学学位论文原创性及知识产权声明],n:18pt);v(22pt)
      set text(font:zh-fangsong,size:16pt,weight:"bold")
      set par(leading:9pt,spacing:12pt)
      par([本人郑重声明：所呈交的学位论文，是本人在导师的指导下独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明，因本学位论文引起的法律结果完全由本人承担。])
      par([本人同意在校攻读学位期间论文工作的知识产权单位属西南财经大学。本人完全了解西南财经大学有关保留、使用学位论文的规定，即学校有权保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权西南财经大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或其他复制手段保存和汇编论文。])
      v(10pt);set text(size:12pt,weight:"regular")
      [本学位论文属于#linebreak()1、□保密，在　　　年解密后适用本授权书。#linebreak()2、□不保密]
      par([特此声明。]);v(12pt)
      align(right,[学位申请人：　　　　　　　　#linebreak()　　　年　　　　月　　　　日])
    })}
  }
  let numbered-head(context-here)={
    let odd=calc.odd(context-here.page())
    let latest=query(heading.where(level:1)).filter(it=>it.location().page()<=context-here.page()).rev().at(0,default:none)
    let caption=if odd{
      if latest==none{[]}else{
        if latest.numbering!=none{numbering(latest.numbering,..counter(heading).at(latest.location()))}
        latest.body
      }
    }else{meta.title}
    block(width:100%,stroke:(bottom:if caption==[]{none}else{1pt}),inset:(bottom:3pt),align(if odd{right}else{left},
      text(caption,font:zh-serif,size:9pt)))
  }
  let marker(loc,tag)=query(tag).at(0,default:none)
  let covered(loc)={
    let m=marker(loc,<swufe-grad-front>)
    m!=none and loc.page()>=m.location().page()
  }
  let front-end(loc)={
    let m=marker(loc,<swufe-grad-front-end>)
    m!=none and loc.page()<=m.location().page()
  }
  let floc()=context if covered(here()) and front-end(here()){numbered-head(here())}
  let fol(loc,form)=align(if calc.odd(loc.page()){right}else{left},text(counter(page).display(form),font:zh-serif,size:9pt))
  let has-front=is-there("abstract") or is-there("abstract-en") or nodes(slots.body).any(root)
  set page(..sheet,header:floc(),header-ascent:11mm,footer:context if covered(here()) and front-end(here()){fol(here(),"I")},footer-descent:9mm,numbering:none)
  if has-front{
    recto()
    counter(page).update(1)
    [ #metadata(none)<swufe-grad-front> ]
    if is-there("abstract"){
      sect([内容摘要],listed:false);slots.abstract
      if meta.keywords_list.len()>0{v(12pt);[#strong[关键词：]#meta.keywords_list.join("；")]}
    }
    if is-there("abstract-en"){
      br()
      {set text(font:latin-serif)
      sect([Abstract],listed:false,ft:latin-serif);slots.at("abstract-en")
      if meta.keywords_en_list.len()>0{v(12pt);[#strong[Keywords: ]#meta.keywords_en_list.join("; ")]}}
    }
    if nodes(slots.body).any(root){
      br();sect([目录],listed:false)
      show outline.entry:it=>block({
        set par(first-line-indent:0pt,justify:false)
        link(it.element.location(),it.indented(it.prefix(),[
          #it.body()#h(.4em)#box(width:1fr,it.fill)#h(.4em)#context counter(page).at(it.element.location()).first()
        ]))
      })
      outline(title:none,indent:1em)
    }
    [ #metadata(none)<swufe-grad-front-end> ]
  }
  recto()
  set page(..sheet,header:context numbered-head(here()),header-ascent:11mm,footer:context fol(here(),"1"),footer-descent:9mm,numbering:none)
  counter(page).update(1)
  set heading(numbering:hno)
  show heading:it=>{
    let k=it.level
    set text(font:if k==1{zh-serif}else{zh-sans},size:if k==1{22pt}else if k==2{15pt}else{12pt},weight:if k==1{"bold"}else{"regular"})
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    align(left,block(sticky:true,above:18pt,below:15pt,it))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.55em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-sans,size:10.5pt)
  show figure.caption.where(kind:table):set text(weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  set table(align:center+horizon,stroke:none,inset:(x:4pt,y:4pt))
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,spacing:0pt,leading:2pt)
  let table-parts(c)={
    let title=[];let note=none
    for x in nodes(c){
      if note!=none{note+=x}else if x.func()==text and x.text.contains("｜注："){
        let parts=x.text.split("｜注：")
        title+=text(parts.first());note=[注：#text(parts.slice(1).join("｜注："))]
      }else{title+=x}
    }
    (title,note)
  }
  show figure.where(kind:table):f=>{
    let body-table=nodes(f.body).find(x=>x.func()==table)
    let native=body-table!=none and not body-table.children.any(c=>c.func()==table.hline)
    show figure.caption.where(kind:table):it=>if not native{it}
    let note=if f.caption==none{none}else{table-parts(f.caption.body).last()}
    show table:it=>{
      if not native{return it}
      let hdr=it.children.at(0,default:none)
      if hdr!=none and hdr.func()==table.header and not it.children.any(x=>x.func()==table.hline){
        let n=hdr.children.len()
        let split=if f.caption==none{([],none)}else{table-parts(f.caption.body)}
        let title=if f.caption==none{()}else{(table.cell(colspan:n,inset:(top:4pt,bottom:5pt),context
          text([表#numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))#h(.55em)#split.first()],font:zh-sans,size:10.5pt,weight:"bold")),)}
        table(columns:(1fr,)*n,table.header(..title,table.hline(stroke:1pt),..hdr.children,table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    block(breakable:true,above:6pt,below:6pt,{
      f
      if native and note!=none{align(left,text(note,font:zh-serif,size:9pt))}
    })
  }
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  if is-there("preface"){sect([前言]);slots.preface;br()}
  let chapters=0
  for x in nodes(slots.body){
    if root(x){if chapters>0{br()};chapters+=1}
    x
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    br();sect([参考文献]);render-bib(slots.bibliography,size:12pt,leading:9.16pt,entry-spacing:9.16pt)
  }
  if is-there("appendix"){
    br();let xs=nodes(slots.appendix);let n=0
    let k=xs.position(root);let prefix=if k!=none and k>0{xs.slice(0,k)}else{()}
    let anchor=prefix.last(default:none);let anchored=anchor!=none and anchor.func()==(context {}).func()
    if anchored{anchor};if k==none{sect([附录 A])}
    for x in (if k!=none{xs.slice(k)}else{xs}){
      if root(x){
        n+=1;if n>1{br()}
        let a=heading([附录 #numbering("A",n)　#x.body],numbering:none)
        let l=x.at("label",default:none)
        if l==none{a}else{[#a#l]}
        if n==1{(if anchored{prefix.slice(0,-1)}else{prefix}).join()}
      }else{x}
    }
  }
  if not b and is-there("postscript"){br();sect([后记]);slots.postscript}
  if not b and is-there("acknowledgements"){br();sect([致谢]);slots.acknowledgements}
  if not b and is-there("publications"){
    br();sect([在读期间科研成果目录]);slots.publications
  }
  if not b{blank({
    v(9mm);align(center,image("emblem.png",width:27mm))
    v(14mm);align(center,image("motto.png",width:90mm))
    v(62mm);align(center,image("back-info.png",width:120mm))
  })}
}
