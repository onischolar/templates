#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let pr(k)=if named {str(meta.at(k,default:""))} else {""}
  let s(k)=slots.at(k,default:none)
  let song=zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:24mm,top:45mm,bottom:29mm))
  set text(font:song,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:true)
  set heading(numbering:"1.1")
  show heading: set text(font:hei,size:10.5pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  align(center,text(size:15pt,weight:"bold")[青岛科技大学本科毕业设计（论文）开题报告])
  v(5pt)
  {
    set par(justify:false)
    table(columns:(38mm,1.3fr,22mm,1.6fr),stroke:.5pt,inset:(x:4pt,y:13pt),align:left+horizon,
      [毕业设计（论文）题目],table.cell(colspan:3,meta.title),
      [学院（校区）],pr("college"),[指导老师],pr("supervisor"),
      [专　业],pr("major"),[班　级],pr("class_group"),
      [学生学号],pr("student_no"),[学生姓名],names.join("、"))
  }
  let field(t,d,fill:none,sign:none,reserve:false)=block(width:100%,breakable:true,stroke:.5pt,inset:5pt,above:0pt,below:0pt,{
    block(sticky:true,breakable:false,strong(t))
    if d==none {if fill!=none {v(fill)}} else if reserve and fill!=none {
      context {let h=measure(d,width:162mm - 10pt).height;d;if h < fill {v(fill - h)}}
    } else {d}
    if sign!=none {v(6pt);align(right,block(breakable:false,text(size:10.5pt,sign)))}
  })
  let structured=("rationale","research","methods","schedule").any(k=>s(k)!=none)
  field([目前国内外研究进展概述（或立题依据）：],if structured {s("rationale")} else {s("body")},fill:45mm,reserve:structured)
  field([主要研究内容：],s("research"),fill:44mm,reserve:structured)
  if structured {pagebreak(weak:true)}
  field([毕业设计（论文）的设计方案及思路：],s("methods"),fill:34mm,reserve:structured)
  field([毕业设计（论文）工作计划安排：],s("schedule"),fill:35mm,reserve:structured)
  if structured and s("body")!=none {s("body")}
  if slots.at("bibliography",default:none) not in (none,[]) {
    field([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:4pt,entry-spacing:4pt))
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
  if s("appendix")!=none {render-appendix(s("appendix"))}
  if named {
    field([指导教师意见：],s("supervisor-review"),fill:19mm,sign:[指导教师签名：　　　　　])
    field([系（或教研室）审核意见：],s("division-review"),fill:20mm,sign:[系（或教研室）主任签字：　　　　　#parbreak() 年　 月　 日])
    field([学院审核意见：],s("school-review"),fill:20mm,sign:[学院分管领导签字：　　　　　#parbreak() 年　 月　 日])
  }
}
