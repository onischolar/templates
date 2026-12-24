#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=str(meta.at(k,default:""))
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in ([],none)
  let no=meta.is_blind
  let n=if no{()}else{meta.authors.map(a=>a.name)}
  let safe(k)=if no{""}else{g(k)}
  let f=(..latin-serif,..zh-serif)
  let hfont=(..latin-serif,..zh-sans)
  let p=(paper:"a4",margin:(x:64pt,top:66pt,bottom:68pt),header:none,footer:none)
  let t(body,size:12pt,b:false)=text(body,font:if b{hfont}else{f},size:size,weight:if b{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
  let centered(c,size,b:false)=align(center,t(c,size:size,b:b))
  let line(c)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.7pt),align(center,c))
  let cover=(paper:"a4",margin:(x:72pt,top:116pt,bottom:54pt),header:none,footer:none)
  set document(title:meta.title,author:n)
  set page(..p)
  set text(font:f,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,first-line-indent:0pt)
  page(..cover,{
    set text(size:16pt)
    set par(leading:5pt,spacing:5pt)
    centered([南京航空航天大学],22pt,b:true)
    v(39pt)
    centered([毕业设计（论文）开题报告],26pt,b:true)
    v(91pt)
    align(center,block(width:312pt,grid(columns:(66pt,1fr),column-gutter:6pt,row-gutter:25pt,align:left+bottom,
      [学　　院],line(g("school")),[专　　业],line(g("major")),[题　　目],line(meta.title),
      [学生姓名],grid(columns:(1fr,auto,1fr),column-gutter:4pt,align:bottom,line(n.join("、")),[学号],line(safe("student_id"))),
      
      [毕设地点],line(g("place")),
      [指导教师],grid(columns:(1fr,auto,1fr),column-gutter:4pt,align:bottom,line(safe("mentor")),[职称],line(safe("rank"))))))
    v(1fr);centered(if g("date")==""{[年　　月　　日]}else{g("date")},16pt);v(45pt)
  })
  set heading(numbering:"1.1")
  show heading:it=>context{
    let key=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.5em)]}
    block(sticky:true,above:6pt,below:6pt,strong(key+it.body))
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10.5pt)
  let fld(label,content,m)={
    block(sticky:true,width:100%,above:0pt,below:10pt,label)
    grid(columns:(0pt,1fr),align:left+top,box(width:0pt,height:m),content)
  }
  let signed(c)=block(width:100%,breakable:false,align(right,[#c 　　　 年　　月　　日]))
  let refs()=if has("bibliography") and (slots.at("bibliography",default:none) not in (none,[],[ ])){
    render-bib(s("bibliography"),size:10.5pt,leading:8pt,entry-spacing:8pt)
  }

  v(60pt)
  table(columns:(1fr,),stroke:.65pt,inset:6pt,align:left+top,
    fld([1.　结合毕业设计（论文）课题任务情况，根据所查阅的文献资料，每人撰写 1500～2000 字左右的文献综述：],{
      s("review")
      if has("bibliography"){v(9pt);strong([参考文献]);v(4pt);refs()}
    },255pt),
    fld([2.　毕业设计任务要研究或解决的问题和拟采用的方法：],s("body"),205pt),
    ..if no{()}else{(
      {fld([指导教师意见（对课题的深度、广度及工作量的意见和对毕业设计（论文）结果的预测）：],s("mentor-opinion"),130pt);signed([指导教师签字：])},
      {fld([系所／专业审查意见：],s("department-opinion"),65pt);signed([系主任签字：])},
    )})
  v(7pt);t([说明：开题报告作为毕业设计（论文）答辩委员会对学生答辩资格审查的依据材料之一，此报告应在导师指导下，由学生填写，经导师签署意见及系审查后生效。],size:10.5pt)

  if has("appendix"){heading([附页],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}
