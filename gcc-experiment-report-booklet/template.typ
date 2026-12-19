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
  set text(font:zh-serif+latin-serif,size:16pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,spacing:12pt,leading:12pt)
  set heading(numbering:"1.1")
  show heading: it=>block(above:8pt,below:5pt,sticky:true,text(it,weight:"bold",size:16pt))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  let b(t)=text(t,weight:"bold",font:zh-sans)
  let cent(c,s)=align(center,text(c,size:s,weight:"bold",font:zh-sans))
  let sheet=(paper:"a4",margin:(x:31.75mm,y:25.4mm),numbering:none,header:none,footer:none)
  page(..sheet,{
    v(90pt);cent([广 州 商 学 院],36pt)
    v(46pt);cent([实验报告册],26pt)
    v(220pt)
    text(size:18pt,[
      #underline([#field("school")　　 ])学院　#underline([#field("major")　　 ])专业　#underline([#field("grade")　 ])年级　#underline([#field("class_name")　 ])班
      #align(center,[#underline([#get("year")　　]) 学年第 #underline([#get("term")　]) 学期])
    ])
    v(27pt)
    text(size:18pt,[课程名称：#get("course")])
    parbreak()
    text(size:18pt,[姓　　名：#names.join("、")])
    parbreak()
    text(size:18pt,[学　　号：#field("student_id")　　指导教师：#field("teacher")])

  })
  set page(..sheet)
  v(35pt)
  cent([使用说明],22pt)
  v(18pt)
  [各学院根据各门实验课需要双面打印实验报告，实验报告由学生按规定要求，认真独立填写。实验指导教师应重视指导学生撰写实验报告，对学生的实验报告应认真评阅批改，并按成绩评定的有关规定评出成绩。]
  pagebreak()
  set page(..sheet,footer:context align(center,text(size:10.5pt,counter(page).display("1"))))
  counter(page).update(1)
  cent([目　录],22pt)
  let records=range(2,11).filter(i=>slot("experiment-"+str(i))!=[])
  for i in (1,..records){
    let dest=label("gcc-report-"+str(i))
    context{
      let matches=query(dest)
      if matches.len()>0{
        let folio=counter(page).at(matches.first().location()).first()
        link(dest,[实验#numbering("一",i) #box(width:1fr,repeat([.])) #folio])
      }
    }
    parbreak()
  }
  let top(i)={
    v(39pt);cent([广 州 商 学 院],24pt)
    v(23pt);cent([实验报告（第 #i 次）],24pt)
  }
  let q(t,c,n)={
    block(sticky:true,below:7pt,b(t))
    c
    if c==[]{v(n)}else{v(8pt)}
  }
  pagebreak()
  top(1)
  [实验名称　#meta.title　实验时间　#field("date")]
  parbreak()
  [同组同学　#field("team")　小组分工　#field("role")]
  [#metadata(none)#label("gcc-report-1")]
  v(33pt)
  q([一、实验目的],slot("purpose"),70pt)
  q([二、实验仪器设备或材料],slot("equipment"),85pt)
  q([三、实验原理],slot("theory"),57pt)
  q([四、实验内容与步骤],slots.body,105pt)
  q([五、实验结果与分析],slot("results"),98pt)
  q([六、结论与体会],slot("conclusion"),80pt)
  q([七、教师评语],if blind{[]}else{slot("comments")},0pt)
  for i in records{
    pagebreak()
    top(i)
    [#metadata(none)#label("gcc-report-"+str(i))]
    slot("experiment-"+str(i))
  }
  if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)}
}
