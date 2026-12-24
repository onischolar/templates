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
  let hfont=zh-strong
  let p=(paper:"a4",margin:(x:64pt,top:66pt,bottom:68pt),header:none,footer:none)
  let t(body,size:12pt,b:false)=text(body,font:if b{hfont}else{f},size:size,weight:if b{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
  let centered(c,size,b:false)=align(center,t(c,size:size,b:b))
  let line(c)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.7pt),align(center,c))
  let cover=(paper:"a4",margin:(x:72pt,top:116pt,bottom:54pt),header:none,footer:none)
  set document(title:meta.title,author:n)
  set page(..p)
  set text(font:f,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,first-line-indent:0pt)
  page(..cover,context{
    set text(size:16pt)
    set par(leading:5pt,spacing:5pt)
    centered([南京航空航天大学],22pt,b:true)
    v(39pt)
    centered([本科毕业设计（论文）任务书],26pt,b:true)
    let info(w)=align(center,block(width:w,grid(columns:(66pt,1fr),column-gutter:6pt,row-gutter:25pt,align:left+bottom,
      [学　　院],line(g("school")),[专　　业],line(g("major")),[题　　目],line(meta.title),
      [学生姓名],grid(columns:(1fr,auto,1fr),column-gutter:4pt,align:bottom,line(n.join("、")),[学号],line(safe("student_id"))),
      [起讫日期],line(g("interval")),
      [毕设地点],line(g("place")),
      [指导教师],grid(columns:(1fr,auto,1fr),column-gutter:4pt,align:bottom,line(safe("mentor")),[职称],line(safe("rank"))))))
    let wide=(g("school"),g("major"),str(meta.title),safe("mentor"),safe("rank"),safe("student_id"),n.join("、")).any(x=>x!=none and x.len()>14)
    let w=if wide{421pt}else{312pt}
    v(if wide{55pt}else{91pt});info(w)
    v(9pt);v(1fr);centered(if g("date")==""{[年　　月　　日]}else{g("date")},16pt);v(45pt)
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
  let refs()=if slots.at("bibliography",default:none) not in (none,[]){
    render-bib(s("bibliography"),size:10.5pt,leading:8pt,entry-spacing:8pt)
  }

  v(59pt)
  table(columns:(1fr,),stroke:.65pt,inset:6pt,align:left+top,{
  centered([毕业设计（论文）课题任务书],22pt);v(24pt)
  set text(size:12pt)
  grid(columns:(auto,1fr,auto,1fr,auto,1.8fr),column-gutter:4pt,align:bottom,
    [学生姓名],line(n.join("、")),[学号],line(safe("student_id")),[学院],line(g("school")))
  v(14pt);grid(columns:(60pt,1fr),column-gutter:8pt,align:bottom,[题　　目],line(meta.title))
  v(14pt);grid(columns:(60pt,1fr,60pt,1fr),column-gutter:8pt,row-gutter:14pt,align:bottom,
    [题目来源：],line(g("topic_source")),[题目性质：],line(g("topic_kind")),[类　　别：],line(g("kind")),[团　　队：],line(g("team")))
  v(8pt)},
    fld([1.　内容及要求：],s("body"),210pt),
    fld([2.　主要指标：],s("metrics"),145pt),
    {
      [3.　进度安排：];v(10pt)
      if has("schedule"){s("schedule")}else{
        table(columns:(1fr,2.7fr,1fr),stroke:.5pt,inset:5pt,align:center,
          [起迄日期],[工 作 内 容],[备 注],..range(12).map(_=>v(15pt)))
      }
    },
    fld([4.　参考文献：],refs(),110pt),
    ..if no{()}else{(
      {fld([指导教师签字：],[],45pt);signed([])},
      {fld([系所／专业审查意见：],s("department-opinion"),58pt);signed([主任：])},
    )})
  v(7pt);t([说明：本科毕业设计（论文）任务书由指导教师根据课题的具体情况填写，经系审查和主任签字后生效。此任务书在毕业设计（论文）开始前一周内填写并下达至学生。],size:10.5pt)

  if has("appendix"){heading([附页],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}
