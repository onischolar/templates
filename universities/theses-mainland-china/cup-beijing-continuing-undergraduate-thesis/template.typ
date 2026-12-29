#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

  show:oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let thesis-type=if g("design",default:false){"本科生毕业设计"}else{"本科生毕业论文"}
  let geo=(paper:"a4",margin:30mm)
  let face=latin-sans.slice(0, 3) + zh-serif
  let mid(c,n:15pt,f:zh-sans,w:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    text(font:f,size:n,top-edge:n,weight:w,c)
  })
  let new()=pagebreak(weak:true)
  let leaf(c)=page(..geo,header:none,footer:none,numbering:none,c)
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  leaf({
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    if not blind{
      align(right,[单位代码：11414\ 学　号：#p("student_id")])
      v(22mm);align(center,image("wordmark.jpg",width:112mm))
    }else{v(44mm)}
    v(14mm);mid(thesis-type,n:30pt,f:zh-serif)
    v(1fr)
    let rows=(("题目",meta.title),("学院名称",if blind{""}else{"继续教育学院"}),("专业名称",g("programme")),("学生姓名",names.join("、")),("指导教师",p("advisor")))
    grid(columns:(33mm,1fr),column-gutter:8pt,row-gutter:10pt,align:left+horizon,
      ..rows.map(((k,v))=>(text(k+"：",font:zh-fangsong,size:16pt,weight:"bold"),
        block(width:100%,stroke:(bottom:.4pt),inset:(bottom:3pt),text(v,font:zh-fangsong,size:16pt,weight:"bold")))).flatten())
    v(1fr);mid([提交时间：#p("date")],n:15pt,f:zh-fangsong)
  })
  let mark(c,body:false)=[#metadata((c,body))<cupb-mark>]
  let head=context {
    let q=query(<cupb-mark>).filter(e=>e.location().page()<=here().page()).at(-1,default:none)
    if q==none{return}
    let (title,body)=q.value
    let institutional=if blind{thesis-type}else{"中国石油大学（北京）成人高等教育本科毕业设计（论文）"}
    let h=institutional
    mid(h,n:10.5pt)
  }
  let foot(fmt)=context mid(counter(page).display(fmt),n:10.5pt,f:if fmt=="I"{zh-serif}else{latin-sans},w:"regular")
  set page(..geo,header:head,header-ascent:10mm,footer:foot("I"),footer-descent:10mm,numbering:"I")
  counter(page).update(1)
  let chapter(..a)={
    let ns=a.pos();let l=ns.len();let n=ns.last()
    if l==1{[第#n 章#h(1em)]}
    else if l<=3{[#numbering("1.1",..(if ns.first()==0{ns.slice(1)}else{ns}))#h(1em)]}
    else if l==4{numbering("（1）",n)}
    else if l==5{"①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters().at(n - 1,default:str(n))}
    else{numbering("a.",n)}
  }
  set heading(numbering:chapter)
  show heading:set text(font:latin-sans+zh-sans,size:12pt,top-edge:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show heading:set block(above:9pt,below:0pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:15pt,top-edge:15pt)
  show heading.where(level:1):set block(above:0pt,below:11pt,sticky:true)
  show heading.where(level:2):set text(size:14pt,top-edge:14pt)
  let part(t,c,body:false,owned-heading:false)={
    let slot-nodes=if owned-heading{if c.has("children"){c.children}else{(c,)}}else{()}
    let owned-root=if owned-heading{slot-nodes.position(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))}
    let remaining-slot=if owned-root==none{c}else{(slot-nodes.slice(0,owned-root)+slot-nodes.slice(owned-root+1)).join()}

    new();mark(t,body:body);if owned-root==none{heading(t,numbering:none)}else{{set heading(numbering:none);slot-nodes.at(owned-root)}};remaining-slot
  }
  let kw(label,items,sep)=if items.len()>0{
    v(18pt)
    block({set text(font:zh-sans,weight:"bold",size:12pt);set par(first-line-indent:0pt);[#label#items.join(sep)]})
  }
  if s("abstract")!=[]{part([摘　要],{slots.abstract;kw([关键词：],meta.keywords_list,"；")})}
  let parts(c)=if c.func()==[].func(){c.children}else{(c,)}
  let chap(c)=c.func()==heading and c.at("depth",default:1)==1
  let body=parts(slots.body)
  if body.any(chap){
    new();mark([目　录]);mid([目　录]);v(11pt)
    show outline.entry:set text(font:face,size:12pt,top-edge:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    outline(title:none,depth:3,indent:1em)
  }
  set page(footer:foot("1"),numbering:"1")
  counter(page).update(1)
  let intro=[前　言]
  let fore=s("foreword")
  let opening=s("introduction")
  if fore!=[] and opening!=[]{part(intro,(fore,opening).join(parbreak()),body:true,owned-heading:true)}
  else if fore!=[]{part(intro,fore,body:true)}
  else if opening!=[]{part(intro,opening,body:true,owned-heading:true)}
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:face,size:10.5pt,top-edge:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set figure.caption(separator:h(1em))
  show table:set text(font:face,size:10.5pt,top-edge:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      if f.numbering!=none and h!=none and h.func()==table.header and not t.children.any(c=>c.func()==table.hline){
        let cc=context if here().page()>f.location().page(){
          let n=counter(figure.where(kind:table)).at(f.location()).first()
          block(above:0pt,below:0pt,inset:(bottom:6pt),mid([表 #numbering(f.numbering,n)（续）],n:10.5pt,f:face,w:"regular"))
        }
        table(columns:t.columns,align:t.align,stroke:none,
          table.header(table.cell(colspan:t.columns.len(),inset:0pt,cc),table.hline(stroke:1pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    }
    f
  }
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let nums(c,k,app:false)={
    set figure(numbering:n=>numbering(if app{"A.1"}else{"1.1"},calc.max(k,1),n))
    set math.equation(numbering:n=>[(#numbering(if app{"A-1"}else{"1.1"},calc.max(k,1),n))],supplement:[式])
    c
  }
  let i=0
  let seen=false
  for c in body{
    if chap(c) {
      if seen or fore!=[] or s("introduction")!=[]{new()}
      seen=true
      if c.body in ([绪论],[引言],[前言]) and i==0 and fore==[] and s("introduction")==[]{
        mark(intro,body:true);labeled(heading(intro,numbering:none),target:c.at("label",default:none))
      }else{
        i+=1;mark([第#(i)章　#c.body],body:true);reset();c
      }
    }else{nums(c,i)}
  }
  if s("conclusion")!=[]{part([结　论],s("conclusion"),body:true)}
  if slots.bibliography!=none and slots.bibliography!=[]{
    part([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt),body:true)
  }
  if s("appendix")!=[]{
    let a=parts(slots.appendix)
    if not a.any(chap){part([附录A],nums(slots.appendix,1,app:true),body:true)}
    else{
      let i=0
      let first=a.position(chap)
      for (idx,c) in a.enumerate(){
        if idx < first{continue}
        if chap(c){
          i+=1;reset();let title=[附录#numbering("A",i)　#c.body];new();mark(title,body:true)
          let prefix=if idx==first{a.slice(0,idx)}else{()}
          if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
          let h=heading(title,numbering:none);let tag=c.at("label",default:none);if tag==none{h}else{[#h#tag]}
          nums(prefix.join(),i,app:true)
        }else{nums(c,i,app:true)}
      }
    }
  }
  if not blind and s("acknowledgements")!=[]{part([致　谢],slots.acknowledgements,body:true)}
}
