#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:30mm,bottom:20mm,left:30mm,right:30mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let chapter(..xs)=if xs.pos().len()==1{numbering("1",xs.pos().first())}else{numbering("1.1",..xs.pos())}
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c,head:none)=page(..sheet,header:head,header-ascent:12.43mm,footer:none,numbering:none,{set par(spacing:0pt);c})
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
  let on-body(loc)={
    let start=query(<neu-body>).at(0,default:none)
    start!=none and loc.page()>=start.location().page()
  }
  let fmt(loc)=if on-body(loc){"1"}else{"I"}
  let blank-page(loc)=query(<ustb-before>).zip(query(<ustb-after>)).any(((a,b))=>
    a.location().page() < loc.page() and loc.page() < b.location().page())
  let folio=context if not blank-page(here()){cen(counter(page).display(fmt(here())),n:10.5pt)}
  show: oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let line-field(x)=block(width:100%,inset:(bottom:4pt),stroke:(bottom:.45pt),[#x])
  let field(rows)=align(center,block(width:91%,grid(columns:(7em,1fr),column-gutter:6pt,row-gutter:15pt,
    ..rows.map(((k,v))=>(text(k,font:zh-sans,weight:"bold",size:15pt),line-field(text([#v],size:15pt)))).flatten())))
  leaf({
    align(right,[密级：#g("classification")]); v(15mm)
    if not anonymous{align(center,image("wordmark.png",width:136mm))}
    v(18mm);cen([本科生毕业设计(论文)],n:36pt,font:zh-sans)
    v(1fr)
    field((("题 目：",meta.title),("作 者：",author),("学 号：",p("student_id")),
      ("学 院：",p("department")),("专 业：",p("major")),("成 绩：",p("grade"))))
    v(1fr);cen(g("date"),n:14pt)
  });back()
  leaf({
    v(16mm);cen([本科生毕业设计(论文)],n:36pt,font:zh-kai,w:"bold")
    v(1fr)
    field((("题　目：",meta.title),("英文题目：",g("title_en")),("学　院：",p("department")),
      ("班　级：",p("class_group")),("学　生：",author),("学　号：",p("student_id")),
      ("指导教师：",[#p("advisor") #h(1em) 职称：#p("advisor_title")]),
      ("指导教师：",[#p("advisor_two") #h(1em) 职称：#p("advisor_two_title")])))
    v(1fr)
  });back()
  if not anonymous{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      v(20mm);cen([声　明],n:15pt,font:zh-sans,w:"bold");v(15mm)
      text([本人郑重声明：所呈交的论文是本人在指导教师的指导下进行的研究工作及取得研究结果。论文在引用他人已经发表或撰写的研究成果时，已经作了明确的标识；除此之外，论文中不包括其他人已经发表或撰写的研究成果，均为独立完成。其它同志对本文所做的任何贡献均已在论文中做了明确的说明并表达了谢意。],size:14pt)
      v(22mm);text([学生签名：＿＿＿＿＿＿　　年　月　日],size:14pt)
      v(10mm);text([导师签名：＿＿＿＿＿＿　　年　月　日],size:14pt)
    })}
    back()
    if g("task_pdf")!=""{oni-embed-pdf-pages(g("task_pdf"),pages:(1,));back()}
    else if "task-book" in slots{leaf({cen([毕业设计（论文）任务书],n:15pt,font:zh-sans,w:"bold");v(8mm);slots.at("task-book")});back()}
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:zh-sans,weight:"bold",size:(15pt,14pt,14pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(above:if l==1{18.4pt}else{11.5pt},below:11.5pt,sticky:true,it))
  }
  let recto()={
    [#metadata(none)<ustb-before>]
    pagebreak(weak:true,to:"odd")
    [#metadata(none)<ustb-after>]
  }
  let title(t,c,listed:true)={
    recto();heading(t,numbering:none,outlined:listed);c
  }
  let kw(tag,x,sep)=if x.len()>0{
    v(1fr)
    block({set par(first-line-indent:0pt);strong(tag);x.join(sep)})
  }
  let body=nodes(slots.body)
  set page(..sheet,header:none,footer:folio,footer-descent:6.31mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots or "abstract-en" in slots or body.any(root){
    if "abstract" in slots{title([摘　要],{slots.abstract;kw([关键词：],meta.keywords_list,"，")})}
    if "abstract-en" in slots{
      show heading:set text(font:latin-serif)
      set text(font:latin-serif,lang:"en")
      recto();cen(g("title_en"),n:15pt,font:latin-serif,w:"bold");heading([Abstract],numbering:none);slots.at("abstract-en");kw([Key Words: ],meta.keywords_en_list,", ")
    }
    if body.any(root){
      show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
        #text(it.body(),weight:if it.level==1{"bold"}else{"regular"})#h(.3em)#box(width:1fr,it.fill)#h(.3em)#context numbering(fmt(it.element.location()),..counter(page).at(it.element.location()))
      ]))
      title([目　录],outline(title:none,depth:3,indent:2em),listed:false)
    }
  }
  if g("catalogs")==true{
    title([插图或附表清单],{
      outline(title:none,target:figure.where(kind:image))
      outline(title:none,target:figure.where(kind:table))
    })
  }
  if "symbols" in slots{title([注释说明清单],slots.symbols)}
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
    for x in items{
      if root(x){
        recto();reset();n+=1
        if appendix{
          let h=heading([附录#numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A.1"}else{"1.1"}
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
    let k=xs.position(root)
    if k==none{title([附　录],[]);reset();series(xs,appendix:true)}
    else{
      let prefix=xs.slice(0,k)
      let anchor=if prefix.len()>0 and repr(prefix.last().func())=="context"{(prefix.pop(),)}else{()}
      series(anchor+(xs.at(k),)+prefix+xs.slice(k+1),appendix:true)
    }
  }
  if not anonymous and "publications" in slots{title([在学取得成果],slots.publications)}
  if not anonymous and "acknowledgements" in slots{title([致　谢],slots.acknowledgements)}
}
