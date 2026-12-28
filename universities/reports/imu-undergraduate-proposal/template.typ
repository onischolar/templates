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
  set page(paper:"a4",margin:(x:29.6mm,top:25mm,bottom:24mm))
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
  align(center,text(size:16pt,weight:"bold")[内蒙古大学本科毕业论文（设计）开题报告记录单])
  v(5mm)
  {
    set par(first-line-indent:0pt,justify:false)
    table(columns:(83pt,81pt,42pt,69pt,70pt,1fr),stroke:.55pt,inset:(x:5pt,y:4pt),align:center+horizon,
      [姓名],names.join("、"),[学号],pr("student_no"),[学院],pr("department"),
      [年级],pr("grade"),[专业],pr("major"),[指导教师],pr("supervisor"),
      [开题时间],table.cell(colspan:5,align:left,g("opening_date")),
      [论文题目],table.cell(colspan:5,align:left,meta.title))
  }
  let info(l,d,min)=table(columns:(83pt,1fr),stroke:.55pt,inset:6pt,
    table.cell(align:center+horizon,{set par(first-line-indent:0pt);text(size:10.5pt,l)}),
    table.cell(align:left+top,breakable:true,if d==none {v(min)} else {context {let h=measure(d,width:331pt).height;d;if h < min {v(min - h)}}}))
  info([选题意义和目标 #linebreak()（150 字以内）],s("purpose"),82pt)
  info([研究综述 #linebreak()（150 字以内）],s("previous-research"),112pt)
  info([研究内容 #linebreak()（400 字以内）],{if s("research")!=none {s("research")};if s("body")!=none {slots.body}},182pt)
  info([主要参考文献 #linebreak()（5–10 条）],bib,97pt)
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
    pagebreak(weak:true)
    let sign(l,d,signer,min)=block(width:100%,stroke:.55pt,inset:6pt,above:0pt,below:0pt,breakable:true,{
      set par(first-line-indent:0pt,justify:false)
      l
      if d!=none {parbreak();d}
      context {
        let used=if d==none {0pt} else {measure(d,width:405pt).height + 5pt}
        v(calc.max(0pt,min - used))
      }
      block(breakable:false,align(right,[#signer：　　　　　　#parbreak() 年　 月　 日]))
    })
    sign([对学生开题情况作出基本评价，并对学生论文（设计）研究综述及研究内容提出改进意见：],
      s("recorder-review"),[记录人],176pt)
    sign([是否同意进入研究撰写阶段：],s("supervisor-review"),[指导教师],139pt)
    sign([开题小组意见：],s("committee-review"),[组长签名],140pt)
  }

}
