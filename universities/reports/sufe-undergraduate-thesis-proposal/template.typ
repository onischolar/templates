#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let take(k)=slots.at(k,default:[])
  let title=[本科生毕业论文开题报告表]
  let params=(paper:"a4",margin:(x:89.9pt,y:72pt),numbering:none,header:block(above:0pt,below:0pt,{v(13pt);text(title,size:9pt);v(3pt);line(length:100%,stroke:.6pt)}),header-ascent:16%)
  set document(title:meta.title,author:names)
  set text(font:(..zh-serif,..latin-serif),lang:"zh",size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:5.1pt,spacing:5.1pt,justify:false)
  set heading(numbering:"1.1")
  show heading: it=>block(above:9pt,below:5pt,sticky:true,it)
  if not blind{
    page(..params,{
      v(69pt)
      align(center,text([上 海 财 经 大 学],font:zh-sans,size:18pt,tracking:1.1pt,weight:"bold"))
      v(32pt)
      align(center,text([本 科 生 毕 业 论 文 开 题 报 告 表],font:zh-sans,size:18pt,tracking:1.5pt,weight:"bold"))
      v(156pt)
      let lines=(("姓　　名：",names.join("、")),("学　　号：",g("student_id")),("专　　业：",g("major")),("学　　院：",g("college")),("指导教师：",g("advisor")))
      pad(left:73.5pt,right:42pt,grid(columns:(82pt,1fr),rows:auto,inset:(bottom:21.8pt),align:left+top,
        ..lines.map(((label,value))=>(text(label,size:16pt),text(value,size:16pt))).flatten()))
      v(1fr)
      align(right,pad(right:79pt,text(if g("date")==""{[　　年　　月　　日填写]}else{[#g("date") 填写]},size:16pt)))
      v(68pt)
    })
  }
  set page(..params,footer:context align(center,text(counter(page).display(),size:9pt)),footer-descent:4%)
  show footnote.entry: it => block(breakable:true,inset:(bottom:12pt),it)
  counter(page).update(1)
  let vocal(label,gap:0pt)=align(center+horizon,stack(dir:ttb,spacing:gap,..label.clusters().map(x=>text(x))))
  let rowcells(label,c,h,gap:5pt)=(table.cell(inset:(x:2pt,y:5pt),align:center+horizon,breakable:true,vocal(label,gap:gap)),
    table.cell(inset:(x:6pt,y:8pt),align:left+top,breakable:true,block(width:100%,breakable:true,above:0pt,below:0pt,{c;if c==[]{v(h)}})))
  let row(label,c,h,gap:5pt)=table(columns:(29pt,1fr),stroke:.55pt,inset:0pt,..rowcells(label,c,h,gap:gap))
  table(columns:(29pt,1fr),stroke:.55pt,inset:0pt,
    ..rowcells("论文题目",align(center,text(meta.title,size:12pt)),0pt,gap:14pt),
    ..rowcells("论文选题意义",take("rationale"),516pt,gap:20.7pt))
  pagebreak(weak:true)
  row("研究内容范围",{slots.body;let render-appendix(doc, bare:none, transform:x=>x) = {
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
  if "appendix" in slots{v(8pt);render-appendix(slots.appendix)}},0pt,gap:11pt)
  row("查阅主要文献",{
    if slots.bibliography not in (none,[]){render-bib(slots.bibliography)}else{v(172pt)}
  },0pt,gap:8pt)
  pagebreak(weak:true)
  let plan=g("schedule").split("\n").filter(x=>x!="").map(x=>x.replace("；",";").split(";"))
  row("进度安排",table(columns:(48pt,1fr,71pt,55pt),rows:25pt,align:center+horizon,stroke:.45pt,inset:4pt,
    table.header([序号],[论文各阶段名称],[日期],[备注]),
    ..range(calc.max(9,plan.len())).map(i=>{
      let a=plan.at(i,default:())
      (if a.len()>0{str(i+1)}else{[]},a.at(0,default:[]),a.at(1,default:[]),a.at(2,default:[]))
    }).flatten()),0pt)
  row("目前进展情况",{
    take("progress");v(114pt)
    if not blind{align(right,[学生签名：　　　　　　　　#linebreak()年　　月　　日])}
  },0pt)
  if not blind{
    pagebreak(weak:true)
    row("是否同意该生进入论文工作阶段",{
      take("advisor-opinion");v(100pt);align(right,[导师：　　　　　　　　　#linebreak()年　　月　　日])
    },0pt,gap:1pt)
    v(14pt)
    [注：本表由学生填写，经指导教师和学院相关负责人审阅后，由各学院备案。]
  }
}
