#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)={let a=meta.at(k,default:"");if a==none {""} else {a}}
  let s(k)=slots.at(k,default:[])
  let blind=meta.at("is_blind",default:false)
  let names=if blind {()} else {meta.at("authors",default:()).map(p=>p.at("name",default:"")).filter(x=>x!=none and x!="")}
  let priv(k)=if blind {""} else {m(k)}
  let title=m("title")
  let song=latin-serif.slice(0,2)+zh-serif
  let hei=latin-serif.slice(0,2)+zh-sans
  let flip()=pagebreak(weak:true)
  set document(title:title,author:names)
  set page(paper:"a4",margin:0pt,header:none,footer:none)
  set text(font:song,lang:"zh",fill:black,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  let at(x,y,c)=place(top+left,dx:x,dy:y,c)
  let middle(c)=block(width:210mm,above:0pt,below:0pt,align(center,c))
  block(width:100%,height:500pt,above:0pt,below:0pt,{
    at(164.6pt,103.2pt,image("image1.jpeg",width:266.1pt,height:57.55pt,fit:"stretch",alt:"上海第二工业大学校名字标"))
    at(0pt,185.2pt,middle(text(font:hei,size:26pt,[硕士研究生实践成果])))
    at(240.55pt,284.8pt,image("image2.png",width:113.3pt,alt:"上海第二工业大学校徽"))
    at(0pt,419.2pt,middle(text(font:hei,size:26pt,[开 题 报 告])))
  })
  let cover-field(label,value,heavy:false)={
    set text(font:hei,size:14pt,top-edge:14pt,bottom-edge:0pt)
    grid(columns:(70pt,275pt),align:left+top,
      text(weight:if heavy {"bold"} else {"regular"},label),
      block(width:100%,above:0pt,below:0pt,inset:(left:3pt,right:3pt,bottom:2.2pt),stroke:(bottom:.5pt),
        if value==none or value=="" {box(height:14pt)} else {text(str(value))}))
  }
  let fields=(
    ("姓　名：",names.join("、"),false),
    ("学　号：",priv("student_id"),false),
    ("院　系：",priv("department"),false),
    ("学位类型：","专业学位",false),
    ("学科专业：",priv("discipline"),false),
    ("研究方向：",priv("direction"),false),
    ("题　目：",title,false),
    ("学校导师：",priv("school_advisor"),true),
    ("企业导师：",priv("industry_advisor"),true),
  ).map(((a,b,c))=>cover-field(a,b,heavy:c))
  v(25.3pt)
  pad(left:132.1pt,context{
    let sizes=fields.map(x=>measure(x,width:345pt).height)
    let height=sizes.sum()
    let gap=calc.max(0pt,calc.min(10.3pt,(244.4pt - height)/8))
    block(width:345pt,height:244.4pt,above:0pt,below:0pt,breakable:false,{
      let y=0pt
      for (i,x) in fields.enumerate(){
        place(top+left,dy:y,x)
        y+=sizes.at(i)+gap
      }
    })
  })

  flip()
  set page(paper:"a4",margin:(left:84.6pt,right:53.8pt,top:72pt,bottom:72pt),numbering:"1",number-align:center+bottom,footer:context align(center,move(dx:-15.4pt,text(size:9pt,str(counter(page).get().first())))),footer-descent:11.5pt)
  counter(page).update(1)
  set table(align:left+top)
  show heading:set block(above:5.1pt,below:5.1pt,sticky:true)
  show heading:set text(size:10.5pt,weight:"bold")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context{
    let gap=text.size + par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  // A breakable outer writing frame, not a nested layout table.
  let frame(w,c,h:auto)=block(width:w,height:h,breakable:true,above:0pt,below:0pt,stroke:.65pt,align(left+top,c))
  let r(w,c,h:auto,line:false)=block(width:w,height:h,above:0pt,below:0pt,inset:(x:5.5pt,top:5.3pt,bottom:5.3pt),
    stroke:if line {(bottom:.55pt)}else{none},align(left+top,c))
  let label(t,guide:[])=block(width:100%,above:0pt,below:5.1pt,sticky:true,{
    show heading: set text(font:song,size:15pt,weight:"bold")
    show heading: set block(above:0pt,below:0pt,sticky:true)
    heading(level:1,numbering:none,outlined:false,
      [#t#text(font:song,size:10.5pt,weight:"regular",guide)])
  })
  let area(t,g,c,min)=context{
    let used=measure(block(width:435pt,above:0pt,below:0pt,{label(t,guide:g);c})).height
    label(t,guide:g)
    c
    if min > used {v(min - used)}
  }
  let boxmark(active)=box(width:9pt,height:9pt,baseline:0pt,stroke:.55pt,{
    if active {
      place(top+left,dx:1.4pt,dy:5.1pt,line(end:(2.2pt,2.1pt),stroke:.8pt))
      place(top+left,dx:3.6pt,dy:7.2pt,line(end:(4.1pt,-5.2pt),stroke:.8pt))
    }
  })
  let choices(xs,selected)=xs.map(((k,t))=>[#boxmark(k==selected)#h(1pt)#t]).join([；])
  let outputs1=(("调查",[调研报告]),("案例",[案例分析报告]),("产品",[产品设计]),("创作",[作品创作]),("方案",[方案设计]))
  let outputs2=(("装备",[装备]),("仪器",[仪器设备]),("软硬件",[软件和硬件产品]),("标准",[技术标准]),("其他",[其他（#if m("output_kind")=="其他" {m("output_other")} else [　　　]）]))
  let origin=(("合作",[校企合作课题]),("导师",[导师课题（纵向或自设）]),("企业",[企业课题]))
  let fixed-line(t)=context{
    let line=box(t)
    let span=measure(line).width
    if span>440pt {scale(x:440pt/span*100%,y:100%,reflow:true,origin:left+top,line)} else {line}
  }
  let background=[
    #r(451.5pt,{v(4.6pt);[#text(size:15pt,weight:"bold",[题目：])#title]},h:32.1pt,line:true)
    #context {
      set text(size:12pt)
      set par(leading:5.1pt,spacing:5.1pt)
      let second=block(width:440pt,above:0pt,below:0pt,choices(outputs2,m("output_kind")))
      let extra=calc.max(0pt,measure(second).height - 12pt)
      r(451.5pt,{
        place(top+left,dy:5.8pt,fixed-line([实践成果类型：#choices(outputs1,m("output_kind"))；]))
        place(top+left,dy:37pt,second)
        place(top+left,dy:68.2pt+extra,fixed-line([课题来源：#choices(origin,m("topic_origin"))]))
      },h:94.4pt+extra,line:true)
    }

    #r(451.5pt,{v(4.4pt);area([一、选题背景及意义],[（来源背景，选题依据；企业、市场等需求契合度分析等）],s("background"),518pt)})
  ]
  pad(left:5.4pt,frame(451.5pt,background))
  v(12pt)
  text(size:10.5pt,[\*开题报告的书面材料不应少于 5000 字（不计参考文献）])

  flip()
  let literature={
    s("literature-review")
    if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
      label([参考文献])
      render-bib(s("bibliography"),size:10.5pt,leading:5.1pt,entry-spacing:5.1pt)
    }
  }
  frame(446.4pt,r(446.4pt,area([二、国内外研究设计现状],[（注重行业的主要解决方案对比等）],literature,663pt)))
  flip()
  frame(446.4pt,r(446.4pt,area([三、主要研究方案（设计方案）、可行性分析及预期成果],
    [（要求从以下几个方面详细阐述：1、研究目标；2、研究构思及研究方法；3、研究方案，包括技术方案、技术路线、技术措施、要达到的性能指标；4、可行性分析；5、基础及条件：包括已经做过的相关研究工作，本单位或实习单位可供使用的仪器设备和实验条件等；6、研究的创新性成果及预期的应用效益）],
    s("body"),676pt)))

  flip()
  let dates=[年　　月　　日]
  let sig(t,date:dates)=align(right,block(width:205pt,above:0pt,below:0pt,breakable:false,{
    set text(size:14pt)
    set par(leading:13pt,spacing:13pt)
    block(width:100%,above:0pt,below:0pt,t)
    v(13pt)
    block(width:100%,above:0pt,below:0pt,align(right,date))
  }))
  let schedule=m("schedule_rows").split("\n").map(x=>x.split(regex(" *\\| *"))).filter(x=>x.len()>1)
  let schedule-grid=table(columns:(95.4pt,351pt),rows:(31.7pt,..range(calc.max(12,schedule.len())).map(_=>23.2pt)),stroke:.55pt,
    inset:(x:5.5pt,y:4pt),align:left+top,
    table.header(table.cell(align:center+horizon,[起止时间]),table.cell(align:center+horizon,[工 作 进 度])),
    ..range(calc.max(12,schedule.len())).map(i=>{
      let d=schedule.at(i,default:("",""))
      (d.first(),d.slice(1).join(" | "))
    }).flatten())
  frame(446.4pt,{
    r(446.4pt,{label([四、时间进度],guide:[（总体日程安排、预计答辩时间）]);s("research-schedule")})
    schedule-grid
    r(446.4pt,{text(size:14pt,[以上内容由学生本人填写。]);v(10pt);sig([学生签名：])},line:true)
    r(446.4pt,{label([五、指导教师意见],guide:[（对学生前述内容作出具体评价、指出修改意见）]);v(107pt);sig([导师签名：],date:[时间：　 #dates])})
  })
  flip()
  v(15.6pt)
  frame(457pt,{
    r(457pt,{label([六、实践成果开题汇报评语],guide:[（由参加开题报告的专家填写）]);v(314pt);sig([开题报告小组签名：组长])},line:true)
    r(457pt,{label([七、学院意见]);v(146pt);sig([签 章])})
  })
}
