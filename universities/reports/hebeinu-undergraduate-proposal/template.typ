#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  let song=latin-serif.slice(0,2)+zh-serif+latin-serif
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let levels(..nn) = {let p=nn.pos();if p.len()==1 {[#p.last().]}
    else if p.len()==2 {[（#numbering("一",p.last())）]} else if p.len()==3 {[#numbering("a",p.last()).]} else {[（#p.last()）]}}
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:28mm,right:25mm,top:23mm,bottom:24mm))
  set text(font:song,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:levels)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  align(center,{
    set par(first-line-indent:0pt,justify:false)
    v(55mm)
    block(text(size:22pt,weight:"bold")[河北北方学院])
    v(9pt)
    block(text(size:22pt,weight:"bold")[本科生毕业论文（设计）开题报告])
    v(10pt)
    [（学 生 填 写）]
    v(66pt)
    let fields=(
      ([论文（设计）题目：],meta.title),
      ([学生姓名：],names.join("、")),
      ([所属学院：],g("department")),
      ([专业班级：],g("group")),
      ([指导教师姓名、职称：],if named {g("supervisor")} else {""}),
      ([校外指导教师姓名、职称：],if named {g("external_supervisor")} else {""}),
    )
    block(width:135mm,grid(columns:(1fr),row-gutter:12pt,..fields.map(f=>
      grid(columns:(auto,1fr),align:(left,left),f.first(),block(width:100%,stroke:(bottom:.6pt),f.last())))))
    v(1fr)
    if g("date")!="" {g("date")} else {[年　　　 月　　　 日]}
    v(16mm)
  })
  pagebreak(weak:true)
  block(stroke:.45pt,inset:8pt, breakable:true,{
  let item(title,key)=if s(key)!=none {heading(level:1,title);s(key)}
  item([选题目的及意义], "research")
  item([研究（设计）的内容、技术路线、研究方法及关键问题], "methods")
  item([进度安排], "timing")
  if s("body")!=none {slots.body}
  if slots.bibliography not in (none,[],[ ]) {
    heading(level:1)[参考文献]
    render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt)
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
  if s("appendix")!=none {render-appendix(slots.appendix, bare:{heading(numbering:none)[附录]})}
  if named {
    heading(level:1)[指导教师意见]
    if s("supervisor-review")!=none {s("supervisor-review")}
    v(12mm)
    align(right,[指导教师（签名）：　　　　　　#parbreak() 年　　　月　　　日])
  }
  })
}
