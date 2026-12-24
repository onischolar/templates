#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors.map(p=>p.name)}
  let author=if people.len()==0{""}else{people.join("、")}
  let serif=latin-serif+zh-serif
  let sans=zh-sans+latin-serif
  let sheet=(paper:"a4",margin:(top:20mm,bottom:22mm,left:26mm,right:20mm))
  let new()=pagebreak(weak:true)
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let centered(c,n:16pt,font:sans,w:"bold")=align(center,{
    set par(first-line-indent:0pt,leading:7pt,spacing:0pt,justify:false)
    text(c,font:font,size:n,weight:w)
  })
  let field(c,n:15pt,font:serif)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.45pt),centered(c,n:n,font:font,w:"regular"))
  show:oni-academic-defaults
  set document(title:meta.title,author:people)
  set text(font:serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  leaf({
    v(20mm)
    align(center,image("wordmark.svg",width:112mm));v(21mm)
    align(center,grid(columns:(34mm,102mm),align:left+horizon,row-gutter:12pt,
      text([题　　目：],font:sans,size:16pt,weight:"bold"),field(meta.title,n:16pt,font:sans),
      [],field(g("title_en"),n:16pt,font:latin-serif)))
    if not blind{
      v(8pt)
      align(center,grid(columns:(29mm,42mm,16mm,31mm),align:left+horizon,column-gutter:2mm,
        [指导教师：],field(g("advisor")),[职称：],field(g("advisor_rank"))))
    }
    v(.85fr)
    let details=(
      ..if blind{()}else{(([学生姓名：],author),([学　　号：],g("student_id")))},
      ([专　　业：],g("major")),
      ([院（系）：],if g("department")==""{[材料科学与工程学院]}else{g("department")}),
      ..if blind{()}else{(([完成时间：],g("completion_date")),)},
    )
    align(center,grid(columns:(32mm,92mm),align:left+horizon,row-gutter:8pt,
      ..details.map(((label,value))=>(text(label,size:15pt),field(value))).flatten()))
    v(.65fr)
    if g("submission_date")!="" and not blind{centered(g("submission_date"),n:15pt,font:serif,w:"regular")}
    v(12pt)
  })
  let folio(loc)={
    let f=query(<zzu-front>).at(0,default:none)
    let b=query(<zzu-body>).at(0,default:none)
    if b!=none and loc.page()>=b.location().page(){numbering("1",loc.page() - b.location().page() + 1)}
    else if f!=none and loc.page()>=f.location().page(){numbering("I",loc.page() - f.location().page() + 1)}
    else{""}
  }
  let header=context {
    let p=here().page()
    let m=query(<zzu-running>).filter(x=>x.location().page()<=p).last(default:none)
    if m!=none{
      set text(font:serif,size:10.5pt)
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
      align(center,m.value);v(2pt);line(length:100%,stroke:.4pt)
    }
  }
  let footer=context {
    let pn=folio(here())
    if pn!=""{
      set text(font:serif,size:10.5pt)
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
      align(right,pn)
    }
  }
  set page(..sheet,header:header,header-ascent:5mm,footer:footer,footer-descent:5mm,numbering:none)
  [#metadata(none)<zzu-front>]
  let hn(..p)={
    let a=p.pos();let n=a.len();let k=a.last()
    if n<=4{numbering("1.1",..a)}
    else if n==5{[（#k）]}else{numbering("①",k)}
  }
  set heading(numbering:hn)
  show heading:it=>{
    let n=it.level
    set text(font:if n>=4{serif}else{sans},size:(16pt,14pt,12pt).at(n - 1,default:12pt),weight:if n>=4{"regular"}else{"bold"})
    set par(first-line-indent:0pt,spacing:0pt,leading:if n==1{4pt}else{8pt},justify:false)
    block(width:100%,sticky:true,above:(15pt,25pt,12pt).at(n - 1,default:12pt),below:(20pt,12pt,6pt).at(n - 1,default:6pt),
      inset:(left:if n>=3{24pt}else{0pt}),{
      [#metadata(it.location())<zzu-dst>]
      if n==1{
        let label=if it.numbering==none{it.body}else{[#numbering(it.numbering,..counter(heading).at(it.location()))　#it.body]}
        [#metadata(label)<zzu-running>]
      }
      align(if n==1{center}else{left},it)
    })
  }
  let section(t,c,listed:true)={
    new();heading(t,numbering:none,outlined:listed);c
  }
  let front-heading(t,eng:false)={
    show heading:it=>block(width:100%,sticky:true,{
      [#metadata(it.location())<zzu-dst>]
      [#metadata(t)<zzu-running>]
      centered(t,n:16pt,font:if eng{latin-sans}else{sans})
    })
    heading(t,numbering:none,outlined:false)
  }
  let abstract(body,keys,eng:false)={
    new()
    let ft=if eng{latin-serif}else{sans}
    front-heading(if eng{[Abstract]}else{[中文摘要]},eng:eng);v(10pt)
    set text(font:if eng{latin-serif}else{serif},lang:if eng{"en"}else{"zh"})
    body
    if keys.len()>0{v(6pt);block({
      set par(first-line-indent:0pt)
      text(if eng{[Keywords: ]}else{[关键词：]},font:ft,size:12pt,weight:"bold")
      keys.join(if eng{"; "}else{"；"})
    })}
  }
  if "abstract" in slots{abstract(slots.abstract,meta.keywords_list)}
  if "abstract-en" in slots{abstract(slots.at("abstract-en"),meta.keywords_en_list,eng:true)}
  new()
  [#metadata([目　录])<zzu-running>]
  centered([目　录]);v(9pt)
  show outline.entry:it=>context {
    let t=it.element.location();let a=query(<zzu-dst>).find(m=>m.value==t)
    let loc=if a==none{t}else{a.location()}
    let n=it.level;let p=it.prefix()
    set text(font:serif,size:(14pt,12pt,10.5pt).at(n - 1,default:10.5pt))
    set par(first-line-indent:0pt,spacing:6pt,leading:6pt,justify:false)
    link(loc,block(width:100%,inset:(left:(n - 1)*24pt),[
      #if p!=none{[#text(p,font:latin-serif)#h(.6em)]}#it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)
      #text(folio(loc),font:latin-serif,size:12pt,weight:"regular")
    ]))
  }
  outline(title:none,depth:3)
  new();[#metadata(none)<zzu-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:zh-kai+latin-serif,size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):it=>{show figure.caption:set text(font:zh-kai+latin-serif,size:12pt);it}
  show figure.where(kind:table):a=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>a.location().page() and a.numbering!=none{
          centered([表 #numbering(a.numbering,..counter(figure.where(kind:table)).at(a.location()))（续）],n:10.5pt);v(5pt,weak:false)
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.3pt),..h.children,table.hline(stroke:.7pt)),
          ..t.children.slice(1),table.hline(stroke:1.3pt))
      }else{t}
    }
    context if measure(a,width:145mm).height <= 240mm{block(breakable:false,a)}else{a}
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:1pt))
  show table:set text(font:zh-kai+latin-serif,size:12pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  show super:set text(size:12pt)
  set footnote(numbering:"1")
  set enum(numbering:(..ns)=>{
    let a=ns.pos();let k=a.last()
    if a.len()==1{[(#k)]}else if a.len()==2{[#k)]}else{numbering("①",k)}
  })
  show footnote.entry:set text(font:serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.5pt,spacing:0pt)
  show footnote.entry:set block(breakable:false)
  set math.equation(supplement:[公式],number-align:right)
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
          let letter=numbering("A",n)
          let title=if x.body==[]{[附录 #letter]}else{[附录 #letter　#x.body]}
          let h=heading(title,numbering:none)
          let id=x.at("label",default:none)
          if id==none{h}else{[#h#id]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let k=calc.max(1,n)
        set heading(numbering:if appendix{(..v)=>{
          let a=v.pos()
          if a.len()>1{[附 #numbering("A",k)#numbering("1.1",..a.slice(1))]}else{none}
        }}else{hn})
        set figure(numbering:i=>numbering(if appendix{"A.1"}else{"1.1"},k,i))
        set math.equation(numbering:i=>if appendix{[(#numbering("A",k)#i)]}else{[(#numbering("1.1",k,i))]})
        x
      }
    }
  }
  render-body(list(slots.body))
  if "conclusion" in slots{section([结论],slots.conclusion)}
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:0pt,hanging-indent:11mm))
  }
  if "appendix" in slots{
    let xs=list(slots.appendix)
    let k=xs.position(chapter)
    if k==none{render-body((heading(depth:1,[]),)+xs,appendix:true)}
    else{
      let prefix=xs.slice(0,k)
      let anchor=if prefix.len()>0 and repr(prefix.last().func())=="context"{(prefix.pop(),)}else{()}
      render-body(anchor+(xs.at(k),)+prefix+xs.slice(k+1),appendix:true)
    }
  }
  if not blind and "acknowledgements" in slots{section([致谢],{
    set text(font:zh-fangsong+latin-serif,size:10.5pt)
    set par(leading:5.5pt)
    slots.acknowledgements
  })}
}
