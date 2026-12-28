#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let p(k)=if blind{""}else{g(k)}
  let q(k)=slots.at(k,default:[])
  let face=latin-serif+zh-serif
  let hei=zh-strong
  let kai=zh-kai
  let fa=zh-fangsong
  let sheet=(paper:"a4",margin:(left:30mm,right:25mm,top:30mm,bottom:25mm),header:none,footer:none,numbering:none)
  let paint(c,n:12pt,f:face,w:"regular",l:19pt,i:0pt)={
    set text(font:f,size:n,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(leading:l - n,spacing:l - n,first-line-indent:i,justify:false)
    c
  }
  let ce(c,..a)=align(center,paint(c,..a))
  let np()=pagebreak(weak:true)
  let leaf(c)=page(..sheet,c)
  let blank(v)=if v==""{[]}else{v}
  let line-field(c,n:55mm)=block(width:n,stroke:(bottom:.5pt),below:0pt,inset:(bottom:2pt),paint(c,n:14pt,l:19pt))
  let form-fields(rows,w:112mm,gap:13pt)=align(center,grid(columns:(auto,w),align:(left+bottom,left+bottom),
    column-gutter:5mm,row-gutter:gap,..rows.map(((label,value))=>(paint(label,n:14pt,l:19pt),line-field(value,n:w))).flatten()))
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:19pt - 12pt,spacing:19pt - 12pt,justify:true)
  leaf({
    v(7pt);ce([西 安 邮 电 大 学],n:22pt,f:hei,w:"bold",l:30pt)
    v(11pt);ce([继 续 教 育 学 院],n:22pt,f:hei,w:"bold",l:30pt)
    v(46pt);ce([毕 业 设 计（论 文）],n:26pt,f:hei,w:"bold",l:35pt)
    v(64pt);align(center,grid(columns:(19mm,84mm),column-gutter:2mm,align:left+bottom,
      paint([题目：],n:15pt,w:"bold",l:20pt),
      block(width:84mm,stroke:(bottom:.65pt),inset:(bottom:2pt),paint(meta.title,n:15pt,w:"bold",l:20pt))))
    v(38pt);form-fields((([专　　业：],g("major")),([年　　级：],p("year")),([教 学 点：],p("campus")),
      ([学生姓名：],names.join("、")),([学　　号：],p("student_id"))),w:49mm,gap:20pt)
    v(37pt);ce(p("date"),n:15pt,w:"bold",l:20pt)

  })

  let body=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
  let has-head=body.any(x=>x.func()==heading and x.depth==1)
  let header={ce(meta.title,n:10.5pt,f:kai,l:15pt);v(3pt);line(length:100%,stroke:.9pt);v(1.5pt);line(length:100%,stroke:.45pt)}
  let folio(n)=ce(n,n:10.5pt,l:14pt)
  let front-foot=context folio(counter(page).display("I"))
  let front-sheet=(..sheet,header:none,footer:front-foot,header-ascent:3mm,footer-descent:10mm)
  let body-sheet=(..sheet,header:header,footer:context folio(counter(page).display("1")),header-ascent:3mm,footer-descent:10mm)
  let mark(..x)={
    let a=x.pos()
    a.map(str).join(".")
  }
  set heading(numbering:mark)
  show heading:it=>{
    let v=calc.min(it.level,4)
    let sz=(16pt,14pt,12pt,12pt).at(v - 1)
    let font=(hei,hei,hei,hei).at(v - 1)
    let weight=if v<=4{"bold"}else{"regular"}
    let num=context if it.numbering!=none{[#counter(heading).display(it.numbering) #h(.38em)]}
    let label=paint([#num#it.body],n:sz,f:font,w:weight,l:calc.max(20pt,sz + 2pt))
    block(width:100%,above:(38pt,19pt,9.5pt,5pt).at(v - 1),below:(19pt,9.5pt,0pt,4.5pt).at(v - 1),sticky:true,
      if v==1 and true{align(center,label)}else{label})
  }
  let abstract(en)={
    let sl=if en{"abstract-en"}else{"abstract"}
    if q(sl)!=[]{
      np()
      ce(if en{[ABSTRACT]}else{[摘要]},n:16pt,f:if en{latin-serif}else{hei},w:"bold",l:24pt)
      v(16pt)
      {set text(font:if en{latin-serif}else{face});q(sl)}
      let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
      if kw.len()>0{v(12pt);{set par(first-line-indent:0pt);[#text(if en{[Keywords: ]}else{[关键词：]},weight:"bold")#kw.join(if en{"; "}else{"；"})]}}

    }
  }
  let make-toc()=if has-head{
    np()
    ce([目  录],n:14pt,w:"bold",f:hei,l:24pt)
    v(18pt)
    block({
      set text(font:face,size:12pt)
      set par(first-line-indent:0pt,leading:19pt - 12pt,spacing:19pt - 12pt)
      outline(title:none,depth:3,indent:2em)
    })
  }
  np()
  set page(..front-sheet)
  counter(page).update(1)
  np()
  ce([西安邮电大学继续教育学院],n:22pt,f:hei,w:"bold",l:28pt)
  v(45pt);ce(meta.title,n:22pt,f:hei,w:"bold",l:30pt);v(37pt)
  form-fields((([学生姓名：],names.join("、")),([学　　号：],p("student_id")),([教学点：],p("campus")),
    ([专　　业：],g("major")),([班　　级：],p("class_name")),([提交日期：],p("date"))),w:92mm,gap:13pt)
  np()
  ce([西安邮电大学],n:22pt,f:hei,w:"bold",l:29pt)
  ce([继续教育学院],n:22pt,f:hei,w:"bold",l:29pt);v(26pt)
  ce([毕业设计（论文）计划、任务书],n:19pt,f:hei,w:"bold",l:26pt);v(25pt)
  heading(level:2,numbering:none,outlined:false,[任务与要求]);q("assignment")
  heading(level:2,numbering:none,outlined:false,[主要参考书目（资料）]);q("assignment-materials")
  heading(level:2,numbering:none,outlined:false,[工作进程]);q("timeline")
  if g("start_date")!="" or g("finish_date")!=""{v(16pt);[开始日期：#p("start_date")　完成日期：#p("finish_date")]}
  np()
  set page(..front-sheet,header:header)
  abstract(false);make-toc()

  np()
  set page(..body-sheet)
  counter(page).update(1)

  set figure.caption(separator:h(1em))
  show figure.caption:set text(size:10.5pt,font:face)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show math.equation.where(block:true):set math.equation(numbering:"（1）",number-align:right)
  show footnote.entry:set text(size:9pt,font:face)
  show table:t=>{
    set text(size:10.5pt)
    let hd=t.children.at(0,default:none)
    if hd!=none and hd.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,inset:(x:3pt,y:4pt),stroke:none,
        table.header(table.hline(stroke:1pt),..hd.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  let ch=0
  for c in body{
    if c.func()==heading and c.depth==1{
      np();ch+=1
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      c
    }else{
      let no=calc.max(ch,1)
      show figure.where(kind:image):set figure(numbering:n=>[#no.#n])
      show figure.where(kind:table):set figure(numbering:n=>[#no.#n])
      show math.equation.where(block:true):set math.equation(numbering:n=>[（#no.#n）])
      c
    }
  }
  let chapter(c)={np();heading(c,numbering:none)}
  let refs()=if q("bibliography") not in ([],none){
    chapter([参考文献])
    render-bib(slots.bibliography,size:12pt,leading:19pt - 12pt,entry-spacing:19pt - 12pt)
  }
  let acknowledgements()=if not blind and q("acknowledgements")!=[]{
    chapter([致  谢]);slots.acknowledgements
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      show math.equation.where(block:true):set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  let appendix()=if q("appendix")not in (none,[],[ ]){pagebreak(weak:true);render-appendix(q("appendix"), bare:{chapter([附录])})}
  refs();acknowledgements();appendix()
}
