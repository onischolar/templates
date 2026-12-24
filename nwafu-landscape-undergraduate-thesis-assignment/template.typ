#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let m(k)=meta.at(k,default:none)
  let p(k)=if m(k)==none{[]}else{m(k)}
  let s(k)=slots.at(k,default:[])
  let blind=m("is_blind")==true
  let authors=if blind or m("authors")==none{()}else{m("authors").map(a=>a.at("name",default:""))}
  let has(x)=x not in ([],none,"")
  let t=p("title")
  let plain(x)=text(x,font:zh-sans+latin-serif)
  let centerline(x)=align(center,plain(x))
  let frame(label,content,minheight)=block(width:100%,stroke:0.5pt,breakable:true,inset:5pt,above:0pt,below:0pt)[
    #block(sticky:true,plain(label))
    #table(columns:(0pt,1fr),stroke:none,inset:0pt,align:left+top,block(height:minheight),content)
  ]
  let border=0.5pt
  set document(title:t,author:authors)
  set page(paper:"a4",margin:(left:65.8pt,right:65.8pt,top:93.5pt,bottom:57pt),header:none,
    footer:context align(center,text(counter(page).display("1"),font:latin-serif,size:9pt)),footer-descent:12pt)
  set text(font:zh-serif+latin-serif,size:12pt,lang:"zh",top-edge:0.9em,bottom-edge:-0.1em)
  set par(leading:5pt,spacing:5pt,first-line-indent:0pt,justify:false)
  show raw.where(block:true):oni-raw-block
  show figure:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  let form(height)= {
  pad(left:5pt,text(plain([附表 2（指导教师和学生用）]),size:10.5pt))
  v(14pt)
  centerline(text([西北农林科技大学],size:16pt))
  v(26pt)
  pad(left:83.4pt,text(plain([#text([2027 届],size:15pt,weight:"bold")本科生毕业论文任务书]),size:16pt))
  v(24pt)
  if not blind {
    pad(left:5pt,grid(columns:(1.4fr,1.5fr,1.05fr,1fr),column-gutter:5pt,
      [#plain([学院（系）：])#p("school")],[#plain([专业班级：])#p("class_name")],
      [#plain([学生：])#authors.join("、")],[#plain([学号：])#p("student_id")]))
    v(12pt)
  }
  table(columns:(105pt,1.2fr,55pt,1fr,70pt,0.9fr),stroke:border,inset:(x:4pt,y:6.6pt),align:center+horizon,
    plain([论文题目]),table.cell(colspan:5,t),
    ..if blind{()}else{(plain([指导教师]),p("supervisor"),plain([职称]),p("supervisor_title"),plain([从事专业]),p("supervisor_field"))})
  frame([研究目标及内容：（不少于 300 字）],[
    #if has(s("abstract")) {text([摘要：#s("abstract")]);parbreak()}
    #if has(s("abstract-en")) {text([Abstract: #s("abstract-en")]);parbreak()}
    #s("body")
  ],height)
  frame([基本要求：],[
    #s("requirements")
    #if has(s("bibliography")) {centerline(plain([参考资料]));render-bib(s("bibliography"),size:10.5pt)}
    #if has(s("appendix")) {centerline(plain([附录]));s("appendix")}
  ],66.5pt)
  let schedule=range(1,8).map(i=>(str(i),p("progress_"+str(i)),p("dates_"+str(i)))).flatten()
  table(columns:(32pt,37pt,263pt,1fr),stroke:border,inset:(x:5pt,y:3.2pt),align:center+horizon,
    table.cell(rowspan:8,align:center+horizon,plain([进#parbreak()度#parbreak()安#parbreak()排])),
    plain([序号]),plain([预期论文进度]),plain([起 止 日 期]),..schedule)
  if not blind {
    block(breakable:false,width:100%)[
      #table(columns:(32pt,1fr),stroke:border,inset:(x:4pt,y:3pt),
        centerline([备注]),[ #plain([注：一式两份，指导教师、学生各一份，由指导教师填写。]) #if has(p("remarks")){parbreak();p("remarks")} ])
      #pad(left:15.7pt,grid(columns:(195pt,1fr),gutter:4pt,plain([指导教师签字：　　　　　　　　]),plain(if has(p("signed_date")){p("signed_date")}else{[　　年　　月　　日]})))
    ]
  }
  }
  context {
    let body-height=measure(s("body"),width:453.6pt).height
    let extra=if body-height < 216pt {calc.max(0pt,measure(form(216pt),width:463.7pt).height - (842pt - 93.5pt - 57pt) + 3pt)}else{0pt}
    form(calc.max(145pt,216pt - extra))
  }
}
