#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let val(k)=if named {meta.at(k,default:"")} else {""}
  let s(k)=slots.at(k,default:none)
  let face=zh-serif+latin-serif
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:20mm,y:25mm),header:none,footer-descent:6.4pt,
    footer:context align(center,text(font:latin-serif,size:12pt,counter(page).display("1"))))
  show footnote.entry:it=>pad(bottom:8pt,it)
  set text(font:face,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:7pt,spacing:7pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:7pt,below:4pt,sticky:true)
  show heading: set par(first-line-indent:0pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:table): set figure(supplement:[表])
  show figure.where(kind:image): set figure(supplement:[图])
  let cell(title,contents,minimum)=block(width:100%,stroke:.6pt,inset:4pt,above:0pt,below:0pt,breakable:true,{
    block(above:0pt,below:5pt,sticky:true,{set par(first-line-indent:0pt);text(title,weight:"bold")})
    block(height:auto,above:0pt,below:0pt,contents)
    if contents==none and minimum>0pt {v(minimum)}
  })
  {
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    v(58pt)
    align(center,text(font:zh-kai,size:28pt,[上 海 政 法 学 院]))
    v(59.5pt); align(center,text(font:zh-kai,weight:"bold",size:28pt,[本 科 毕 业 论 文]))
    v(59.5pt); align(center,text(font:zh-kai,weight:"bold",size:28pt,[开 题 报 告]))
    v(118pt)
    let labels=([论文题目],[二级学院],[专业班级],[学生姓名],[学　　号],[指导教师],[填表日期])
    let values=(meta.title,val("college"),val("class_name"),names.join("、"),val("student_id"),val("supervisor"),val("form_date"))
    text(font:zh-kai,size:18pt,weight:"bold",align(center,grid(columns:(83pt,310pt),row-gutter:11pt,column-gutter:6pt,
      align:(left+top,left+top),
      ..labels.zip(values).map(((key,value))=>(key,block(width:100%,inset:(bottom:1pt),stroke:(bottom:.6pt),value))).flatten())))
  }
  if s("body")!=none {
    pagebreak(weak:true)
    v(39pt)
    cell([(一) 选题目的、研究意义、研究综述：],slots.body,0pt)
    cell([(二) 进度安排：],s("schedule"),72pt)
    cell([(三) 主要参考文献、资料（写明作者、出版单位、出版日期）：],if s("bibliography") not in (none,[]) {render-bib(slots.bibliography)},48pt)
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
      cell([(四) 审批意见：],{s("approval");v(28pt);align(right,[教研室主任：　　　　　　\ 日期：　　　　　　])},0pt)
      cell([(五) 题目变动情况：],{s("title-change");v(26pt);align(right,[指导教师：　　　　　　\ 日期：　　　　　　])},0pt)
      cell([(六) 题目变动审批意见：],{s("change-approval");v(26pt);grid(columns:(1fr,1fr),[教研室主任：\ 日期：],[二级学院负责人：\ 日期：])},0pt)
    }
    cell([(七) 注意事项：],[
      1. 本任务书一式二份，在撰写毕业论文前填写，经教研室主任审核批准后，分别由学生和指导教师保存。

      2. 课题内容如有变动，需经教研室主任和二级学院负责人同意后，重新填写开题报告。
    ],0pt)
  }
}
