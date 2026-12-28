#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=meta.at(k,default:"")
  let pr(k)=if named {g(k)} else {""}
  let s(k)=slots.at(k,default:none)
  let cn=latin-serif.slice(0,2)+zh-serif+latin-serif
  let level(..nn)={let p=nn.pos();if p.len()==1 {[#numbering("一",p.last())、]} else if p.len()==2 {[（#numbering("一",p.last())）]} else if p.len()==3 {[#numbering("a",p.last()).]} else {[（#p.last()）]}}
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:18mm,top:25mm,bottom:24mm))
  set text(font:cn,size:11pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:6pt,spacing:6pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:level)
  show heading: set text(font:cn,size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  let bib=if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    render-bib(slots.bibliography,size:11pt,leading:5pt,entry-spacing:5pt)
  } else {none}
  align(center,text(font:zh-sans+latin-sans,size:16pt)[内蒙古艺术学院本科毕业设计（创作）开题报告])
  v(10mm)
  {
    set par(first-line-indent:0pt,justify:false)
    table(columns:(77pt,75pt,51pt,70pt,55pt,1fr),stroke:.5pt,inset:(x:6pt,y:4pt),
      [学生姓名],names.join("、"),[学号],pr("student_no"),[班级],pr("group"),
      [选题],table.cell(colspan:5,meta.title),
      [指导教师],pr("supervisor"),[职称],pr("supervisor_rank"),[开题时间],g("opening_date"))
  }
  let form(body)=block(width:100%,stroke:.5pt,inset:6pt,above:0pt,below:0pt,breakable:true,body)
  let row(label,d,min) = {
    block({set par(first-line-indent:0pt);label})
    if d==none {v(min)} else {context {let h=measure(d,width:480pt).height;d;if h < min {v(min - h)}}}
  }
  form({
    row([设计（创作）选题意义：],s("purpose"),44pt)
    row([设计（创作）方案的具体内容、完成方案的手段：],{
      if s("methods")!=none {s("methods")};if s("body")!=none {slots.body}
      if bib!=none {parbreak();bib}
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
    },125pt)
    if named {align(right,{set par(first-line-indent:0pt); [学　生：　　　　　　];parbreak();[年　 月　 日]})}
  })
  if named {
    let review(views,body)=if views==none {block(breakable:false,form(body))} else {form(body)}
    review(s("supervisor-review"),{
      row([指导教师对选题的基本评价和改进意见：],s("supervisor-review"),88pt)
      align(right,{set par(first-line-indent:0pt);[指导教师：　　　　　　];parbreak();[年　 月　 日]})
    })
    review(s("department-review"),{
      row([是否同意该学生进入下一阶段工作的意见：],s("department-review"),92pt)
      block(breakable:false,{set par(first-line-indent:0pt,justify:false)
       [指导教师：　　　　 #h(1fr) 系/教研室主任：　　　　]
       parbreak()
       [年　　月　　日 #h(1fr) 年　　月　　日]})
    })
  }

}
