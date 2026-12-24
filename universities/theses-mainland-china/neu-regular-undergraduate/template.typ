#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:25mm,bottom:25mm,left:30mm,right:25mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let chapter(..xs)=if xs.pos().len()==1{[第#xs.pos().first()章]}else{numbering("1.1",..xs.pos())}
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text(body,size:n,font:font,weight:w)
  })
  let leaf(c,head:none)=page(..sheet,header:head,header-ascent:12.43mm,footer:none,numbering:none,c)
  let back()=leaf(box(width:0pt,height:0pt))
  let card-fields(rows)={
    let cells=rows.filter(x=>x.last()!="" and x.last()!=none)
    if cells.len()>0{
      set text(size:14.35pt)
      set par(first-line-indent:0pt,spacing:0pt,leading:4pt,justify:false)
      align(center,block(width:74%,grid(columns:(6em,1fr),column-gutter:5pt,row-gutter:13.85pt,
        ..cells.map(((k,v))=>(text(k,weight:"bold",font:zh-sans),v)).flatten())))
    }
  }
  let track=[东北大学本科生毕业设计（论文）]
  let running(head-right)=move(dy:2.5mm,stack(dir:ttb,spacing:3.98pt,
    block(width:100%,text(font:face,size:10.5pt,grid(columns:(auto,1fr),
      track,align(right,head-right)))),line(length:100%,stroke:.4pt)))
  let on-body(loc)={
    let start=query(<neu-body>).at(0,default:none)
    start!=none and loc.page()>=start.location().page()
  }
  let fmt(loc)=if on-body(loc){"1"}else{"I"}
  let blank-verso(loc)=calc.even(loc.page()) and query(<neu-recto>).any(x=>x.location().page()+1==loc.page())
  let folio=context if not blank-verso(here()){cen(counter(page).display(fmt(here())),n:10.5pt)}
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:11pt,spacing:11pt,justify:true)
  let labels=(("学院名称：",p("department")),("专业名称：",p("major")),("学生姓名：",author),("指导教师：",p("advisor")))
  leaf({
    v(10mm);cen([毕业设计（论文）],n:24pt,font:zh-sans,w:"bold")
    v(4mm);cen(emph[GRADUATION DESIGN (THESIS)],n:14pt,font:latin-serif)
    v(1fr);align(center,block(width:86%,grid(columns:(auto,1fr),column-gutter:8pt,
      text([论文题目：],size:17.2pt,font:zh-sans),text(meta.title,size:17.2pt,font:zh-sans,weight:"bold"))))
    v(1fr);card-fields(labels);v(1fr)
    cen(g("date"),n:16pt)
  });back()
  leaf({
    grid(columns:(1fr,1fr),
      if p("student_id")!=""{[学号　#p("student_id")]},align(right,if g("classification")!=""{[密级　#g("classification")]}))
    v(15mm);cen([东北大学本科毕业论文],n:22pt,font:zh-sans,w:"bold")
    v(1fr);cen(meta.title,n:22pt,w:"bold");v(1fr)
    card-fields(labels);v(1fr);cen(g("date"),n:16pt)
  });back()
  leaf({
    v(30mm);cen(g("title_en"),n:24pt,font:latin-serif,w:"bold")
    v(37mm);if p("student_en")!=""{cen([by #p("student_en")],n:17.2pt,font:latin-serif)}
    v(15mm);if p("advisor_en")!=""{cen([Supervisor: #p("advisor_en")],n:16pt,font:latin-serif)}
    v(36mm);cen([Northeastern University],n:17.2pt,font:latin-serif)
    v(3mm);cen(g("date_en"),n:16pt,font:latin-serif);v(12mm)
  });back()
  if not anonymous{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      v(20mm);cen([郑　重　声　明],n:18pt,font:zh-sans,w:"bold")
      v(15mm)
      [本人呈交的学位论文，是在导师的指导下，独立进行研究工作所取得的成果，所有数据、图片资料真实可靠。尽我所知，除文中已经注明引用的内容外，本学位论文的研究成果不包含他人享有著作权的内容。对本论文所涉及的研究工作做出贡献的其他个人和集体，均已在文中以明确的方式标明。本学位论文的知识产权归属于培养单位。]
      v(40mm);[本人签名：　　　　　　　　　　　日期：　　　　　　　]
    },head:running([郑　重　声　明]))}
    back()
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:zh-sans,weight:"bold",size:(18pt,14pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(above:if l==1{18.4pt}else{11.5pt},below:11.5pt,sticky:true,it))
  }
  let header=context {
    let h=query(heading.where(level:1).before(here())).at(-1,default:none)
    let here-title=query(heading.where(level:1)).filter(x=>x.location().page()==here().page()).at(0,default:h)
    let title=if here-title==none{[]}else if here-title.numbering==none{here-title.body}else{
      [#numbering(here-title.numbering,..counter(heading).at(here-title.location()))　#here-title.body]
    }
    if not blank-verso(here()){running(title)}
  }
  let recto()={ [#metadata(none)<neu-recto>]; pagebreak(weak:true,to:"odd") }
  let title(t,c,listed:true)={
    recto();heading(t,numbering:none,outlined:listed);c
  }
  let kw(tag,x,sep)=if x.len()>0{
    v(5mm)
    block({set par(first-line-indent:0pt);strong(tag);x.join(sep)})
  }
  let body=nodes(slots.body)
  set page(..sheet,header:header,header-ascent:12.43mm,footer:folio,footer-descent:6.31mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots or "abstract-en" in slots or body.any(root){
    if "abstract" in slots{title([摘　要],{slots.abstract;kw([关键词：],meta.keywords_list,"；")})}
    if "abstract-en" in slots{
      show heading:set text(font:latin-serif)
      set text(font:latin-serif,lang:"en")
      title([ABSTRACT],{slots.at("abstract-en");kw([Keywords: ],meta.keywords_en_list,"; ")})
    }
    if body.any(root){
      show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
        #text(it.body(),weight:if it.level==1{"bold"}else{"regular"})#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(fmt(it.element.location()),..counter(page).at(it.element.location()))
      ]))
      title([目　录],outline(title:none,depth:3,indent:2em),listed:false)
    }
  }
  recto()
  counter(page).update(1)
  [#metadata(none)<neu-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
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
    let k=if appendix{items.position(root)}else{none}
    let prefix=if k!=none and k>0{items.slice(0,k)}else{()}
    let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func()
    if anchored{anchor}
    for x in (if k!=none{items.slice(k)}else{items}){
      if root(x){
        recto();reset();n+=1
        if appendix{
          let h=heading([附录 #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
          if n==1{for q in (if anchored{prefix.slice(0,-1)}else{prefix}){set figure(numbering:k=>numbering("A1",1,k));set math.equation(numbering:k=>[(#numbering("A1",1,k))]);q}}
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
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    if not xs.any(root){title([附　录],[]);reset()}
    series(xs,appendix:true)
  }
  if not anonymous and "acknowledgements" in slots{title([致　谢],slots.acknowledgements)}
  if not anonymous and g("binding_pdf")!=""{oni-embed-pdf-pages(g("binding_pdf"),pages:(1,))}
}
