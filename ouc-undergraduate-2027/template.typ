#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let m=(left:25mm,right:25mm,top:25mm,bottom:25mm)
  let new()=pagebreak(weak:true)
  let mid(c,n:16pt,w:"regular",f:zh-sans)={
    set text(font:f,size:n,weight:w,top-edge:n,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(6pt,24pt - n),spacing:0pt,justify:false)
    align(center,c)
  }
  set document(title:meta.title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12pt,spacing:12pt,justify:true)
  page(paper:"a4",margin:m,header:none,footer:none,numbering:none,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    v(22pt)
    pad(left:23.6pt,right:23.8pt,grid(columns:(1fr,37.05mm),column-gutter:8pt,align:left+top,
      text(font:zh-serif,size:9pt,weight:"bold",{
        grid(columns:(33pt,78pt,28pt,1fr),column-gutter:2.5pt,row-gutter:9pt,
          [分类号],block(width:100%,stroke:(bottom:.6pt),[#g("classification")]),
          [密级],block(width:100%,stroke:(bottom:.6pt),[#g("security")]),
          [UDC],block(width:100%,stroke:(bottom:.6pt),[#g("udc")]))
      }),image("assets/ouc-seal.jpeg",width:37.05mm)))
    v(.90fr)
    mid([本 科 毕 业 论 文（设计）],n:36pt,w:"bold",f:zh-serif)
    v(.83fr)
    text(font:zh-sans,size:26pt,top-edge:26pt,bottom-edge:0pt,{
      set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
      block(meta.title)
    })
    v(.93fr)
    if not blind{
      let line-field(value)=block(width:100%,stroke:(bottom:.7pt),inset:(bottom:3pt),[#value])
      let items=(([指导教师],g("advisor")),([学部、学院（中心）],g("school")),
        ([年级专业],g("major_cohort")),([论文答辩日期],g("defended")))
      set text(font:zh-sans,size:14pt,top-edge:14pt,bottom-edge:0pt)
      pad(left:78.6pt,{
        if names.len()>0 or g("student_id")!=""{
          grid(columns:(63pt,1fr,33pt,83pt),column-gutter:6pt,align:left+horizon,
            if names.len()>0{[学生姓名]},line-field(names.join("、")),
            if g("student_id")!=""{[学号]},line-field(g("student_id")))
          v(11pt)
        }
        grid(columns:(122pt,1fr),row-gutter:12pt,column-gutter:5pt,align:left+horizon,
          ..items.filter(x=>x.last()!="").map(((key,value))=>(key,line-field(value))).flatten())
      })
    }
    v(.92fr)
    mid([中 国 海 洋 大 学],n:18pt)
    v(.15fr)
  })
  set page(paper:"a4",margin:m,header:none,numbering:"1",
    footer:context align(center,text(counter(page).display("1"),font:latin-serif,size:9pt)),footer-descent:26pt)
  counter(page).update(1)
  let kws(tag,words,f:zh-sans,n:12pt)=if words.len()>0{
    block(above:12pt,{set text(font:f,size:n);set par(first-line-indent:0pt,leading:12pt);strong(tag);words.join("；")})
  }
  if "abstract" in slots{
    mid(meta.title)
    v(12pt)
    mid([摘　　　要])
    v(12pt)
    slots.abstract
    kws([关键词：],meta.keywords_list)
  }
  if "abstract-en" in slots{
    new()
    if g("title_en")!=""{mid(g("title_en"));v(12pt)}
    mid([Abstract])
    v(12pt)
    set text(font:latin-serif,size:14pt,lang:"en",top-edge:14pt,bottom-edge:0pt)
    set par(leading:10pt,spacing:10pt)
    slots.at("abstract-en")
    kws([Key Words: ],meta.keywords_en_list,f:latin-serif,n:14pt)
  }
  let parts(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.at("depth",default:1)==1 and x.at("outlined",default:true)
  let nodes=parts(slots.body)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-sans,size:14pt,top-edge:14pt,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:10pt,spacing:0pt,justify:false)
  show heading:set block(sticky:true,above:10pt,below:10pt)
  show heading.where(level:1):set text(size:16pt,top-edge:16pt)
  if nodes.any(root) or "abstract" in slots{
    new()
    mid([目　　　录])
    v(12pt)
    show outline.entry:it=>link(it.element.location(),block(below:if it.level==1{10pt}else{12pt},{
      set text(font:zh-serif,size:if it.level==1{14pt}else{12pt})
      set par(first-line-indent:0pt,leading:12pt,spacing:0pt,justify:false)
      it.indented(it.prefix(),[#it.body()#h(.2em)#box(width:1fr,it.fill)#h(.2em)#it.page()])
    }))
    outline(title:none,depth:3,indent:1.2em)
    new()
  }
  set page(header:mid(meta.title,n:9pt,f:zh-serif),header-ascent:20pt)
  show ref:it=>{
    let x=it.element
    if x!=none and x.func()==heading and x.numbering==none{link(x.location(),x.body)}else{it}
  }
  show super:it=>{
    let b=it.body
    let raw=b.at("children",default:(b,)).map(x=>x.at("text",default:"")).join()
    let m=raw.match(regex("^\\[([0-9]+):([0-9]+(?:[-–][0-9]+)?)\\]$"))
    if m==none{it}else{super("["+m.captures.first()+"]"+m.captures.last())}
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
  show table:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:3pt))
  show figure.where(kind:table):f=>context{
    let token=("ouc-table-start",f.location())
    show figure.caption.where(position:top):cap=>block(width:100%,sticky:true,{metadata(token);cap})
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and f.numbering!=none and not t.children.any(x=>x.func()==table.hline){
        let repeat=context{
          let anchor=query(metadata).find(x=>x.value==token)
          if anchor!=none and here().page()>anchor.location().page(){let n=counter(figure.where(kind:table)).at(f.location()).at(0,default:1);align(right,text([续表 #numbering(f.numbering,n)],size:10.5pt));v(4pt)}
        }
        table(columns:t.columns,align:t.align,table.header(table.cell(colspan:t.columns.len(),stroke:none,inset:0pt,repeat),table.hline(stroke:1pt),
          ..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    }
    f
  }
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let serial(x,k,pat)={
    set figure(numbering:n=>numbering(pat,k,n))
    set math.equation(numbering:n=>text(font:latin-serif,size:10.5pt,"("+numbering(pat,k,n)+")"),supplement:[式])
    x
  }
  let k=0
  for x in nodes{
    if root(x){k+=1;reset();x}else{serial(x,calc.max(1,k),"1-1")}
  }
  let end-piece(t,c)={
    new()
    show heading.where(level:1):set text(size:15pt,top-edge:15pt)
    show heading.where(level:1):set align(center)
    heading(t,numbering:none)
    c
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    end-piece([参考文献],render-bib(slots.bibliography,size:12pt,leading:12pt,entry-spacing:12pt))
  }
  if not blind and "acknowledgements" in slots{end-piece([致　谢],slots.acknowledgements)}
  if "appendix" in slots{
    let n=0
    let items=parts(slots.appendix)
    let app(i,title,tag:none)={
      new();reset()
      let h=heading(if title==none{[附录 #numbering("A",i)]}else{[附录 #numbering("A",i)　#title]},numbering:none)
      if tag==none{h}else{[#h#tag]}
    }
    let k=items.position(root);let prefix=if k!=none and k>0{items.slice(0,k)}else{()}
    let anchor=prefix.last(default:none);let anchored=anchor!=none and anchor.func()==(context {}).func()
    if anchored{anchor}
    if k==none{n=1;app(n,none)}
    for x in (if k!=none{items.slice(k)}else{items}){
      if root(x){n+=1;app(n,x.body,tag:x.at("label",default:none));if n==1{for q in (if anchored{prefix.slice(0,-1)}else{prefix}){serial(q,1,"A-1")}}}
      else{serial(x,calc.max(1,n),"A-1")}
    }
  }
}
