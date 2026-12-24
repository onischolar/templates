#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let wide=false
  let blind=meta.is_blind
  let get(k)=meta.at(k,default:"")
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let kai=(..latin-serif,..zh-kai)
  let song=(..latin-serif,..zh-serif)
  let t=[暨南大学本科实验报告专用纸]
  let size=if wide{26pt}else{22pt}
  let pitch=if wide{24pt}else{21pt}
  let folio(d:false)=align(center,text(font:kai,weight:"bold",size:size,[
    #t#if d{text([(附页)],size:if wide{26pt}else{16pt})}
  ]))
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set page(paper:if wide{"a3"}else{"a4"},flipped:wide,
    margin:(x:if wide{72pt}else{90pt},top:if wide{126pt}else{121pt},bottom:if wide{54pt}else{72pt}),numbering:none,footer:none,
    header-ascent:0pt,header:context align(bottom,block(width:100%,inset:(bottom:if wide{if here().page()==1{26.5pt}else{11pt}}else{13.5pt}),folio(d:here().page()>1))))
  set text(font:song,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:(amount:2em,all:true),justify:true)
  let line(k,v)={
    set text(font:kai,size:14pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,spacing:pitch - 14pt,leading:pitch - 14pt,justify:false)
    grid(columns:(auto,1fr),column-gutter:2pt,align:top,k,
      block(width:100%,stroke:(bottom:.5pt),height:auto,inset:(bottom:1pt),if v!=""{v}else{h(1pt)}))
  }
  let f(k,label)=line(label,get(k))
  let id=if blind{""}else{get("student_ids")}
  let time-item(k,unit)=grid(columns:(1fr,auto),column-gutter:0pt,align:bottom,block(width:100%,inset:(bottom:1pt),stroke:(bottom:.5pt),if get(k)!=""{get(k)}else{h(1pt)}),unit)
  let moment=grid(columns:(auto,1.25fr,1fr,1fr,1fr,auto,1fr,1fr,1fr),column-gutter:1pt,align:bottom,
    [实验时间],time-item("year",[年]),time-item("month",[月]),time-item("day",[日]),
    time-item("period_start",[午]),[～],time-item("end_month",[月]),time-item("end_day",[日]),time-item("period_end",[午]))
  let heat=grid(columns:(auto,1fr,auto),column-gutter:0pt,align:bottom,[温度],block(width:100%,stroke:(bottom:.5pt),inset:(bottom:1pt),get("temperature")),[℃])
  let damp=f("humidity",[湿度])
  let row(cols,..items)=block(width:100%,inset:(left:if wide{15.5pt}else{0pt}),above:0pt,below:pitch - 15pt,grid(columns:cols,column-gutter:4pt,align:top,..items.pos()))
  block(width:100%,sticky:true,{
    set text(font:kai,size:14pt,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - 14pt,spacing:pitch - 14pt)
    if wide{
      row((1.25fr,1.45fr,1.15fr,1.1fr,.95fr,.9fr),
        f("course",[课程名称]),f("experiment_name",[实验项目名称]),f("experiment_number",[实验项目编号]),
        f("experiment_type",[实验项目类型]),f("lab_location",[实验地点]),f("evaluation",[成绩评定]))
      row((1.7fr,.8fr,.8fr,.55fr,.8fr,2.95fr,.65fr,.55fr,1fr),
        line([学生姓名],names.join("、")),line([学号],id),f("college",[学院]),f("department",[系]),
        f("major",[专业]),moment,heat,damp,f("instructor",[指导教师]))
    }else{
      row((2fr,1fr),f("course",[课程名称]),f("evaluation",[成绩评定]))
      row((2fr,1fr),f("experiment_name",[实验项目名称]),f("instructor",[指导教师]))
      row((1.25fr,1.1fr,1fr),f("experiment_number",[实验项目编号]),f("experiment_type",[实验项目类型]),f("lab_location",[实验地点]))
      row((1.65fr,1fr),line([学生姓名],names.join("、")),line([学号],id))
      row((1fr,.8fr,1fr),f("college",[学院]),f("department",[系]),f("major",[专业]))
      row((3.4fr,.78fr,.7fr),moment,heat,damp)
    }
  })
  v(11pt)
  let section(..n)={
    let a=n.pos();let k=a.last()
    if a.len()==1{numbering("一",k)+"、"}else if a.len()==2{"（"+numbering("一",k)+"）"}
    else if a.len()==3{str(k)+"."}else{"（"+str(k)+"）"}
  }
  set heading(numbering:section)
  show heading:set text(font:(..latin-serif,..zh-sans))
  show heading:set block(above:10pt,below:8pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  slots.body
  if slots.bibliography not in (none,[]){
    heading([参考文献],numbering:none)
    render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt,hanging-indent:1em)
  }
  if "appendix" in slots{
    pagebreak(weak:true)
    slots.appendix
  }
}
