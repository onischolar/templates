#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:30mm,right:20mm,bottom:25mm,left:30mm)
  let sheet=(paper:"a4",margin:margin)
  let zhfont=zh-serif
  let a=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if a{""}else{g(k)}
  let authors=if a{()}else{meta.authors.map(x=>x.name)}
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let br()=pagebreak(weak:true)
  let h1(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let levels(..v)={
    let xs=v.pos();let n=xs.last()
    if xs.len()==1{[#numbering("一",n)、]}
    else if xs.len()==2{[（#numbering("一",n)）]}
    else if xs.len()==3{[#n. #h(.3em)]}
    else if xs.len()==4{[(#n)#h(.4em)]}
    else{[#numbering("1.1",..xs)#h(.4em)]}
  }
  let circ="①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()
  let cen(x,n:16pt,font:zhfont,w:"bold")=align(center, {
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt)
    text([#x],size:n,font:font,weight:w)
  })
  let blank(loc)=query(<xtu-bus-end>).any(x=>x.location().page()==loc.page() - 1) and query(<xtu-bus-body>).any(x=>x.location().page()==loc.page() + 1)
  let head=context if not blank(here()){cen([湘潭大学毕业论文],n:10.5pt,w:"regular")}
  let folio(fmt)=context cen(counter(page).display(fmt),n:9pt,font:latin-serif,w:"regular")
  let line-field(x)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),cen(x,n:16pt,w:"regular"))
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:zhfont,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8pt,spacing:8pt)
  leaf({
    v(28mm)
    cen([湘潭大学毕业论文],n:36pt)
    v(1fr)
    let items=(([题　　目：],meta.title),([学　　院：],if a{""}else{[商学院]}),
      ([班　　级：],p("class_group")),([学　　号：],p("student_id")),
      ([姓　　名：],authors.join("、")),([指导教师：],p("advisor")))
    align(center,block(width:85%,grid(columns:(92pt,1fr),align:left+horizon,row-gutter:13pt,
      ..items.map(((k,v))=>(text(k,size:16pt),line-field(v))).flatten())))
    v(1fr)
    cen([完成日期：#g("date")],n:16pt,w:"regular")
    v(14mm)
  })
  if not a{
    for k in ("task_pdf","reviewer_pdf","verdict_pdf"){
      if g(k)!=""{oni-embed-pdf-pages(g(k),pages:(1,))}
    }
  }
  let phase=context {
    let start=query(<xtu-bus-body>).at(0,default:none)
    if not blank(here()){
      if start==none or here().page() < start.location().page(){folio("I")}else{folio("1")}
    }
  }
  let code(loc)=context {
    let start=query(<xtu-bus-body>).at(0,default:none)
    numbering(if start==none or loc.page() < start.location().page(){"I"}else{"1"},..counter(page).at(loc))
  }
  let official(t,w:none,n:16pt)={
    show heading:it=>block(width:100%,sticky:true,
      cen(if w==none{it.body}else{w},n:n))
    heading(t,numbering:none)
  }
  let keys(t,ks,sep,n)=if ks.len()>0{
    v(12pt)
    block(inset:(left:2em),{
      set par(first-line-indent:0pt)
      text(t,weight:"bold",size:12pt);text(ks.join(sep),size:n)
    })
  }
  let body=nodes(slots.body)
  if "abstract" in slots or "abstract-en" in slots or body.any(h1){
    set page(..sheet,header:head,header-ascent:9.6mm,footer:phase,footer-descent:5mm,numbering:none)
    counter(page).update(1)
    if "abstract" in slots{
      official([摘要],w:[摘　　要]);v(10pt)
      {set text(size:10.5pt);set par(leading:9.5pt,spacing:9.5pt)
      slots.abstract;keys([关键词：],meta.keywords_list,"；",10.5pt)}
    }
    if "abstract-en" in slots{
      if "abstract" in slots{br()}
      set text(font:latin-serif)
      official([Abstract]);v(10pt);slots.at("abstract-en")
      keys([Key words: ],meta.keywords_en_list,"; ",12pt)
    }
    if body.any(h1){
      if "abstract" in slots or "abstract-en" in slots{br()}
      v(24pt,weak:true);cen([目　　录]);v(18pt)
      show outline.entry:it=>block(above:6pt,below:0pt,{
        set text(size:if it.level==1{14pt}else{12pt})
        set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
        link(it.element.location(),it.indented(it.prefix(),[
          #it.body()#h(.3em)#box(width:1fr,it.fill)#h(.3em)#code(it.element.location())
        ]))
      })
      outline(title:none,depth:3,indent:2em)
    }
    [#metadata(none)<xtu-bus-end>]
    pagebreak(weak:true,to:"odd")
  }else{pagebreak(weak:true,to:"odd")}
  set page(..sheet,header:head,header-ascent:9.6mm,footer:folio("1"),footer-descent:5mm,numbering:none)
  [#metadata(none)<xtu-bus-body>]
  counter(page).update(1)
  set heading(numbering:levels)
  show heading:it=>{
    let k=it.level
    set text(size:(16pt,14pt,12pt).at(k - 1,default:12pt),weight:if k<=3{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:true)
    block(inset:(left:2em),above:(24pt,24pt,12pt).at(k - 1,default:6pt),below:if k==1{18pt}else{6pt},sticky:true,it)
  }
  let sect(t,w:none)={
    br();v(24pt,weak:true);official(t,w:w);v(18pt)
  }
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zhfont,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,spacing:0pt,leading:4pt)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(x=>x.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.caption!=none{
          block(inset:(bottom:5pt),cen([续表#numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #f.caption.body],n:10.5pt))
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    block(breakable:true,above:12pt,below:12pt,f)
  }
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:zhfont,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
  show footnote.entry:set align(left)
  set footnote(numbering:i=>context {
    let n=query(footnote);let at=n.at(i - 1,default:none)
    let j=if at==none{1}else{n.slice(0,i).filter(x=>x.location().page()==at.location().page()).len()}
    if j<=circ.len(){circ.at(j - 1)}else{str(j)}
  })
  let many-equations()=query(math.equation.where(block:true)).len() > 3
  let reset(app)={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    context if app or many-equations(){counter(math.equation).update(0)}
  }
  let layout(xs,appendix:false)={
    let ch=0
    for x in xs{
      if h1(x){
        if appendix and ch>0{br()}
        ch+=1;reset(appendix)
      }
      let n=calc.max(1,ch)
      let fmt=if appendix{"A1"}else{"1-1"}
      set figure(numbering:k=>numbering(fmt,n,k))
      set math.equation(numbering:k=>context {
        if appendix or many-equations(){[(#numbering(fmt,n,k))]}else{[(#k)]}
      })
      if appendix and h1(x){
        let h=heading([附录#numbering("A",n)　#x.body],numbering:none)
        let label=x.at("label",default:none)
        if label==none{h}else{[#h#label]}
      }else{x}
    }
  }
  layout(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    sect([参考文献])
    render-bib(slots.at("bib_manual", default: none),size:10.5pt,leading:5.25pt,entry-spacing:5.25pt,hanging-indent:6mm)
    for (idx,e) in slots.bib_entries.enumerate(){
      let h=if idx < 9{6mm}else if idx < 99{7.4mm}else{9mm}
      render-bib(oni-bib-default(mode:"hanging",entries:(e,)),size:10.5pt,leading:5.25pt,entry-spacing:5.25pt,hanging-indent:h)
    }
  }
  if not a and "acknowledgements" in slots{sect([致谢],w:[致　　谢]);slots.acknowledgements}
  if "appendix" in slots{
    br();let xs=nodes(slots.appendix)
    set text(size:10.5pt)
    set par(leading:9.5pt,spacing:9.5pt)
    if not xs.any(h1){heading([附录A],numbering:none)}
    layout(xs,appendix:true)
  }
}
