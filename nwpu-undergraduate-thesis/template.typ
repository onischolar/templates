#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let printmode=g("double_sided",default:false)==true
  let face=latin-serif+zh-serif
  let head=latin-serif+zh-sans
  let geo=(x:31.8mm,y:25.4mm)
  let role=[本科毕业设计（论文）]
  let begin=[#metadata(none)<nwpu-content-start>]
  let finish=[#metadata(none)<nwpu-content-end>]
  let occupied(n)={
    let starts=query(<nwpu-content-start>)
    let ends=query(<nwpu-content-end>)
    starts.enumerate().any(((i,a))=>{
      let b=ends.at(i,default:a)
      a.location().page()<=n and n<=b.location().page()
    })
  }
  let split()=if printmode{pagebreak(weak:true,to:"odd")}else{pagebreak(weak:true)}
  let running=context if occupied(here().page()){
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    align(left,box([#h(120pt)#box(baseline:2pt,image("school-name.png",alt:"西北工业大学",width:29.9mm))#h(2pt)#text(role,font:face,size:15.75pt,weight:"bold")]))
    v(2pt)
    line(length:100%,stroke:.7pt)
  }
  let folio(style)=context if occupied(here().page()){
    align(center,text(font:latin-serif,size:9pt,counter(page).display(style)))
  }
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:8pt,spacing:8pt)
  let field(key,val,w:70mm)=grid(columns:(auto,w),column-gutter:3pt,align:(left,center),
    key,block(width:100%,stroke:(bottom:.55pt),inset:(bottom:3pt),val))
  page(paper:"a4",margin:(x:24mm,y:25.4mm),header:none,footer:none,numbering:none,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    align(center,{
      v(22mm)
      [#box(image("school-mark.png",alt:"西北工业大学校徽",width:16.4mm))#h(15pt)#box(baseline:5pt,image("school-name.png",alt:"西北工业大学",width:62.5mm))]
      v(5mm)
      text(role,font:face,size:42pt,weight:"bold")
      v(39mm)
      text(size:16pt,font:head,weight:"bold",field([题　目],meta.title,w:120mm))
      v(14mm)
      set text(font:face,size:14pt)
      field([专业名称],g("major"))
      v(9mm)
      field([学生姓名],names.join("、"))
      v(9mm)
      field([指导教师],if named{g("supervisor")}else{""})
      v(9mm)
      field([毕业时间],g("date_zh"))
    })
  })
  if named and g("task_pdf")!=""{
    let count=int(g("task_page_count",default:1))
    oni-embed-pdf-pages(g("task_pdf"),pages:range(1,count+1))
  }
  set page(paper:"a4",margin:geo,header:running,header-ascent:6mm,footer:folio("I"),footer-descent:8mm,numbering:none)
  split()
  counter(page).update(1)
  let display-title(c,font:head)=block(width:100%,above:24pt,below:20pt,sticky:true,
    align(center,text(c,font:font,size:16pt,weight:"bold")))
  let secname(c,listed:true)=heading(c,numbering:none,outlined:listed)
  show heading: set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show heading.where(level:1):set text(font:head,size:16pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:24pt,below:20pt,sticky:true)
  show heading.where(level:2):set text(font:head,size:14pt,weight:"bold")
  show heading.where(level:2):set block(above:4pt,below:3pt,sticky:true)
  show heading.where(level:3):set text(font:head,size:12pt,weight:"bold")
  show heading.where(level:3):set block(above:5pt,below:2pt,sticky:true)
  show heading.where(level:4):set text(font:face,size:12pt,weight:"regular")
  show heading.where(level:4):set block(above:2pt,below:2pt,sticky:true)
  show heading.where(level:5):set text(font:face,size:12pt,weight:"regular")
  show heading.where(level:5):set block(above:2pt,below:2pt,sticky:true)
  if "abstract" in slots{
    begin
    display-title([摘　要])
    slots.abstract
    if meta.keywords_list.len()>0{
      v(20pt)
      par([#text([关键词：],font:head,weight:"bold")#meta.keywords_list.join("，")])
    }
    finish
    split()
  }
  if "abstract-en" in slots{
    begin
    set text(font:latin-serif,lang:"en")
    display-title([ABSTRACT],font:latin-serif)
    slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{v(20pt);par([*KEY WORDS:* #meta.keywords_en_list.join(", ")])}
    finish
    split()
  }
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.at("depth",default:1)==1 and x.at("outlined",default:true)
  if nodes(slots.body).any(x=>x.func()==heading){
    begin
    display-title([目　录])
    show outline.entry:set text(font:face,size:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    show outline.entry.where(level:1):set text(weight:"bold")
    outline(title:none,depth:3,indent:1em)
    finish
    split()
  }
  set page(footer:folio("1"))
  split()
  counter(page).update(1)
  counter(heading).update(0)
  let series(..nn)={
    let n=nn.pos()
    if n.len()==0{[]}
    else if n.len()==1{[第#numbering("一",n.first())章#h(.6em)]}
    else if n.len() < 4{numbering("1.1",..n)}
    else if n.len()==4{[（#n.last()）]}
    else if n.len()==5{[#n.last()）]}
    else{[#numbering("i",n.last())）]}
  }
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set align(center)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show figure.caption:set text(font:head,size:10.5pt)
    f
  }
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt)
  let reset-floats()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let roles(doc,head-item,ch, mode:"body")={
    let fmt(n)=if mode=="appendix"{[附#n]}else if ch==0{str(n)}else{numbering("1-1",ch,n)}
    show figure.where(kind:image):set figure(supplement:[图],numbering:fmt)
    show figure.where(kind:table):set figure(supplement:[表],numbering:fmt)
    set math.equation(supplement:[式],numbering:n=>[(#fmt(n))],number-align:right)
    begin
    if head-item!=none{head-item}
    let r4=counter("nwpu-run-level-four")
    let r5=counter("nwpu-run-level-five")
    let r6=counter("nwpu-run-level-six")
    r4.update(0);r5.update(0);r6.update(0)
    let carry=false
    for item in nodes(doc){
      if item.func()==heading and item.at("depth",default:1)>=4{
        let level=item.at("depth",default:1)
        if level==4{r5.update(0)}
        if level<=5{r6.update(0)}
        let c=if level==4{r4}else if level==5{r5}else{r6}
        c.step()
        let tag=item.at("label",default:none)
        if tag!=none{[#metadata(none)#tag]}
        let n=if mode=="appendix"{[]}else{
          context c.display(if level==4{"（1）"}else if level==5{"1）"}else{"i）"})
        }
        [#n#item.body#if level>=5{[：]}#h(.4em)]
        carry=true
      }else if not (carry and item.func()==parbreak){
        if item.func()==heading{r4.update(0);r5.update(0);r6.update(0)}
        item
        carry=false
      }
    }
    finish
  }
  let body=nodes(slots.body)
  set heading(numbering:series)
  let pending=()
  let ch=0
  let title-item=none
  for item in body{
    if root(item){
      if pending.len()>0 or title-item!=none{
        roles(pending.join(),title-item,ch)
        split()
      }
      ch+=1
      reset-floats()
      title-item=item
      pending=()
    }else{pending.push(item)}
  }
  roles(pending.join(),title-item,ch)
  let back(t,b)={
    split()
    begin
    secname(t)
    b
    finish
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    back([参考文献],render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt))
  }
  if named and "acknowledgements" in slots{back([致　谢],slots.acknowledgements)}
  if "design-summary" in slots{back([毕业设计小结],slots.at("design-summary"))}
  if "appendix" in slots{
    let app=nodes(slots.appendix)
    let count=app.filter(root).len()
    if count<=1{
      split()
      reset-floats()
      set heading(numbering:none,outlined:false)
      roles(slots.appendix,heading([附　录],numbering:none,outlined:true),0,mode:"appendix")
      return
    }
    let n=0
    let rest=()
    let chapter-title=none
    let out(n,t,fragment)={
      split()
      reset-floats()
      let prefix=if count>1{[附录 #numbering("A",calc.max(1,n))]}else{[附　录]}
      let caption=if t==none{prefix}else{[#prefix#h(1em)#t.body]}
      let mark=heading(caption,numbering:none,outlined:true)
      let target=if t==none{none}else{t.at("label",default:none)}
      let marked=if target==none{mark}else{[#mark#target]}
      set heading(numbering:none,outlined:false)
      roles(fragment.join(),marked,0,mode:"appendix")
    }
    for k in app{
      if root(k){
        if chapter-title!=none{out(n,chapter-title,rest);rest=()}
        n+=1
        chapter-title=k
      }else{rest.push(k)}
    }
    out(n,chapter-title,rest)
  }
}
