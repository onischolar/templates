#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let x(k)=slots.at(k,default:[])
  let blind=meta.is_blind
  let ns=if blind{()}else{meta.authors.map(a=>a.name)}
  let p(k)=if blind{""}else{g(k)}
  let face=latin-serif+zh-serif
  set document(title:meta.title,author:ns)
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),header:none,footer:none,numbering:none)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:3.6pt,spacing:3.6pt,justify:true)
  let s-title(t)=text(t,font:zh-sans,size:12pt,weight:"bold")
  let cell(t)=block({set par(first-line-indent:0pt);t})
  align(center,cell(text([新疆农业大学本科毕业论文（设计）开题报告],font:zh-sans,size:18pt,weight:"bold")))
  v(12pt)
  let cb(on)=box(width:8pt,height:8pt,baseline:1pt,stroke:.55pt,if on{align(center,text([✓],size:8pt))}else{[]})
  table(columns:(auto,1fr,auto,1fr),inset:5pt,stroke:.55pt,align:left+top,
    cell([姓名]),cell(ns.join("、")),cell([学号]),cell(p("student_id")),
    cell([专业班级]),cell(p("class_major")),cell([指导教师]),cell(p("advisor")),
    cell([论文题目]),table.cell(colspan:3,cell(meta.title)),
    cell([选题来源]),table.cell(colspan:3,cell([#cb(g("topic_source")!="company")自选题目　#cb(g("topic_source")=="company")企业项目])))
  let framed(t,c)=block(width:100%,breakable:true,stroke:.55pt,inset:(x:7pt,y:8pt),{
    block(sticky:true,below:6pt,cell(s-title(t)))
    c
  })
  set heading(numbering:"1.1")
  show heading:it=>block(width:100%,above:8pt,below:5pt,sticky:true,cell(s-title(it)))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-sans+latin-serif,size:10.5pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(v=>v.func()==table.hline){
        table(columns:it.columns,align:it.align,inset:(x:3pt,y:4pt),stroke:none,
          table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.75pt)),..it.children.slice(1),table.hline(stroke:1pt))
      }else{it}
    }
    f
  }
  framed([一、选题的背景和意义],if x("rationale")==[]{v(10mm)}else{x("rationale")})
  framed([二、研究基础和主要参考文献],{
    x("research-foundation")
    if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:10.5pt,leading:5.1pt,entry-spacing:5.1pt)}
  })
  framed([三、主要研究内容],slots.body)
  framed([四、拟采取的研究方法和技术路线],x("methods"))
  framed([五、研究计划及进度安排],x("schedule"))
  if not blind{
    framed([指导教师意见：],{x("advisor-opinion");v(16mm);align(right,cell([指导教师（签名）：　　　　　　 \ 年　　月　　日]))})
    framed([系（教研室）意见：],{x("department-opinion");v(16mm);align(right,cell([负责人（签名）：　　　　　　 \ 年　　月　　日]))})
    framed([学院意见：],{x("school-opinion");v(16mm);align(right,cell([负责人（签字）：　　　　　　 \ 年　　月　　日]))})
  }
  align(right,cell([教务处　制]))
}
