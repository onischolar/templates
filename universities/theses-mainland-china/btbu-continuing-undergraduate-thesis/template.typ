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
  let sheet=(paper:"a4",margin:(left:31.75mm,right:31.75mm,top:25.4mm,bottom:25.4mm),header:none,footer:none,numbering:none)
  let paint(c,n:12pt,f:face,w:"regular",l:17pt,i:0pt)={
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
  set par(first-line-indent:(amount:2em,all:true),leading:17pt - 12pt,spacing:17pt - 12pt,justify:true)
  leaf({
    v(60pt)
    ce([北京工商大学],n:42pt,f:kai,l:55pt);v(89pt)
    ce([毕 业 论 文],n:50pt,f:hei,w:"bold",l:60pt)
    v(108pt)
    ce([#text([题目：],size:24pt)#meta.title],n:22pt,f:hei,w:"bold",l:27pt)
    if g("subtitle")!=""{ce([——#g("subtitle")],n:14pt,f:hei,w:"bold",l:20pt)}
    v(56pt)
    form-fields((([系　　别：],[继续教育学院]),([专　　业：],g("major")),([班　　级：],p("class_name")),
      ([姓　　名：],names.join("、")),([学　　号：],p("student_id")),([完成日期：],p("date"))),
      w:85mm,gap:8pt)
  })
  if not blind{leaf({
    v(30pt);ce([论文评定表],n:22pt,f:hei,w:"bold",l:30pt);v(22pt)
    block(width:100%,height:177mm,stroke:.65pt,inset:9pt,{
      [指导老师评语：];v(8pt);q("advisor-opinion");v(1fr)
      [成绩： #p("teacher_grade")];v(11pt)
      align(right,[指导老师（签字）：　　　　　　　　　　]);v(11pt)
      align(right,[年　　　月　　　日])
    })
  })}
  let body=if slots.body.func()==[].func(){slots.body.children}else{(slots.body,)}
  let has-head=body.any(x=>x.func()==heading and x.depth==1)
  let header=none
  let folio(n)=ce(n,n:10.5pt,l:14pt)
  let front-foot=context folio(counter(page).display("1"))
  let front-sheet=(..sheet,header:none,footer:front-foot,header-ascent:8mm,footer-descent:10mm)
  let body-sheet=(..sheet,header:header,footer:context folio(counter(page).display("1")),header-ascent:8mm,footer-descent:10mm)
  let mark(..x)={
    let a=x.pos()
    numbering(("一、","（一）","1.","（1）").at(calc.min(a.len(),4)-1),a.last())
  }
  set heading(numbering:mark)
  show heading:it=>{
    let v=calc.min(it.level,4)
    let sz=(16pt,12pt,12pt,12pt).at(v - 1)
    let font=(face,face,face,face).at(v - 1)
    let weight=if v<=2{"bold"}else{"regular"}
    let num=context if it.numbering!=none{[#counter(heading).display(it.numbering) #h(.38em)]}
    let label=paint([#num#it.body],n:sz,f:font,w:weight,l:calc.max(20pt,sz + 2pt))
    block(width:100%,above:(20pt,8pt,7pt,6pt).at(v - 1),below:(20pt,8pt,7pt,6pt).at(v - 1),sticky:true,
      if v==1 and true{align(center,label)}else{label})
  }
  let abstract(en)={
    let sl=if en{"abstract-en"}else{"abstract"}
    if q(sl)!=[]{
      np()
      ce(if en{[ABSTRACT]}else{[摘要]},n:16pt,f:if en{latin-serif}else{face},w:"bold",l:24pt)
      v(16pt)
      {set text(font:if en{latin-serif}else{face});q(sl)}
      let kw=if en{meta.keywords_en_list}else{meta.keywords_list}
      if kw.len()>0{v(12pt);{set par(first-line-indent:0pt);[#text(if en{[Keywords: ]}else{[关键词：]},weight:"bold")#kw.join(if en{"; "}else{"；"})]}}

    }
  }
  let make-toc()=if has-head{
    np()
    ce([目  录],n:16pt,w:"bold",f:face,l:24pt)
    v(18pt)
    block({
      set text(font:face,size:12pt)
      set par(first-line-indent:0pt,leading:17pt - 12pt,spacing:17pt - 12pt)
      outline(title:none,depth:3,indent:2em)
    })
  }
  np()
  set page(..front-sheet)
  counter(page).update(1)
  abstract(false);make-toc()
  np()
  set page(..body-sheet)
  counter(page).update(if blind{4}else{5})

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
  for c in body{if c.func()==heading and c.depth==1{np()};c}
  let chapter(c)={np();heading(c,numbering:none)}
  let refs()=if q("bibliography") not in ([],none){
    chapter([参考文献及引用资料])
    render-bib(slots.bibliography,size:12pt,leading:17pt - 12pt,entry-spacing:17pt - 12pt)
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
  refs();appendix()
}
