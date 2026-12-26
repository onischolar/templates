
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default, render-bib
#let oni-template(meta:(:),slots:(:))={
  let margin=(top:35mm,bottom:26mm,x:27mm)
  let sheet=(paper:"a4",margin:margin)
  let face=latin-serif+zh-serif
  let anonymous=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if anonymous{""}else{g(k)}
  let names=if anonymous{()}else{meta.authors.map(x=>x.name)}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let chapter(..xs)=if xs.pos().len()==1{numbering("I.",..xs.pos())}else{numbering("1.1",..xs.pos())}
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#c],size:n,font:f,weight:w)
  })
  let leaf(c,m:margin)=page(paper:"a4",margin:m,header:none,footer:none,numbering:none,c)
  let new()=pagebreak(weak:true)
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(size:10.5pt,font:face,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:(amount:2em,all:true),leading:11.5pt,spacing:11.5pt,justify:true)
  leaf({
    align(right,block({set par(first-line-indent:0pt);text([班　级：#p("class_name") #linebreak() 学　号：#p("student_id")],size:10.5pt)}))
    v(12mm);align(center,grid(columns:(23.5mm,auto),column-gutter:10pt,align:center+horizon,image("cover-badge.png",width:23.5mm,alt:"Beijing University of Chemical Technology"),cen([北京化工大学],n:35pt,f:zh-kai)))
    v(12pt);cen([毕业设计（论文）],n:35pt,w:"bold")
    v(14pt);line(length:100%,stroke:1.2pt);v(2pt);line(length:100%,stroke:1.2pt)
    v(1fr)
    let rows=(("题　目",meta.title),("专　业",p("major")),("学生姓名",names.join("、")),("指导教师",p("advisor")))
    align(center,block(width:144mm,grid(columns:(31mm,1fr),row-gutter:12pt,align:left+horizon,
      ..rows.map(((k,b))=>(text(k,size:18pt,weight:"bold"),block(width:100%,stroke:(bottom:1pt),inset:(bottom:5pt),cen(b,n:16pt,w:"bold")))).flatten())))
    v(1.3fr);cen(g("date"),n:14pt)
  },m:(top:21mm,bottom:22mm,x:20mm))
  if not anonymous{
    if g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
    else{
      leaf({cen([诚信申明],n:16pt);v(22pt);[本人申明：];parbreak()
        if "declaration" in slots{slots.declaration}else{v(55pt)}
        v(18pt);align(right,[本人签名：　　　　　　年　　月　　日])})
    }
    if g("task_pdf")!=""{oni-embed-pdf-pages(g("task_pdf"))}
  }
  let byline={
    if not anonymous{
      cen([#names.join("、")　#p("class_name")　#p("student_id")],n:10.5pt)
      if p("advisor")!=""{cen([指导教师：#p("advisor")　#p("advisor_rank")],n:10.5pt)}
    }
  }
  let kw(t,k)=if k.len()>0{
    v(7pt);block({set par(first-line-indent:0pt);strong(t);k.map(x=>text(x)).join(h(4em))})
  }
  if "abstract-en" in slots or "abstract" in slots {
    leaf({
      cen(upper(meta.title),n:16pt,f:latin-serif)
      if g("subtitle")!=""{cen(g("subtitle"),n:14pt,f:latin-serif)}
      byline;v(20pt);cen([Abstract],n:10.5pt,f:latin-serif,w:"bold")
      if "abstract-en" in slots{slots.at("abstract-en")}else{slots.abstract}
      kw([Keywords: ],if meta.keywords_en_list.len()>0{meta.keywords_en_list}else{meta.keywords_list})
    })
    if "abstract" in slots and "abstract-en" in slots{
      leaf({cen(g("title_cn"),n:16pt);v(20pt);cen([摘　要],n:10.5pt,w:"bold");slots.abstract;kw([关键词：],meta.keywords_list)})
    }
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:latin-sans+zh-sans,weight:"bold",size:10.5pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    align(left,block(above:if it.numbering==none{3pt}else{22pt},below:22pt,sticky:true,it))
  }
  let body=nodes(slots.body)
  set page(..sheet,header:cen([北京化工大学毕业设计（论文）],n:9pt),
    header-ascent:8.2mm,footer:context cen(counter(page).display("1"),n:10.5pt),footer-descent:5.1mm,numbering:none)
  counter(page).update(1)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show figure.caption:set text(font:latin-serif.slice(0, -2) + zh-sans)
    f
  }
  set table(stroke:(_,y)=>(top:if y==0{1.2pt},bottom:if y==0{.5pt}),align:center+horizon,inset:(x:4pt,y:4pt))
  show table: t=>align(center,block(breakable:true,stroke:(bottom:1.2pt),t))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[Equation],number-align:right)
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
          let h=heading([Appendix #numbering("A",n)　#x.body],numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((n,0))
        }else{x}
      }else{
        let i=calc.max(1,n)
        let f=if appendix{"A1"}else{"1-1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:k=>numbering(f,i,k))
        set math.equation(numbering:k=>[（#numbering(f,i,k)）])
        x
      }
    }
  }
  series(body)
  if slots.bib_entries.len()>0{
    title([Bibliography],{
      render-bib(slots.at("bib_manual", default: none),size:12pt,leading:5pt,entry-spacing:3pt)
      oni-bib-default(entries:slots.bib_entries.filter(e=>e.lang!="zh"),leading:5pt,entry-spacing:3pt)
      oni-bib-default(entries:slots.bib_entries.filter(e=>e.lang=="zh"),leading:5pt,entry-spacing:3pt)
    })
  }else if slots.at("bibliography",default:none) not in (none,[],[ ]){title([Bibliography],render-bib(slots.bibliography,size:12pt,leading:5pt,entry-spacing:3pt))}
  if not anonymous and "acknowledgements" in slots{title([Acknowledgements],slots.acknowledgements)}
  if "appendix" in slots{
    let xs=nodes(slots.appendix)
    if not xs.any(root){title([Appendix],[]);reset();series(xs,appendix:true)}else{
      let first=xs.position(root)
      let prefix=xs.slice(0,first)
      let marker=if prefix.len()>0 and repr(prefix.last().func())=="context"{(prefix.pop(),)}else{()}
      series(marker+(xs.at(first),)+prefix+xs.slice(first+1),appendix:true)
    }
  }
}
