#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=str(meta.at(k,default:""))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in ([],none)
  let a=if meta.is_blind{()}else{meta.authors.map(x=>x.name)}
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let roman=(..latin-serif,..zh-serif)
  let hei=(..latin-serif,..zh-sans)
  let p=(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none)
  let t(x,size:12pt,font:roman,b:false)=text(x,font:font,size:size,weight:if b{"bold"}else{"regular"})
  let section(c)=block(width:100%,sticky:true,above:8pt,below:9pt,t(c,size:14pt,b:true))
  let fixed-head(c)=block(width:100%,sticky:true,above:6pt,below:7pt,t(c,b:true))
  let item(h,k,min)=table(columns:(1fr,),align:left+top,stroke:.6pt,inset:0pt,
    table.cell(fill:rgb("e0e0e0"),inset:(x:5pt,top:5pt,bottom:6.5pt),t(h,b:true)),
    table.cell(inset:6pt,if has(k){s(k)}else{v(min)}))

  let ruled(x)=block(width:100%,stroke:(bottom:.65pt),inset:(bottom:2pt),t(x,size:14pt))
  set document(title:meta.title,author:a)
  set page(..p)
  set text(font:roman,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:11.4pt,spacing:11.4pt,first-line-indent:(amount:2em,all:true),justify:true)
  page(..p,{
    set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
    v(130pt);align(center,image("official-emblem.png",width:113pt))
    v(33pt);align(center,t([实　习　报　告],size:22pt,b:true))
    v(99pt)
    align(center,block(width:300pt,grid(columns:(84pt,1fr),row-gutter:13pt,align:left+bottom,
      t([学　　院：],size:14pt),ruled(g("school")),
      t([专　　业：],size:14pt),ruled(g("major")),
      t([班　　级：],size:14pt),ruled(safe("class_group")),
      t([学　　号：],size:14pt),ruled(safe("student_id")),
      t([姓　　名：],size:14pt),ruled(a.join("、")),
      t([指导教师：],size:14pt),ruled(safe("supervisor")),
      t([填报日期：],size:14pt),ruled(align(center,if g("date")==""{[20　 年　月　日]}else{g("date")})))))
    v(1fr);align(center,t([南京航空航天大学　教务部],size:14pt))
  })
  set heading(numbering:"1.1")
  show heading:h=>context{
    let q=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.7em)]}
    fixed-head(q+h.body)
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  section([一、 实习概况])
  table(columns:(21%,27%,18%,1fr),stroke:.6pt,inset:(x:5pt,y:8pt),align:center+horizon,
    [实习课程],g("course"),[课程号],g("course_id"),
    [学分],g("credits"),[实习周数],g("weeks"),
    [实习时间],table.cell(colspan:3,g("interval")),
    [实习单位],table.cell(colspan:3,safe("host")),
    [实习地点],table.cell(colspan:3,safe("place")),
    [校内指导教师],safe("school_supervisor"),[职称],g("school_rank"),
    [企业指导教师],safe("host_supervisor"),[职称／职务],g("host_rank"))
  section([二、 实习要求与过程])
  item([1. 实习目的、要求],"objectives",165pt)
  item([2. 实习过程],"body",140pt)
  if ("results","problems","reflection").any(has){
    section([三、 总结与反思])
    item([1. 实习成果与收获],"results",125pt)
    item([2. 实习遇到的问题与解决办法],"problems",125pt)
    item([3. 实习总结与体会],"reflection",125pt)
  }
  if has("bibliography") and slots.at("bibliography",default:none) not in (none,[]){
    heading([参考文献],numbering:none);render-bib(s("bibliography"),size:10.5pt,leading:7pt,entry-spacing:7pt)
  }
  if has("appendix"){section([四、 相关成果附件]);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
  if not meta.is_blind{
    pagebreak(weak:true);section([五、 实习考核]);fixed-head([1. 成绩评定])
    let gd(i,k)=g("grade_"+str(i)+"_"+k)
    let cells=range(1,5).map(i=>(gd(i,"criterion"),gd(i,"weight"),gd(i,"score"))).flatten()
    table(columns:(2fr,1fr,1fr,1fr),inset:7pt,stroke:.6pt,align:center+horizon,
      table.header([考　核　项　目],[成绩占比],[评 分],[总 分]),
      ..range(4).map(i=>(..cells.slice(i*3,i*3 + 3),..(if i==0{(table.cell(rowspan:4,g("score_total")),)}else{()}))).flatten())
    fixed-head([2. 考核评语：]);if has("assessment"){s("assessment")}else{v(22mm)}
    align(right,[指导老师签名：　　　　　]);v(8pt);align(right,[年　　月　　日])
    fixed-head([3. 学生所在院系意见：])
    [#if g("approved")=="yes"{[√]}else{[□]} 经审核，该生已按实习大纲要求完成全部实习教学环节，过程管理规范，材料齐全、真实有效，成绩认定程序合规，同意认定本次实习成绩。]
    v(13pt);align(right,[实习负责人签名：　　　　　]);v(8pt);align(right,[年　　月　　日])
  }
}
