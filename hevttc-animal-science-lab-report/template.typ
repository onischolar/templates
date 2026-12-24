#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let cn=latin-serif.slice(0,2)+zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  let l(..v)={let p=v.pos();let n=p.last()
    if p.len()==1 {[#numbering("一",n)、]}else if p.len()==2 {[（#numbering("一",n)）]}else if p.len()==3 {[#n.]}else{[（#n）]}
  }
  let cell(x)=table.cell(colspan:1,align:left,x)
  let c(i,k,label)=[#(if g(k)==i{[☒]}else{[□]})#label]
  let signature()=align(right,[指导教师签名：　　　　年　　月　　日])
  let evaluation(label, key)=if named{
    block(width:100%,stroke:.5pt,inset:7pt,breakable:true,{
      strong(label)
      if s(key)!=none{s(key)}else{v(8mm)}
      signature()
      if key!="evaluation"{[合格 □　　不合格 □]}else{[实验成绩：]}
    })
  }
  let sec(title,key)=if s(key)!=none{heading(level:1)[#title];s(key)}
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:25mm)
  set text(font:cn,size:12pt,lang:"zh",region:"CN",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:4pt,spacing:4pt,justify:true)
  set heading(numbering:l)
  show heading: set text(font:hei,size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  show table: set par(first-line-indent:0pt)
  align(center,text(font:hei,size:20pt,weight:"bold")[动科实验中心实验报告])
  align(center,g("semester"))
  heading(level:1)[基本信息]
  table(columns:(23mm,1fr,23mm,1fr,20mm,1fr),stroke:.45pt,inset:(x:4pt,y:5pt),align:center,
    [实验课程],cell(g("course")),[设课形式],cell([#c("single","course_kind",[独立])　#c("joint","course_kind",[非独立])]),[课程学分],cell(g("credits")),
    [实验项目],cell(meta.title),[实验类型],cell([#c("basic","experiment_type",[基础]) #c("integrated","experiment_type",[综合]) #c("design","experiment_type",[设计]) #c("innovation","experiment_type",[研究创新]) #c("other","experiment_type",[其它])]),[实验学时],cell(g("hours")),
    [学生姓名],cell(names.join("、")),[学　号],cell(if named{g("student_no")}else{""}),[所属学院],cell(g("department")),
    [系别专业],cell(g("major")),[实验班组],cell(g("class_group")),[同组学生],cell(if named{g("team")}else{""}),
    [实验室名],cell(g("laboratory")),[实验日期],cell(g("experiment_date")),[报告日期],cell(g("report_date")))
  if named{
    heading(level:1)[实验教师对报告的最终评价及处理意见]
    evaluation([最终评价], "evaluation")
  }
  sec([实验预习],"preparation")
  if s("preparation")!=none { evaluation([指导教师意见],"preparation-review") }
  sec([实验原始数据和实验现象记录],"observations")
  if s("observations")!=none {evaluation([指导教师意见],"observations-review")}
  sec([实际实验过程],"procedure")
  sec([实验结果],"results")
  sec([实验结果分析、讨论],"discussion")
  sec([实验结论],"conclusion")
  slots.body
  if slots.at("bibliography",default:none) not in (none,[],[ ]) {heading(numbering:none,outlined:false)[参考文献];render-bib(slots.bibliography,size:10.5pt,leading:4pt,entry-spacing:4pt)}
  if s("appendix")!=none {heading(numbering:none,outlined:false)[附页];slots.appendix}
}
