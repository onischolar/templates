#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  let song=latin-serif.slice(0,2)+zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let s(k)=slots.at(k,default:none)
  let g(k)=if named {meta.at(k,default:"")} else {""}
  let levels(..nn) = {let p=nn.pos();if p.len()==1 { [#numbering("一",p.last())、] }
    else if p.len()==2 {[（#numbering("一",p.last())）]} else if p.len()==3 {[#p.last().]} else {[（#p.last()）]}}
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:28.8mm,top:25.9mm,bottom:28.3mm))
  set text(font:song,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:5pt,spacing:5pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:levels)
  show heading: set text(font:hei,size:11pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  align(center,text(font:hei,size:16pt,weight:"bold")[北京师范大学本科生毕业论文（设计）开题报告])
  v(9mm)
  let c(a)=table.cell(align:center+horizon,a)
  let merge(n,body)=table.cell(colspan:n,align:left+horizon,body)
  {
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    table(columns:(79pt,57pt,77pt,75pt,70pt,1fr),
      stroke:.42pt,inset:(x:5pt,top:2pt,bottom:6pt),
      c([学生姓名]),merge(2,names.join("、")),c([学　号]),merge(2,g("student_no")),
      c([所在部院系]),merge(2,g("department")),c([专　业]),merge(2,g("major")),
      c([指导教师姓名]),g("supervisor"),c([指导教师职称]),g("supervisor_rank"),c([指导教师单位]),g("supervisor_unit"),
      c([毕业论文题目]),merge(5,meta.title),table.cell(colspan:6,align:center)[开　题　报　告　内　容])
  }
  let within(d,min) = if d==none {v(min - 12pt)} else {context {
    let natural=measure(d,width:337pt).height
    d
    if natural < min - 12pt {v(min - 12pt - natural)}
  }}
  let area(label,data,min,prose:false) = table(
    columns:(79pt,1fr),stroke:.42pt,inset:(x:6pt,y:0pt),
    table.cell(align:left+horizon,block(above:0pt,below:0pt,inset:(y:3pt),{set par(first-line-indent:0pt,leading:4pt,spacing:4pt);label})),
    table.cell(align:left+top,breakable:true,block(inset:(y:6pt),above:0pt,below:0pt,
      {
        if prose {
          set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
          within(data,min)
        } else {within(data,min)}
      })))
  area([选题依据及研究内容（国内、外研究现状，初步设想及突破点；研究目标、预期成果，及可行性论述等）],if s("research")==none {s("body")} else {s("research")},247pt,prose:true)
  area([理论和实践意义],s("significance"),132pt,prose:true)
  area([论文撰写过程中拟采取的方法和手段],s("methods"),149pt,prose:true)
  if s("research")!=none and s("body")!=none { slots.body }
  area([论文撰写提纲],s("planned-outline"),80pt,prose:true)
  area([计划进度及其内容],s("timing"),80pt,prose:true)
  let bib=if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:5pt)
  } else {none}
  area([参考文献],bib,110pt)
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
  if s("appendix")!=none {render-appendix(slots.appendix)}
  if named {
    area([教师指导意见（针对选题、研究方法、计划进度等的意见和建议）],{
      set par(first-line-indent:0pt)
      [意见：]
      if s("supervisor-review")!=none {s("supervisor-review")} else {v(22pt)}
      [是否同意开题：　　　　　　（是、否）]
      parbreak()
      [指导教师签字：　　　　　　#h(1fr)20　年　　月　　日]
    },90pt)
    area([部院系意见],{
      set par(first-line-indent:0pt)
      if s("department-review")!=none {s("department-review")} else {v(20pt)}
      [部院系毕业论文工作小组负责人（单位公章）：]
      parbreak();align(right,[20　年　　月　　日])
    },70pt)
  }
}
