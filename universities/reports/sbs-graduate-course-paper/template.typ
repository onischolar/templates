#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let authors=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:(x:102pt,y:72pt),header:none,footer:none,numbering:none)
  set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,justify:true,first-line-indent:(amount:2em,all:true))
  set heading(numbering:"1.1.")
  {
    set par(first-line-indent:0pt,justify:false)
    align(center,image("wordmark.png",alt:"上海商学院中英文校名",width:207.6pt));v(34pt)
    align(center,text([研究生课程（论文类）试卷],font:hei,size:24pt,weight:"bold"));v(21pt)
    let year=if m("academic_year")=="" {[　　 / 　　]} else {m("academic_year")}
    let term=if m("semester")=="" {[　　]} else {m("semester")}
    block(inset:(left:50pt),text([#year 学年　#term 学期],font:hei,size:15pt,weight:"bold"))
    v(7pt)
    let safe(k)=if meta.is_blind {""} else {m(k)}
    let labels=("课程名称：","论文题目：","学生姓名：","学　　号：","学　　院：","班　　级：")
    let data=(m("course_name"),meta.title,authors.join("、"),safe("student_id"),safe("college"),safe("student_class"))
    grid(columns:(88pt,1fr),inset:(left:8pt,y:8.5pt),align:left+horizon,
      ..labels.zip(data).map(((a,b))=>(box(text(a,font:hei,size:15pt,weight:"bold")),text(b,size:15pt))).flatten())
    v(16pt)
    table(columns:(1fr,),rows:(47pt,200pt),stroke:.5pt,inset:(x:6pt,y:10pt),align:left+top,
      text([课程（论文）成绩：],font:hei,size:18pt,weight:"bold"),
      text([课程（论文）评分依据（必填）：],font:hei,size:18pt,weight:"bold"))
    pagebreak(weak:true)
    table(columns:(1fr,),rows:(63pt,auto),stroke:.5pt,inset:(x:6pt,y:9pt),align:left+top,
      align(right,block(width:186pt,text([任课教师签字：#linebreak()#v(8pt) 日期：　年　月　日],size:15pt,font:hei,weight:"bold"))),
      [#text([课程（论文）题目：],font:hei,size:18pt,weight:"bold") #text(meta.title,size:15pt)])
  }
  block(stroke:(left:.5pt,right:.5pt,bottom:.5pt),inset:(x:6pt,y:10pt),width:100%,breakable:true,{
    block(inset:0pt,{set par(first-line-indent:0pt); text([内容：],font:hei,size:18pt,weight:"bold")});parbreak()
    slots.body
    if slots.bibliography not in (none,[]) {heading(numbering:none,outlined:false)[参考文献];render-bib(slots.bibliography)}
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
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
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
    if "appendix" in slots {render-appendix(slots.appendix, bare:{heading(numbering:none,outlined:false)[附录]})}
  })
  {
    set par(first-line-indent:0pt,justify:false)
    text([页数不够，可续页],size:10.5pt)
  }
}
