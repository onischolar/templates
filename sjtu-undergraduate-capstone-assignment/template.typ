#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let g(k)=meta.at(k,default:"")
  let personal(k)=if named{g(k)}else{""}
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let serif=zh-serif+latin-serif
  let sans=zh-sans+latin-sans
  let base=(paper:"a4",margin:(left:71pt,right:65pt,top:72pt,bottom:69pt),header:none,numbering:none)
  let page-no=context align(center,text(font:serif,size:9pt,counter(page).display("1")))
  let bound=.5pt
  set document(title:meta.title,author:names)
  set text(font:serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:7pt,spacing:7pt,justify:true)
  show heading:set text(font:sans,size:12pt,weight:"bold")
  show heading:set block(above:8pt,below:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  page(..base,footer:none,{
    v(66pt)
    align(center,text(font:sans,weight:"bold",size:26pt)[上海交通大学])
    v(37pt)
    align(center,text(font:sans,weight:"bold",size:26pt)[本科生毕业设计（论文）任务书])
    v(122pt)
    pad(left:14pt,block(width:100%,grid(columns:(96pt,1fr),align:left+horizon,
      text(size:18pt)[课题名称：],block(width:100%,inset:(bottom:3pt),stroke:(bottom:.7pt),text(size:18pt,meta.title)))))
    v(100pt)
    pad(left:14pt,text(size:18pt)[执行时间：#if g("period")=="" {[　年　月 至　年　月]}else{g("period")}])
  })
  page(..base,footer:page-no,{
    set text(size:18pt)
    v(13pt)
    pad(left:14pt,{
      grid(columns:(1.4fr,1fr),column-gutter:8pt,row-gutter:62pt,align:left+top,
        [教师姓名：#personal("advisor")],[职称：#personal("teacher_title")],
        [学生姓名：#names.join("、")],[学号：#personal("student_id")],
        grid.cell(colspan:2)[专业名称：#g("major")],
        grid.cell(colspan:2)[学院（系）：#g("department")])
    })
  })
  set page(..base,footer:page-no)
  block(width:100%,stroke:bound,inset:(x:12pt,y:14pt),breakable:true,{
    block(sticky:true,above:0pt,below:10pt,text(size:14pt,weight:"bold")[毕业设计（论文）基本内容和要求：])
    slots.body
    if slots.bibliography not in (none,[]) {heading([参考文献],numbering:none);render-bib(slots.bibliography)}
  })
  pagebreak(weak:true)
  block(width:100%,stroke:bound,inset:(x:11pt,y:13pt),breakable:true,{
    block(sticky:true,above:0pt,below:10pt,text(size:14pt,weight:"bold")[毕业设计（论文）进度安排：])
    let st=g("progress").split("\n").filter(l=>l!="")
    table(columns:(34pt,1fr,83pt,67pt),stroke:bound,inset:5pt,align:center+horizon,
      table.header([序号],[毕业设计（论文）各阶段内容],[时间安排],[备注]),
      ..if st.len()==0 {([　],[],[],[])} else {st.enumerate().map(((i,l))=>{
        let f=l.replace("；",";").split(";")
        (str(i+1),f.at(0,default:""),f.at(1,default:""),f.at(2,default:""))
      }).flatten()})
    v(39pt)
    text(size:14pt)[课题信息：]
    parbreak()
    [课题性质：#if g("nature")==""{[设计 □　论文 □]}else{g("nature")}]
    parbreak()
    [课题来源\*：#if g("origin")==""{[国家级 □　省部级 □　校级 □　横向 □　预研 □]}else{g("origin")}]
    parbreak()
    [项目编号　#g("code")]
    parbreak()
    [其　　他　#g("other")]
    if named {
      v(12pt)
      align(right,[指导教师签名：　　　　　#linebreak()年　月　日])
      v(17pt)
      [学院（系）意见：]
      slots.at("department-opinion",default:[])
      v(14pt)
      align(right,[院长（系主任）签名：　　　　　#linebreak()年　月　日])
      v(13pt)
      align(right,[学生签名：　　　　　#linebreak()年　月　日])
    }
  })
}
