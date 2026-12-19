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
  let sheet=(paper:"a4",margin:(top:25mm,bottom:25mm,x:25.4mm),header:none,footer:none,numbering:none)
  let p(k)=str(field(k))
  let centerline(c,size,w:"regular")=align(center,text(c,size:size,font:zh-serif+latin-serif,weight:w))
  let mb()=pagebreak(weak:true)
  page(..sheet,{
    align(center,image("official-wordmark.png",width:301pt))
    v(18pt);centerline([《形势与政策》 课 程 论 文],22pt,w:"bold")
    v(6pt);align(center,text([(#get("year") 学年#(get("term"))学期)],size:16pt,font:zh-sans,weight:"bold"))
    v(56pt);centerline(meta.title,18pt,w:"bold")
    v(7pt);centerline([学生姓名：#names.join("、")],16pt,w:"bold")
    v(27pt)
    set text(size:12pt)
    table(columns:(80pt,140pt,75pt,1fr),inset:(x:6pt,y:5pt),align:left+horizon,stroke:.6pt,
      table.cell(colspan:2,[提交日期：#p("date")]),table.cell(colspan:2,[学生签名：]),
      [学号],p("student_id"),[座位编号],[],
      [学院],p("school"),[专业班级],p("class_name"),
      [课程名称],[形势与政策],[任课教师],p("teacher"),
      ..(if not blind{
        (table.cell(colspan:4,[教师评语：\ #slot("evaluation") #if slot("evaluation")==[]{v(206pt)}]),
         table.cell(colspan:4,inset:(x:6pt,y:12pt),[本论文成绩评定：　#p("grade")　分]))
      }else{()}))
  })
  set page(..sheet,header:none, footer:context align(center,text(size:9pt,counter(page).display("1"))))
  set text(size:12pt,font:zh-serif+latin-serif)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:5.5pt,spacing:5.5pt)
  counter(page).update(1)
  text([本科生课程论文],size:18pt,weight:"bold")
  v(46pt)
  centerline(meta.title,16pt,w:"bold")
  if not blind and names.len()>0{v(39pt);centerline(names.join("、"),14pt,w:"bold")}
  if "abstract" in slots{
    v(30pt);[  #b([摘要：])#slots.abstract ]
    if meta.keywords_list.len()>0{parbreak();v(20pt);[#b([关键词：])#meta.keywords_list.join("；")]}
  }
  v(55pt)
  slots.body
  if slots.bibliography not in (none,[]){
    v(12pt)
    b([参考文献])
    render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
}
