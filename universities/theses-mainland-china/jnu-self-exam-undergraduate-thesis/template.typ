#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let a=if blind{()}else{meta.authors.map(x=>x.name)}
  let names=a.join("、")
  let face=(..latin-serif,..zh-serif)
  let kai=(..zh-kai.slice(3,7),..zh-kai)
  let sheet=(paper:"a4",margin:(left:30mm,right:20mm,top:25mm,bottom:25mm))
  let cen(c,n:16pt,w:"bold",f:face)=align(center,block({
    set par(first-line-indent:0pt,leading:7pt,justify:false);text(c,font:f,size:n,weight:w)
  }))
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let asset(k)=if p(k)!=""{oni-embed-pdf-pages(p(k),pages:(1,))}
  let new()=pagebreak(weak:true)
  let line-field(c)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt),align(center,{
    set par(first-line-indent:0pt,leading:6pt,justify:false);c
  }))
  let h1(x)=x.func()==heading and x.depth==1
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let xs=nodes(slots.body)
  show:oni-academic-defaults
  set document(title:meta.title,author:a)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:0pt,justify:true)
  set heading(numbering:"1.1")
  show heading:h=>{
    let s=h.level
    set par(first-line-indent:0pt,leading:if s==1{8pt}else{6pt},justify:false)
    let z=text(h,font:face,size:if s==1{16pt}else{12pt},weight:"bold")
    align(if s==1{center}else{left},block(sticky:true,above:6pt,below:6pt,z))
  }
  let part(t,c)=if c!=[]{new();heading(t,numbering:none);c}
  let rows=(("题　　目：",meta.title),("学　　号：",p("student_id")),("专　　业：",p("major")),
    ("学生姓名：",names),("指导教师：",p("advisor")))
  if p("cover_pdf")!=""{asset("cover_pdf")}
  else{leaf({
    v(21mm);cen([暨南大学高等教育自学考试],n:20pt,w:"regular",f:kai)
    v(4mm);cen([学 生 毕 业 论 文],n:36pt)
    v(22mm)
    set text(size:18pt)
    align(center,block(width:130mm,grid(columns:(43mm,1fr),row-gutter:10mm,align:left+horizon,
      ..rows.map(((a,b))=>(strong(a),line-field(b))).flatten())))
    v(18mm);cen(if p("date")!=""{p("date")}else{[二〇二　年　　月]},n:18pt,w:"regular",f:zh-sans)
  })}
  set page(..sheet,header:none,footer:none,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  if not blind{
    if p("statement_pdf")!=""{asset("statement_pdf")}
    else{
      v(12mm);cen([诚 信 声 明],n:22pt,f:kai);v(12mm)
      {set text(font:kai,size:15pt);set par(leading:25pt)
      [我声明，所呈交的毕业论文是本人在老师指导下进行的研究工作及取得的研究成果。据我查证，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得其他教育机构的学位或证书而使用过的材料。我承诺，论文中的所有内容均真实、可信。]
      v(16mm);align(right,[毕业论文作者签名：　　　　　签名日期：202　年　月　日])}
    }
    new()
  }
  if "abstract" in slots{
    cen([论文摘要],n:18pt);v(12pt)
    {set text(size:14pt);set par(leading:7pt)
    slots.abstract
    if meta.keywords_list.len()>0{v(14pt);par([关键词：#meta.keywords_list.join("；")])}}
    new()
  }
  if xs.any(h1){
    cen([目  录]);v(8pt)
    show outline.entry:it=>{
      let x=it.element.location()
      link(x,it.indented(it.prefix(),[
        #set text(size:12pt)
        #it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)
        #context numbering("1",..counter(page).at(x))
      ]))
    }
    set par(first-line-indent:0pt,leading:0pt,justify:false)
    outline(title:none,depth:4,indent:1em)
  }
  new()
  let running-title=block(width:100%,inset:(bottom:1pt),stroke:(bottom:.5pt),cen(meta.title,n:9pt,w:"regular"))
  set page(..sheet,header:running-title,header-ascent:10mm,
    footer:context align(right,text(counter(page).display("1"),size:10.5pt)),footer-descent:7.5mm,numbering:none)
  counter(page).update(1)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:12pt,font:face)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:image):it=>align(center,block(width:86%,it))
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(separator:[：])
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:4pt))
  show table:set text(font:face,size:12pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let c=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.caption!=none and f.numbering!=none{
          cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #f.caption.body（续）],n:12pt,w:"regular");v(5pt,weak:false)
        })
        table(columns:(1fr,)*n,
          stroke:(x,y)=>(left:if x>0 and y>0{.45pt}else{none},right:none,top:if y>1{.45pt}else{none},bottom:none),
          table.header(c,table.hline(stroke:.45pt),..h.children,table.hline(stroke:.45pt)),
          ..it.children.slice(1),table.hline(stroke:.45pt))
      }else{it}
    };f
  }
  set math.equation(supplement:[式],number-align:right)
  let chap=counter(heading)
  set figure(numbering:n=>{
    let here-ch=chap.get().at(0,default:1)
    str(here-ch)+"-"+str(n)
  })
  set math.equation(numbering:"(1)")
  for item in xs{
    if h1(item){
      new()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
    }
    item
  }
  if "appendix" in slots{
    let extra=nodes(slots.appendix)
    if extra.any(h1){
      let k=extra.position(h1)
      let prefix=extra.slice(0,k)
      let anchor=if prefix.len()>0 and repr(prefix.last().func())=="context"{(prefix.pop(),)}else{()}
      let ix=0
      for e in anchor+(extra.at(k),)+prefix+extra.slice(k+1){
        if h1(e){
          new();ix+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          let a=heading([附录 #numbering("A",ix)#h(.5em)#text(size:0pt)[ ]#e.body],numbering:none)
          let tag=e.at("label",default:none)
          if tag==none{a}else{[#a#tag]}
        }else{
          let ap=calc.max(ix,1)
          set figure(numbering:n=>numbering("A-1",ap,n))
          e
        }
      }
    }else{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      set figure(numbering:n=>numbering("A-1",1,n))
      part([附录],slots.appendix)
    }
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    part([参考文献],render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:0pt))
  }
  if not blind{part([致谢],slots.at("acknowledgements",default:[]))}
  if p("back_cover_pdf")!=""{new();asset("back_cover_pdf")}
}
