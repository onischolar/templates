#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=str(meta.at(k,default:""))
  let s(k)=slots.at(k,default:none)
  let n=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let marked(k,..vs)=if g(k) in vs.pos(){[■]}else{[□]}
  let sgn(c)=block(width:100%,breakable:false,align(right,[#c 签名：　　　　　　　　年　　月　　日]))
  let lab(x)=align(center+horizon,x)
  let span(c)=table.cell(colspan:4,c)
  let rest(c)=table.cell(colspan:3,c)
  let body(k,c,min)={
    block(sticky:true,width:100%,below:7pt,c)
    grid(columns:(0pt,1fr),align:left+top,box(width:0pt,height:min),s(k))
  }
  set document(title:meta.title,author:n)
  set page(paper:"a4",margin:(x:66pt,top:47pt,bottom:47pt),header:none,footer:none)
  set text(font:(..latin-serif,..zh-serif),size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:7.5pt,spacing:7.5pt,first-line-indent:0pt)
  align(center,text([#g("year") 届毕业设计（论文）中期检查表],font:(..latin-serif,..zh-sans),size:16pt,weight:"bold"));v(15pt)
  set heading(numbering:"1.1")
  show heading:it=>context{
    let q=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.5em)]}
    block(sticky:true,above:6pt,below:5pt,strong(q+it.body))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  table(columns:(81pt,1fr,73pt,1fr),stroke:.62pt,inset:(x:5pt,y:8pt),align:left+top,
    lab([学生姓名]),n.join("、"),lab([学　号]),safe("student_id"),
    lab([专　业]),g("major"),lab([指导教师]),safe("mentor"),
    lab([题目名称]),rest(meta.title),
    lab([学　生  精力投入]),[日平均工作时数　#g("daily_hours")],lab([周平均工作时数]),g("weekly_hours"),
    table.cell(rowspan:2,lab([教　师  辅导情况])),
    [指导方式],table.cell(colspan:2,[#marked("guidance","in-person","both") 面谈　　#marked("guidance","remote","both") 通讯或线上]),
    [每周指导次数　#g("weekly_meetings")],lab([每次指导时数]),g("meeting_hours"),
    span([毕业设计（论文）工作进度： #g("student_progress")%]),
    lab([已完成的  主要内容]),rest(body("body",[填写说明：已完成内容应具体详实，与论文工作进度、任务书规划对应；],103pt)),
    lab([待完成的  主要内容]),rest(body("pending",[填写说明：待完成内容明确可操作，避免与“存在的问题和解决办法”雷同。],103pt)),
    lab([存在的问题和  解决办法]),rest(body("problems",[填写说明：存在的问题应真实具体，避免空泛虚假表述；解决办法具体可行，贴合实际研究需求。],103pt)),
    ..if meta.is_blind{()}else{(
      span(sgn([学生])),
      lab([指导教师  意见]),rest(block(width:100%,breakable:false,{
        [学生已完成毕设工作占总任务： #safe("verified_progress")%];v(8pt)
        [学生所填内容是否属实： #marked("validation","yes") 属实　#marked("validation","mostly") 基本属实　#marked("validation","no") 不属实];v(8pt)
        [是否通过中期检查： #marked("decision","pass") 通过　#marked("decision","fail") 不通过];v(8pt)
        [其他建议：];if s("mentor-opinion") not in (none,[]){s("mentor-opinion")}else{v(55pt)}
        v(9pt);[（说明：教师在系统中填写或勾选后，学生才能打印）];v(8pt)
        sgn([指导教师])
      }))
    )})
  if s("bibliography") not in (none,[]) and slots.at("bib_entries",default:()).len()>0{
    heading([参考文献],numbering:none);render-bib(s("bibliography"),size:10.5pt,leading:7.5pt,entry-spacing:7.5pt)
  }
  if s("appendix") not in (none,[]){heading([附页],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}
