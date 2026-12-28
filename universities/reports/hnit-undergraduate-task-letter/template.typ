#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:))={
  let m(k)=meta.at(k,default:none)
  let arg(k)=if m(k)==none {""} else {m(k)}
  let s(k)=slots.at(k,default:[])
  let exists(x)=x not in ([], "", none)
  let blind=m("is_blind")==true
  let priv(k)=if blind {""} else {arg(k)}
  let authors=meta.at("authors",default:())
  let name=if blind{""}else if authors!=none and authors.len()>0{authors.map(a=>a.at("name",default:"")).filter(n=>n!="").join("、")}else{arg("author")}
  let cohort=if exists(m("cohort")) {m("cohort")} else {"2027"}
  let bodyfont=latin-serif+zh-serif
  let nil(x)={set par(first-line-indent:0pt,justify:false);x}
  let rule=0.6pt
  let line-prompt(x)=text(font:zh-sans,weight:"bold",x)
  let typed(x)=nil(text(font:bodyfont,x))
  set document(title:arg("title"),author:if name==""{()}else{(name,)})
  set page(paper:"a4",margin:(top:24mm,bottom:23mm,x:23mm),header:none,footer:none)
  set text(font:bodyfont,size:12pt,lang:"zh",top-edge:0.9em,bottom-edge:-0.1em)
  set par(leading:6pt,spacing:6pt,justify:true,first-line-indent:(amount:2em,all:true))
  show raw.where(block:true): oni-raw-block
  set heading(numbering:"1.1")
  show heading:set text(font:zh-sans,size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  show figure:set align(center)
  show figure.caption:set par(first-line-indent:0pt)
  align(center,nil(text(font:zh-sans,size:18pt,weight:"bold",[湖南工学院#cohort 届毕业设计（论文）课题任务书])))
  v(12pt)
  grid(columns:(1fr,1fr),column-gutter:12pt,nil([学院：#priv("school")]),nil([专业：#priv("major")]))
  v(5pt)
  let body=[
    #if exists(s("abstract")){nil([#line-prompt([摘要])]);s("abstract");v(7pt)}
    #if exists(s("abstract-en")){nil([#line-prompt([Abstract])]);s("abstract-en");v(7pt)}
    #s("body")
    #let render-appendix(doc, bare:none, transform:x=>x) = {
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
    #if exists(s("appendix")){render-appendix(s("appendix"), bare:{v(7pt);nil([#line-prompt([附录])])})}
  ]
  let refs=[#if exists(m("readings")){typed(m("readings"))}
    #if exists(s("bibliography")){nil(render-bib(s("bibliography"),size:10.5pt))}]
  let row(label,x,h,filled:true)=(
    table.cell(fill:none,align:center+horizon)[#nil(label)],
    table.cell(colspan:3,align:left+top,breakable:true)[#if filled {x} else {v(h)}])
  table(
    columns:(30mm,1fr,28mm,1fr),align:(center+horizon,left+horizon,center+horizon,left+horizon),
    inset:7pt,stroke:rule,
    nil([指导教师]),typed(priv("advisor")),nil([学生姓名]),typed(name),
    nil([课题名称]),table.cell(colspan:3,typed(arg("title"))),
    ..row([内容及任务],body,105pt,filled:("abstract","abstract-en","body","appendix").any(k=>exists(s(k)))),
    ..row([拟达到的要求或技术指标],typed(arg("requirements")),62pt,filled:exists(m("requirements"))),
    ..row([进度安排],[
      #typed([起止日期#h(1em)#arg("dates")])
      #v(5pt)
      #typed([工作内容#h(1em)#arg("schedule")])
      #if not exists(m("schedule")){v(44pt)}
    ],0pt),
    ..row([主要参考资料],refs,55pt,filled:exists(m("readings")) or exists(s("bibliography"))),
    ..row([教研室意见],typed(priv("department_comment")),65pt,filled:not blind and exists(m("department_comment"))),
  )
}
