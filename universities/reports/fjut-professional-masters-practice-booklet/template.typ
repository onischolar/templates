#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=str(meta.at(k,default:""))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let n=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let sf=(..latin-serif,..zh-serif)
  let hf=(..latin-serif,..zh-sans)
  let paper=(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none)
  let t(c,size:12pt,font:sf,b:false)=text(c,font:font,size:size,weight:if b{"bold"}else{"regular"})
  let mark(value,k,c)=[#if value==k{[■]}else{[□]}#c]
  let marks(v,opts)=opts.map(((k,x))=>mark(v,k,x)).join([　])
  let grade=marks(safe("grade"),(("excellent",[优秀]),("good",[良好]),("pass",[合格]),("fail",[不合格])))
  let sig(person)=block(width:100%,breakable:false,align(center,[
    #person 签名：　　　　　　　
    #v(5pt)
    年　　月　　日
  ]))
  let sum(k,h)=grid(columns:(0pt,1fr),align:left+top,box(width:0pt,height:h),if has(k){{set text(top-edge:1em);s(k)}}else{[]})
  let center-title(c)=align(center,t(c,size:16pt,b:true))
  set document(title:meta.title,author:n)
  set page(..paper)
  set text(font:sf,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
  set heading(numbering:"1.1")
  show heading:h=>context{
    let q=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.6em)]}
    block(sticky:true,above:7pt,below:6pt,strong(q+h.body))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(leading:5pt,spacing:5pt)
  let c-line(c)=block(width:100%,stroke:(bottom:.55pt),inset:(bottom:2pt),t(c,size:16pt))
  page(paper:"a4",margin:(x:45pt,y:72pt),header:none,footer:none,{
    v(14pt);align(center,t([福 建 理 工 大 学],size:26pt,font:hf,b:true))
    v(58pt);align(center,scale(x:87%,reflow:true,t([专业学位研究生实践活动资料册],size:36pt,font:hf,b:true)))
    v(95pt)
    align(center,block(width:350pt,grid(columns:(94pt,1fr),row-gutter:26pt,align:left+bottom,
      t([学　院：],size:16pt),c-line(g("faculty")),
      t([名　称：],size:16pt),c-line([专业实践]),
      t([专　业：],size:16pt),c-line(g("major")),
      t([年　级：],size:16pt),c-line(g("cohort")),
      t([学　号：],size:16pt),c-line(safe("student_id")),
      t([姓　名：],size:16pt),c-line(n.join("、")),
      t([指导教师：],size:16pt),c-line(safe("mentor")))))
  })
  let plan=(paper:"a4",margin:(x:67.8pt,y:72pt),header:none,footer:none)
  set page(..plan)
  v(13pt);center-title([福建理工大学专业学位研究生实践计划]);v(12pt)
  let span(c)=table.cell(colspan:6,align:left+top,c)
  let tag(x)=t(x,size:15pt)
  let inrow(k)=table.cell(colspan:5,align:left+horizon,k)
  {
  set text(top-edge:"ascender")
  table(columns:(82pt,1fr,71pt,1fr,54pt,1fr),align:center+horizon,stroke:.6pt,inset:(x:5pt,top:0.5pt,bottom:6.5pt),
    tag([研究生姓名]),table.cell(colspan:2,n.join("、")),tag([学号]),table.cell(colspan:2,safe("student_id")),
    tag([校内导师]),table.cell(colspan:2,safe("mentor")),tag([学生形式]),table.cell(colspan:2,marks(g("study_form"),(("full",[全日制]),("part",[非全日制])))),
    tag([实践项目类别]),inrow(marks(g("activity_type"),(("study",[专业调研]),("placement",[专业实习]),("lab",[专业实验]),("work",[非全日制在职工作]),("other",[其他])))),
    tag([实践时间]),inrow(g("period")),
    span(tag([实践单位信息])),
    tag([单位名称]),inrow(safe("site")),
    tag([单位地址]),table.cell(colspan:2,safe("site_address")),tag([联系电话]),table.cell(colspan:2,safe("site_phone")),
    tag([单位简介]),inrow(sum("host-profile",35pt)),
    span(tag([实践单位指导教师信息])),
    tag([姓　名]),safe("site_mentor"),tag([职务]),g("site_mentor_role"),tag([职称]),g("site_mentor_rank"),
    tag([职业资格证书]),g("site_mentor_certificate"),tag([电话]),safe("site_mentor_phone"),tag([E-mail]),safe("site_mentor_email"),
    tag([计划实践的主要内容]),inrow({
      [计划实践内容概述：];v(4pt)
      [（1）实践（实习）内容（课题、主要工作）];sum("planned-work",24pt)
      [（2）实践（实习）要求及目标];sum("objectives",24pt)
    }),
    ..(if not meta.is_blind{(
      span({tag([导师意见：]);sum("plan-mentor-opinion",18pt);sig([])}),
      span({tag([院系意见：]);sum("plan-faculty-opinion",18pt);sig([])}),
    )}else{()}))
  }
  pagebreak(weak:true)
  set page(..paper)
  center-title([福建理工大学专业学位研究生实践总结报告]);v(12pt)
  let colspan(c)=table.cell(colspan:4,align:left+top,c)
  {
  set text(top-edge:"ascender")
  table(columns:(88pt,1fr,80pt,1fr),align:center+horizon,stroke:.65pt,inset:(x:5pt,top:0.5pt,bottom:6.5pt),
    t([研究生姓名],size:15pt),n.join("、"),t([年　级],size:15pt),g("cohort"),
    t([学　　号],size:15pt),safe("student_id"),t([导师姓名],size:15pt),safe("mentor"),
    colspan({
      t([专业实践总结报告])
      v(7pt);sum("body",289pt);v(3pt);align(center,t([(可续页)]))
    }),
    ..(if not meta.is_blind{(
      colspan({
        t([导师评语：],size:15pt);v(6pt);sum("mentor-opinion",38pt)
        v(5pt);sig([导师])
      }),
      colspan({
        t([成绩评定：],size:15pt);align(center,t(grade,size:15pt))
        v(5pt);sig([评定小组])
      }),
    )}else{()}))
  }
  if not meta.is_blind{v(8pt);t([备注：评定小组至少由3名本学科硕士研究生导师组成。],size:10.5pt)}
  if has("bibliography") and (slots.at("bibliography",default:none) not in (none,[],[ ])){
    heading([参考文献],numbering:none);render-bib(s("bibliography"),size:10.5pt,leading:6pt,entry-spacing:6pt)
  }
  if has("appendix"){heading([附页],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}
