#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let blind=meta.at("is_blind",default:false)
  let title0=meta.at("title",default:"")
  let input(k)=meta.at(k,default:"")
  let private(k)=if blind {""} else {input(k)}
  let authors=if blind {()} else {meta.at("authors",default:())}
  let names=authors.map(a=>a.at("name",default:"")).filter(n=>n!="").join("、")
  set document(title:title0,author:())
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,overhang:false)
  set page(paper:"a4",margin:(top:72pt,bottom:72pt,left:72pt,right:67.88pt))
  let cover-label(label,value)={text(size:15pt,weight:"bold",label); h(12pt); text(size:15pt,value)}
  let cover-meta=(("学　　号：",private("student_number")),("学科专业：",private("subject")),("年　　级：",private("cohort")),("姓　　名：",names),("指导教师：",private("advisor")))
  let date0=if private("report_date")=="" {"年　　月　　日"} else {private("report_date")}
  let cover-head={
    place(top+left,dx:135.35pt,dy:15.6pt,image("assets/wordmark.jpg",alt:"中国石油大学校名",width:180.6pt,height:35.3pt,fit:"stretch"))
    place(top+left,dx:45.8pt,dy:146.1pt,text(font:latin-serif.slice(0,2)+zh-sans,size:24pt,weight:"bold",top-edge:24pt)[硕士学位论文开题报告与文献总结])
  }
  cover-head
  context {
    let rows=grid(columns:(78pt,250pt),column-gutter:0pt,row-gutter:16.2pt,
      ..cover-meta.map(((label,value))=>(
        text(size:15pt,weight:"bold",top-edge:15pt,label),
        text(size:15pt,top-edge:15pt,value),
      )).flatten())
    if measure(rows).height <= 221pt and measure(text(size:14pt,date0)).width < 220pt {
      place(top+left,dx:123.1pt,dy:389.2pt,rows)
      place(top+left,dx:113.8pt,dy:645pt,text(size:14pt,weight:"bold",top-edge:14pt)[中国石油大学（华东）学位办公室制])
      place(top+left,dx:192pt,dy:676.2pt,text(size:14pt,weight:"bold",top-edge:14pt,date0))
      box(height:1pt)
      pagebreak()
    } else {
      place(top+left,dx:123.1pt,dy:389.2pt,text(size:15pt)[作者资料见封面续页。])
      box(height:1pt)
      pagebreak()
      align(center,text(size:18pt,weight:"bold")[开题报告封面（续）])
      for (label,value) in cover-meta {block(breakable:true,above:14pt,cover-label(label,value))}
      block(above:19pt,align(center,[中国石油大学（华东）学位办公室制]))
      align(center,text(size:14pt,date0))
      pagebreak(weak:true)
    }
  }
  set page(paper:"a4",margin:(top:72.3pt,bottom:72pt,left:72pt,right:67.88pt),
    header-ascent:36%,header:align(center,text(font:zh-kai,size:10.5pt)[中国石油大学硕士学位论文开题报告及文献总结]),
    footer-descent:42%,footer:context align(center,text(font:latin-serif,size:10.5pt,counter(page).display("1"))))
  counter(page).update(1)
  let factor=calc.clamp(meta.at("body_spacing",default:1.25),1.25,1.5)
  let lead=12pt*factor - 12pt
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:2em)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {set block(above:gap, below:gap);it}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let check(k,key,label)=[#box(width:8pt,height:8pt,baseline:1pt,stroke:.5pt,
    if input(k)==key {align(center+horizon,text(size:7pt)[×])})#h(1pt)#label]
  let list0(k,t)=t.map(((key,label))=>check(k,key,label)).join(h(6pt))
  let section(label,data,emptyheight)=context {
    block(width:100%,above:0pt,below:0pt,stroke:.5pt,sticky:true,height:40.3pt,
      align(center+horizon,text(size:15pt,weight:"bold",label)))
    let has-data=measure(block(width:444.3pt,data)).height>0.1pt
    block(width:100%,above:0pt,below:0pt,stroke:.5pt,
      inset:(left:5.5pt,right:5.5pt,top:8pt,bottom:8pt),height:if has-data {auto} else {emptyheight},breakable:has-data,data)
  }
  table(columns:(74pt,381.3pt),rows:(38.6pt,122.9pt,38.6pt),inset:(x:6pt,y:4pt),stroke:.5pt,align:left+horizon,
    strong[论文题目：],title0,
    strong[论文类型：],{
      set par(leading:6pt,spacing:12pt)
      [学术学位：#list0("topic_type",(("applied","应用研究"),("basic","基础研究"),("comprehensive","综合研究"),("academic-other","其他")))]
      [专业学位：#list0("topic_type",(("design","工程设计"),("technical","技术研究"),("development","产品研发")))]
      pad(left:60pt,list0("topic_type",(("management","工程与项目管理"),("survey","调研报告"),("professional-other","其他"))))
    },
    strong[题目来源：],list0("topic_source",(("enterprise","企业项目"),("provincial","部（省）项目"),("national","国家项目"),("self","自拟项目"))))
  v(-lead)
  let report=slots.at("body",default:[])
  let review=slots.at("literature-review",default:[])
  let references=render-bib(slots.at("bibliography",default:[]))
  context {
    let empty=measure(block(width:444.3pt,report)).height <= 0.1pt and measure(block(width:444.3pt,review)).height <= 0.1pt and slots.bib_entries.len()==0
    section("开题报告",report,379pt)
    pagebreak(weak:true)
    if empty {block(width:100%,height:550.1pt,stroke:.5pt,above:0pt,below:0pt)}
    section("文献总结",review,92pt)
    pagebreak(weak:true)
    if empty {block(width:100%,height:518pt,stroke:.5pt,above:0pt,below:0pt)}
    section("参考文献",references,117.4pt)
  }
}
