#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let get(k)=meta.at(k,default:"")
  let field(k)=if blind{""}else{get(k)}
  let slot(k)=slots.at(k,default:[])
  set document(title:meta.title,author:names)
  set text(font:zh-serif+latin-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,spacing:8pt,leading:8pt)
  set heading(numbering:"1.1")
  show heading: it=>block(above:8pt,below:5pt,sticky:true,text(it,weight:"bold"))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  let b(t)=text(t,weight:"bold")
  set page(paper:"a4",margin:(x:30mm,y:25.4mm),numbering:none,header:none,footer:none)
  set text(size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:4.4pt,spacing:4.4pt,justify:false)
  text([附件 2：],size:12pt)
  v(17pt)
  align(center,text([中山大学理学院生产实习考评表],size:15pt,weight:"bold"))
  v(19pt)
  [评定说明：]
  v(14pt)
  text([1、生产实习是本科培养环节，请如实填写学生在实习中的表现。 \ 2、填写后请由学生本人按理学院的要求交回。])
  v(82pt)
  let f(k)=str(field(k))
  let a(c)=block(width:100%,breakable:true,stroke:.5pt,inset:5pt,above:0pt,below:0pt,c)
  block(above:0pt,below:0pt,table(columns:(78pt,83pt,51pt,74pt,53pt,1fr),align:left+horizon,stroke:.5pt,inset:(x:5pt,y:9pt),
    [姓名],names.join("、"),[学号],f("student_id"),[班级],f("class_name"),
    table.cell(colspan:2,[生产实习单位]),table.cell(colspan:4,f("organization")),
    table.cell(colspan:2,[具体工作部门]),table.cell(colspan:2,f("department")),[联系电话],f("contact"),
    table.cell(colspan:2,[工作起止时间]),table.cell(colspan:4,[#f("start")　　至　　#f("end")]),
  ))
  a({
    [生产实习内容]
    if slot("activities")==[]{[ \ 1. \ 2. \ 3.]}else{slot("activities")}
  })
  a({
    [生产实习报告（一般不少于 1500 字，宋体五号字，1 倍行距）]
    v(7pt)
    let sub(k,t)={block(sticky:true,below:6pt,t);slot(k)}
    sub("purpose",[1.实习目的与任务])
    sub("body",[2.实习步骤与内容])
    sub("reflection",[3.实习心得与体会])
    if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:10.5pt,leading:4.4pt,entry-spacing:4.4pt)}
    v(14pt)
    align(right,[以上由学生本人填写])
  })
  if not blind{
    pagebreak()
    a(align(center,[单位对学生能力素质的评价（请划✓）]))
    let square(on)=box(width:8pt,height:8pt,stroke:.5pt,baseline:0pt,if on{align(center,text([✓],font:zh-sans,size:7.8pt))}else{[]})
    let good=("好","较好","一般","较差","很差")
    let strong=("强","较强","一般","较差","很差")
    let criteria=(
      ("ethics",[思想品德],good),("diligence",[工作作风],("严谨","较严谨","一般","较差","很差")),
      ("dedication",[敬业精神],strong),("teamwork",[团队精神],strong),
      ("organization_skill",[组织协调能力],strong),("communication",[语言表达能力],strong),
      ("writing",[书面表达能力],strong),("theory",[专业理论水平],strong),
      ("application",[理论联系实际能力],strong),("interpersonal",[人际交往能力],strong),
    )
    a({for (key,name,options) in criteria{
      let opts=options.enumerate().map(((i,o))=>[#o #square(f(key)==str(i+1))])
      block(width:100%,below:22pt,grid(columns:(102pt,1fr,1fr,1fr,1fr,1fr),align:horizon,name,..opts))
    }})
    a({[单位对学生的综合表现及工作任务完成情况的评价：]
    slot("organization-opinion")
    v(171pt)
    align(right,[单位负责人：　　　　　　 \ （公章）　　　　　　 \ 年　　月　　日])})
    pagebreak()
    a({[单位对我学院（系）人才培养的建议：]
    slot("recommendations")
    v(215pt)})
    a(align(center,[以　下　由　学　院（系）　填　写]))
    table(columns:(98pt,1fr),stroke:.5pt,inset:7pt,align:center+horizon,
      [学院（系）对学生生产实习成绩的评定],
      align(left,{
        [#square(f("overall_grade")=="1") 优秀　#square(f("overall_grade")=="2") 良好　#square(f("overall_grade")=="3") 一般　#square(f("overall_grade")=="4") 及格　#square(f("overall_grade")=="5") 不及格]
        v(41pt);[成绩评定：#f("score")]
        v(55pt);align(right,[评定老师签名（盖章）：　　　　　　 \ 年　　月　　日])
      }),
    )
  }
}
