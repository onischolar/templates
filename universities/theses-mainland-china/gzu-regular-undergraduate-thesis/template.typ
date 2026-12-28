#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors.map(p=>p.name)}
  let author=if people.len()==0{""}else{people.join("、")}
  let serif=latin-serif+zh-serif
  let sans=zh-sans+latin-serif
  let sheet=(paper:"a4",margin:(top:30mm,bottom:25mm,left:30mm,right:20mm))
  let new()=pagebreak(weak:true)
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let center-text(c,n:15pt,face:sans,w:"bold")=align(center,{
    set par(first-line-indent:0pt,leading:7pt,spacing:0pt,justify:false)
    text(c,font:face,size:n,weight:w)
  })
  let table-field(x)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.45pt),center-text(x,n:14pt,face:serif,w:"regular"))
  let fields(rows)=align(center,grid(columns:(37mm,78mm),column-gutter:2pt,row-gutter:8pt,align:left+horizon,
    ..rows.map(((k,v))=>(text(k,font:sans,size:14pt),table-field(v))).flatten()))
  show:oni-academic-defaults
  set document(title:meta.title,author:people)
  set text(font:serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  leaf({
    let row=image("emblem.png",width:26mm)
    let word=image("wordmark.png",width:75mm)
    align(center, grid(columns:(26mm,75mm),column-gutter:4mm,align:center+horizon,row,word))
    v(8pt);center-text([本科毕业论文（设计）],n:22pt,w:"regular")
    v(1.1fr)
    center-text(meta.title,n:18pt)
    if g("subtitle")!=""{v(6pt);center-text(g("subtitle"),n:15pt)}
    v(.98fr)
    fields((("学　　院：",g("college")),("专　　业：",g("major")),("班　　级：",g("class_group")),
      ..if blind{()}else{(("学　　号：",g("student_id")),("学生姓名：",author),("指导教师：",g("advisor")))}))
    v(.55fr)
    if g("date")!=""{center-text(g("date"),n:12pt,face:serif,w:"regular")}
    v(.45fr)
  })
  if not blind{
    if g("integrity_pdf")!=""{oni-embed-pdf-pages(g("integrity_pdf"),pages:(1,))}
    else{leaf({
      v(36pt)
      center-text([贵州大学本科毕业论文（设计）],n:16pt);v(1pt)
      center-text([诚信责任书],n:16pt);v(18pt)
      {
        set text(size:14pt)
        set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt)
        [本人郑重声明：本人所呈交的毕业论文（设计），是在导师的指导下独立进行研究所完成。毕业论文（设计）中凡引用他人已经发表或未发表的成果、数据、观点等，均已明确注明出处。]
        par([特此声明。])
      }
      v(17pt)
      align(right,block(width:88mm,{
        set par(first-line-indent:0pt,leading:5pt,justify:false)
        let blank-line(x)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.45pt),align(center,x))
        grid(columns:(50mm,1fr),row-gutter:15pt,align:right+horizon,
          [论文（设计）作者签名：],blank-line([]),
          [日　期：],blank-line([#g("integrity_date")]))
      }))
    })}
  }
  let folio(loc)={
    let b=query(<gzu-body>).at(0,default:none)
    let f=query(<gzu-front>).at(0,default:none)
    if b!=none and loc.page()>=b.location().page(){numbering("1",loc.page() - b.location().page() + 1)}
    else if f!=none and loc.page()>=f.location().page(){numbering("I",loc.page() - f.location().page() + 1)}
    else{""}
  }
  let header=context {
    set text(font:serif,size:10.5pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
    grid(columns:(1fr,auto,1fr),align:(left,center,right),[],
      [贵州大学毕业论文（设计）],[第 #folio(here()) 页])
  }
  set page(..sheet,header:header,header-ascent:7mm,footer:none,numbering:none)
  [#metadata(none)<gzu-front>]
  let chap=g("chinese_chapter")==true
  let numbering-rule(..p)={
    let a=p.pos()
    if a.len()==1 and chap{[第#numbering("一",a.first())章]}else{numbering("1.1",..a)}
  }
  set heading(numbering:numbering-rule)
  show heading:it=>{
    let n=it.level
    set text(font:sans,size:(15pt,14pt,12pt).at(n - 1,default:12pt),weight:"bold")
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    block(width:100%,sticky:true,above:6pt,below:6pt,inset:(left:if n==1{0pt}else{24pt}),{
      [#metadata(it.location())<gzu-dst>]
      align(if n==1{center}else{left},it)
    })
  }
  let section(t,c,listed:true)={
    new();heading(t,numbering:none,outlined:listed);c
  }
  let front-heading(t,eng:false)={
    show heading:it=>block(width:100%,sticky:true,{
      [#metadata(it.location())<gzu-dst>]
      center-text(t,n:15pt,face:if eng{latin-serif}else{sans})
    })
    heading(t,numbering:none)
  }
  center-text([目录]);v(9pt)
  show outline.entry:it=>context {
    let t=it.element.location();let a=query(<gzu-dst>).find(m=>m.value==t)
    let loc=if a==none{t}else{a.location()}
    let n=it.level;let p=it.prefix()
    set text(font:serif,size:12pt)
    set par(first-line-indent:0pt,spacing:6pt,leading:6pt,justify:false)
    link(loc,block(width:100%,inset:(left:(n - 1)*12pt),[
      #if p!=none{[#p#h(.6em)]}#it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)
      #folio(loc)
    ]))
  }
  outline(title:none,depth:3)
  let abstract(body,keys,eng:false)={
    new();v(8pt)
    let ft=if eng{latin-serif}else{sans}
    let title=if eng{g("title_en")}else{meta.title}
    if title!=""{center-text(title,n:18pt,face:ft);v(9pt)}
    front-heading(if eng{[Abstract]}else{[摘要]},eng:eng);v(9pt)
    set text(font:if eng{latin-serif}else{serif},lang:if eng{"en"}else{"zh"})
    body
    if keys.len()>0{v(6pt);block({
      set par(first-line-indent:0pt)
      text(if eng{[Keywords: ]}else{[关键词：]},font:ft,size:15pt,weight:"bold")
      keys.join(if eng{", "}else{"，"})
    })}
  }
  if "abstract" in slots{abstract(slots.abstract,meta.keywords_list)}
  if "abstract-en" in slots{abstract(slots.at("abstract-en"),meta.keywords_en_list,eng:true)}
  new();[#metadata(none)<gzu-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:sans,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):a=>context{
    let token=("gzu-table-start",a.location())
    show figure.caption.where(position:top):cap=>block(width:100%,sticky:true,{metadata(token);cap})
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context{
          let anchor=query(metadata).find(x=>x.value==token)
          if anchor!=none and here().page()>anchor.location().page() and a.numbering!=none{
            center-text([表 #numbering(a.numbering,..counter(figure.where(kind:table)).at(a.location()))（续）],n:10.5pt);v(4pt)
          }
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.3pt),..h.children,table.hline(stroke:.7pt)),
          ..t.children.slice(1),table.hline(stroke:1.3pt))
      }else{t}
    }
    a
  }
  set table(stroke:none,align:center+horizon,inset:4pt)
  show table:set text(font:serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3.5pt,spacing:0pt)
  show super:set text(size:10.5pt)
  set footnote(numbering:"①")
  show footnote.entry:set text(font:serif,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:0pt)
  show footnote.entry:set block(breakable:false)
  set math.equation(supplement:[式],number-align:right)
  let list(c)=if c.func()==[].func(){c.children}else{(c,)}
  let chapter(x)=x.func()==heading and x.depth==1
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let render-body(parts, appendix:false)={
    let n=0
    for x in parts{
      if chapter(x){
        new();reset();n+=1
        if appendix{
          counter(heading).update(n - 1)
          let h=if x.body==[]{heading([附录 #numbering("A",n)],numbering:none)}else{heading(x.body,numbering:k=>[附录 #numbering("A",k)],supplement:[节])}
          let id=x.at("label",default:none)
          if id==none{h}else{[#h#id]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let k=calc.max(1,n)
        set figure(numbering:i=>numbering(if appendix{"A.1"}else{"1.1"},k,i))
        set math.equation(numbering:i=>[(#numbering(if appendix{"A.1"}else{"1.1"},k,i))])
        if appendix{set heading(numbering:"A.1",supplement:[节]);x}else{x}
      }
    }
  }
  render-body(list(slots.body))
  if "conclusion" in slots{section([结论],slots.conclusion)}
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:3pt,entry-spacing:0pt,hanging-indent:8mm))
  }
  if not blind and "acknowledgements" in slots{section([致谢],slots.acknowledgements)}
  if "appendix" in slots{
    let xs=list(slots.appendix)
    render-body(if xs.any(chapter){xs}else{(heading(depth:1,[]),)+xs},appendix:true)
  }
}
