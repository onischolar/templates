#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  // Put the lower rule on the header row so it repeats with the header.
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
  let sheet=(paper:"a4",margin:(x:25.4mm,y:25.4mm),numbering:none,header:none,footer:none)
  set text(size:12pt,font:zh-sans+latin-sans)
  set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
  page(..sheet,{
    set par(justify:false)
    align(center,image("official-wordmark.png",alt:"广州城市理工学院校徽及中英文校名",width:469.1pt))
    v(132pt);align(center,text([《#get("course")》],size:26pt))
    v(61pt);align(center,text([课程论文],size:42pt))
    v(26pt)
    let pairs=(( [题　目],meta.title),([专　业],field("major")),([班　级],field("class_name")),([学生姓名],names.join("、")),([学生学号],field("student_id")),([指导教师],field("teacher")),([日　期],field("date")))
    align(center,grid(columns:(90pt,260pt),row-gutter:11pt,align:left+horizon,
      ..pairs.map(((k,v))=>(b(k),block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),v))).flatten()))
  })
  page(..sheet,{
    set par(justify:false)
    cent([《#get("course")》 课 程 论 文],22pt)
    v(8pt);cent([(#get("year") 学年第 #get("term") 学期)],16pt)
    v(49pt);cent(meta.title,18pt)
    v(26pt)
    let marks=range(1,7).map(i=>{
      let cells=str(field("score_"+str(i))).replace("｜","|").split("|")
      (str(i),cells.at(0,default:""),cells.at(1,default:""),cells.at(2,default:""))
    }).flatten()
    [提交日期：#field("date")　　　　　学生签名：]
    table(columns:(56pt,1fr,76pt,72pt),inset:(x:4pt,y:4pt),align:left+horizon,stroke:.5pt,
      [学号],field("student_id"),[班级序号],field("class_index"),
      [学院],field("school"),[专业班级],field("class_name"),
      [课程名称],get("course"),[任课教师],field("teacher"),
      [序号],b([评分标准]),[满分],[得分],
      ..marks,
      [合计],[],[100],field("total"),
      table.cell(colspan:4,[教师评语：  #if not blind{slot("evaluation")} #v(113pt) ]),
      table.cell(colspan:4,[评阅人签名：　　　　　　　　年　 月　 日]),
    )
  })
  page(..sheet,{
    v(30pt);cent(meta.title,18pt)
    v(48pt)
    if "abstract" in slots{[#b([[摘 要]]) #slots.abstract];parbreak()}
    if meta.keywords_list.len()>0{[#b([[关键词]]) #meta.keywords_list.join("；")];parbreak()}
    v(36pt)
    let title-en=meta.at("title_en",default:"")
    if title-en!=""{cent(title-en,18pt)}
    if "abstract-en" in slots{[#b([[Abstract]]) #slot("abstract-en")];parbreak()}
    let kw=meta.keywords_en_list.join("; ")
    if meta.keywords_en_list.len()>0{[#b([[Keywords]]) #kw]}
  })
  set page(..sheet)
  set text(size:12pt)
  set par(first-line-indent:(amount:2em,all:true),leading:19pt,spacing:19pt)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
  show heading: it=>block(above:14pt,below:17pt,sticky:true,text(it,weight:"bold",size:16pt,font:zh-sans))
  v(22pt)
  slots.body
  if slots.bibliography not in (none,[]){
    pagebreak(weak:true)
    cent([参考文献],16pt)
    render-bib(slots.bibliography,size:12pt,leading:10pt,entry-spacing:10pt)
  }
}
