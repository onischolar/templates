#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:30mm,bottom:25mm,left:30mm,right:20mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let anonymous=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if anonymous{""}else{g(k)}
  let names=if anonymous{()}else{meta.authors.map(x=>x.name)}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let chapter(..xs)={let n=xs.pos();if n.len()==4{[#n.last().]}else if n.len()>=5{[（#n.last()）]}else{numbering("1.1",..n)}}
  let cen(c,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    text(c,size:n,font:font,weight:w)
  })
  let fmt(loc)={
    let start=query(<hnu-body>).at(0,default:none)
    if start!=none and loc.page()>=start.location().page(){"1"}else{"I"}
  }
  let display(loc)={
    let n=counter(page).at(loc).first()
    let pattern=fmt(loc)
    let start=query(<hnu-body>).at(0,default:none)
    let skipped=if pattern=="1"{
      query(<hnu-before-recto>).filter(x=>{
        let i=x.location().page()
        i>=start.location().page() and i + 1 < loc.page() and calc.odd(i)
      }).len()
    }else{0}
    numbering(pattern,calc.max(1,n - skipped))
  }
  let is-verso(loc)=calc.even(loc.page()) and query(<hnu-before-recto>).any(
    x=>x.location().page()+1==loc.page())
  let header=context if not is-verso(here()){
    stack(dir:ttb,spacing:1pt,block(width:100%,cen([湖南大学本科生毕业论文（设计）],n:9pt)),
      line(length:100%,stroke:1.5pt),line(length:100%,stroke:.5pt))
  }
  let folio=context if not is-verso(here()){cen(display(here()),n:10.5pt)}
  show: oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(size:12pt,font:face,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:9.6pt,spacing:9.6pt,justify:true)
  page(paper:"a4",margin:(top:24mm,bottom:25mm,x:15mm),header:none,footer:none,numbering:none,{
    place(center,dy:14mm,image("hnu_logo_bkg.png",width:94.9mm))
    align(center,image("hnu_logo.png",width:80.1mm))
    v(13pt);cen([HUNAN UNIVERSITY],n:26pt,font:latin-serif,w:"bold")
    v(15pt);cen([本科生毕业论文(设计)],n:45pt)
    v(1fr)
    let rows=(("论文（设计）题目：",meta.title),("学生姓名：",names.join("、")),("学生学号：",p("student_id")),
      ("专业班级：",p("class_name")),("学院名称：",p("department")),("指导老师：",p("advisor"))).filter(i=>i.last()!="")
    align(center,block(width:145mm,grid(columns:(58mm,1fr),column-gutter:8pt,row-gutter:12pt,
      ..rows.map(((k,v))=>(text(k,font:zh-sans,size:14pt),block(width:100%,stroke:(bottom:.55pt),inset:(bottom:3pt),cen([#v],n:15pt)))).flatten())))
    v(1fr);cen(g("date"),n:14pt,font:zh-sans)
  })
  let declaration()={
    cen([毕业论文（设计）原创性声明],n:18pt,font:zh-sans)
    v(16pt)
    [本人郑重声明：所呈交的论文（设计）是本人在导师的指导下独立进行研究所取得的研究成果。除了文中特别加以标注引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写的成果作品。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律后果由本人承担。]
    v(14pt);align(right,[学生签名：　　　　　　　　　日期：　　　　年　　月　　日])
    v(24pt);cen([毕业论文（设计）版权使用授权书],n:18pt,font:zh-sans);v(16pt)
    [本毕业论文（设计）作者完全了解学校有关保留、使用论文（设计）的规定，同意学校保留并向国家有关部门或机构送交论文（设计）的复印件和电子版，允许论文（设计）被查阅和借阅。本人授权湖南大学可以将本论文（设计）的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本毕业论文（设计）。]
    [本论文（设计）属于]
    [1、保密　□，在 #g("declassification_year") 年解密后适用本授权书。]
    [2、不保密　□。]
    [（请在以上相应方框内打“√”）]
    v(10pt);align(right,[学生签名：　　　　　　　　　日期：　　　　年　　月　　日])
    v(8pt);align(right,[导师签名：　　　　　　　　　日期：　　　　年　　月　　日])
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:zh-sans,weight:"bold",size:(16pt,12pt,12pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if it.numbering==none and l==1{center}else{left},block(above:(0pt,7.5pt,7.5pt,6pt).at(l - 1,default:6pt),below:(2pt,7.5pt,7.5pt,6pt).at(l - 1,default:6pt),sticky:true,it))
  }
  let recto()={
    [#metadata(none)<hnu-before-recto>]
    pagebreak(weak:true,to:"odd")
  }
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true,on-recto:false)={
    if on-recto{recto()}else{new()}
    heading(t,numbering:none,outlined:listed);c
  }
  let kw(tag,x,sep,font:zh-sans)=if x.len()>0{
    v(18pt)
    block({
      set par(first-line-indent:0pt)
      text(tag,size:14pt,font:font,weight:"bold")
      text(x.join(sep),size:12pt,font:font,weight:"bold")
    })
  }
  set page(..sheet,header:header,header-ascent:11mm,footer:folio,footer-descent:4mm,numbering:none)
  counter(page).update(1)
  let declaration-anchor=[#heading([毕业论文（设计）原创性声明和毕业论文（设计）版权使用授权书],numbering:none,outlined:true)<hnu-declaration>]
  show <hnu-declaration>: _=>[]
  if not anonymous{
    if g("statement_pdf")!=""{
      page(margin:0pt,header:none,footer:none,numbering:none,{
        declaration-anchor
        image("/"+g("statement_pdf").trim("/",at:start),page:1,width:100%,height:100%)
      })
      counter(page).update(2)
    }else{
      align(center,text([湖 南 大 学],font:zh-sans,size:18pt,weight:"bold"));v(10pt)
      declaration-anchor
      declaration()
    }
  }
  if "abstract" in slots{
    new();cen(meta.title,n:15pt,font:zh-sans,w:"bold");v(18pt)
    heading([摘　要],numbering:none);v(8pt);slots.abstract
    kw([关键词：],meta.keywords_list,"；")
  }
  if "abstract-en" in slots{
    new();cen(g("title_en"),n:15pt,font:latin-serif,w:"bold");v(18pt)
    show heading:set text(font:latin-serif)
    heading([Abstract],numbering:none);v(8pt)
    set text(font:latin-serif,lang:"en")
    slots.at("abstract-en");kw([Key Words: ],meta.keywords_en_list,"; ",font:latin-serif)
  }
  let body=nodes(slots.body)
  if body.any(root){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),font:if it.level==1{latin-serif.slice(0, -2) + zh-sans}else{face})
      #h(.3em)#box(width:1fr,it.fill)#h(.3em)#context display(it.element.location())
    ]))
    title([目　录],outline(title:none,depth:3,indent:2em),listed:false)
  }
  if body.any(root){
    title([插图索引],outline(title:none,target:figure.where(kind:image)))
    title([附表索引],outline(title:none,target:figure.where(kind:table)))
  }
  recto();counter(page).update(1);[#metadata(none)<hnu-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show figure.caption:set text(font:latin-serif.slice(0, -2) + zh-sans)
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        table(columns:(1fr,)*h.children.len(),
          table.header(table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    for x in items{
      if root(x){
        new();reset();n+=1
        if appendix{
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[(#numbering(f,i,k))])
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],render-bib(slots.bibliography,size:12pt,leading:11pt,entry-spacing:0pt))
  }
  if not anonymous and "acknowledgements" in slots{title([致　谢],slots.acknowledgements,on-recto:true)}
  if "appendix" in slots{
    recto()
    let xs=nodes(slots.appendix)
    if not xs.any(root){title([附　录],[]);reset()}
    series(xs,appendix:true)
  }
}
