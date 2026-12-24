#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:28mm,bottom:25mm,x:25mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let anonymous=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if anonymous{""}else{g(k)}
  let names=if anonymous{()}else{meta.authors.map(x=>x.name)}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let split-caption(c)={
    let before=[];let after=none
    for x in nodes(c){
      if after!=none{after+=x}
      else if x.func()==text and x.text.contains("｜"){
        let v=x.text.split("｜")
        before+=text(v.first());after=text(v.slice(1).join("｜"))
      }else{before+=x}
    }
    (before,after)
  }
  let root(x)=x.func()==heading and x.depth==1
  let chapter(..xs)=numbering("1.1.1.1",..xs.pos())
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#c],size:n,font:f,weight:w)
  })
  let leaf(c,m:margin)=page(paper:"a4",margin:m,header:none,footer:none,numbering:none,c)
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(size:12pt,font:face,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  if not anonymous and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  else{
    leaf({
      v(21mm);align(center,image("school.jpg",width:95.46mm));v(50pt)
      cen([本科毕业论文(设计)],n:40pt,w:"bold")
      v(1fr)
      let rows=(("题　目",meta.title),("学　院",p("college")),("系　别",p("department")),
        ("专　业",g("major")),("年　级",p("year")),("学　号",p("student_id")),("姓　名",names.join("、")),("导　师",p("advisor")))
      set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
      align(center,block(width:126mm,grid(columns:(30mm,1fr),row-gutter:10pt,align:left+horizon,
        ..rows.map(((k,b))=>(text(k,size:18pt),block(width:100%,inset:(bottom:3pt),stroke:(bottom:.45pt),cen(b,n:18pt)))).flatten())))
      v(1fr);cen([定稿日期：#g("date")],n:18pt)
    })
  }
  if not anonymous and g("task_pdf")!=""{oni-embed-pdf-pages(g("task_pdf"))}
  if not anonymous and g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
  else{
    leaf({
      cen([作　者　声　明],n:18pt,w:"bold");v(25pt)
      [我郑重声明：本人恪守学术道德，崇尚严谨学风。所呈交的毕业论文（设计），是本人在导师的指导下，独立开展工作所取得的结果。除文中明确注明和引用的内容外，本论文（设计）不包含任何他人已经发表或撰写过的内容。论文（设计）为本人亲自完成，并对所写内容负责。]
      v(40pt);align(right,[论文（设计）作者签名：　　　　　　#linebreak()年　　月　　日])
    })
  }
  let body=nodes(slots.body)
  let body-start()={
    let h=query(heading.where(level:1)).find(x=>x.numbering!=none)
    if h!=none{h}else{query(<ecust-ug-body>).at(0,default:none)}
  }
  let main(loc)={let q=body-start();q!=none and loc.page()>=q.location().page()}
  let npage(loc)={
    let b=body-start()
    let a=query(<ecust-ug-front>).at(0,default:none)
    let toc=query(<ecust-ug-toc>).at(0,default:none)
    let start=if main(loc){b}else if toc!=none and loc.page()>=toc.location().page(){toc}else{a}
    if start==none{1}else{calc.max(1,loc.page() - start.location().page() + 1)}
  }
  let pg(loc)=numbering(if main(loc){"1"}else{"I"},npage(loc))
  let head=context block(width:100%,{
    set text(size:10.5pt,font:face);set par(first-line-indent:0pt,leading:2pt,spacing:0pt,justify:false)
    if main(here()){grid(columns:(1fr,auto),column-gutter:10pt,meta.title,pg(here()))}else{meta.title}
  })
  set page(..sheet,header-ascent:8mm,header:head,footer-descent:5mm,
    footer:context if not main(here()){cen(pg(here()),n:10.5pt)},numbering:none)
  set heading(numbering:chapter)
  show heading: it=>{
    let n=it.level
    set text(font:if it.body==[Abstract]{latin-serif}else{latin-serif.slice(0, -2) + zh-sans},weight:"bold",size:(18pt,14pt,12pt).at(n - 1,default:12pt))
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    align(if n==1{center}else{left},block(above:12pt,below:if n==1{12pt}else{0pt},sticky:true,it))
  }
  let kw(t,x,sep,eng:false)=if x.len()>0{
    v(12pt);block({set par(first-line-indent:0pt);text(t,font:if eng{latin-serif}else{zh-sans},weight:"bold");x.join(sep)})
  }
  [#metadata(none)<ecust-ug-front>]
  if "abstract" in slots{title([摘要],{slots.abstract;kw([关键词：],meta.keywords_list,"，")})}
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    title([Abstract],{slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,", ",eng:true)})
  }
  if body.any(root){
    new();[#metadata(none)<ecust-ug-toc>]
    show outline.entry: it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),font:zh-sans,size:(14pt,12pt,10.5pt).at(it.level - 1,default:10.5pt))
      #h(.25em)#box(width:1fr,it.fill)#h(.25em)#context pg(it.element.location())
    ]))
    heading([目录],numbering:none,outlined:false);outline(title:none,depth:3,indent:2em)
  }
  new();counter(page).update(1);[#metadata(none)<ecust-ug-body>];counter(heading).update(0)
  set figure.caption(separator:h(.5em))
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
        let n=h.children.len()
        table(columns:if it.columns.all(x=>x==auto){(1fr,)*n}else{it.columns},align:it.align,table.header(table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    let parts=f.body.fields().at("children",default:(f.body,))
    let t=parts.first()
    if f.caption==none or t.func()!=table{f}else{
      show block:set block(breakable:true)
      block(width:100%,above:8pt,below:5pt,sticky:true,f.caption)
      t
      parts.slice(1).join()
      v(8pt)
    }
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:1pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show math.equation.where(block:true):set text(size:10.5pt)
  show math.equation.where(block:true):it=>pad(left:21pt,align(left,it))
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(items,appendix:false)={
    let n=0
    let k=if appendix{items.position(root)}else{none}
    let prefix=if k!=none and k>0{items.slice(0,k)}else{()}
    let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func()
    if anchored{anchor}
    for x in (if k!=none{items.slice(k)}else{items}){
      if root(x){
        if n>0 or appendix{new()};reset();n+=1
        if appendix{
          [#metadata(n)<njust-app>]
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
          if n==1{for q in (if anchored{prefix.slice(0,-1)}else{prefix}){set heading(numbering:(..xs)=>numbering("A.1",..xs.pos()));set figure(numbering:k=>numbering("A1",1,k));set math.equation(numbering:k=>[（#numbering("A1",1,k)）]);q}}
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A1"}else{"1.1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        show figure.where(kind:image):set figure(numbering:k=>numbering(if appendix{f}else{"1-1"},i,k))
        show figure.where(kind:table):set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[（#numbering(if appendix{f}else{"1-1"},i,k)）])
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    title([参考文献],pad(left:2em,{set par(first-line-indent:0pt,leading:5pt,spacing:0pt);(slots.at("bib_manual", default: none));oni-bib-default(mode:"hanging",hanging-indent:-2em,entries:slots.bib_entries,leading:5pt,entry-spacing:0pt)}))
  }
  if not anonymous and "acknowledgements" in slots{title([致谢],slots.acknowledgements)}
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    if not xs.any(root){series((heading(depth:1,[]),)+xs,appendix:true)}else{series(xs,appendix:true)}
  }
}
