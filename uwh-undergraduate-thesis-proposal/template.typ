#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in ([],none)
  let g(k)=meta.at(k,default:"")
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let safe(k)=if meta.is_blind{""}else{g(k)}
  let sf=(..latin-serif,..zh-serif)
  let hf=(..latin-serif,..zh-sans)
  let paper=(paper:"a4",margin:(x:28mm,y:25.4mm))
  let t(c,size:12pt,b:false)=text(c,font:sf,size:size,weight:if b{"bold"}else{"regular"})
  let pb()=pagebreak(weak:true)
  let rule(c)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),align(center,t(c,size:16pt)))
  set document(title:meta.title,author:names)
  set page(..paper,header:none,footer:none)
  set text(font:sf,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:14pt,spacing:14pt,justify:true)
  page(..paper,header:none,footer:none,{
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    v(60mm);align(center,text([毕业设计（论文）开题报告],font:hf,size:32pt,weight:"bold"));v(30mm)
    align(center,block(width:108mm,grid(columns:(33mm,1fr),column-gutter:3mm,row-gutter:18pt,align:left+bottom,
      t([学　　院：],size:16pt),rule(g("college")),t([专　　业：],size:16pt),rule(g("major")),
      t([学　　号：],size:16pt),rule(safe("student_id")),t([姓　　名：],size:16pt),rule(names.join("、")),
      t([题　　目：],size:16pt),rule(meta.title),t([指导教师：],size:16pt),rule(safe("supervisor")),
      t([开题日期：],size:16pt),rule(g("date")))))
  })
  page(..paper,header:none,footer:none,{
    v(25mm);align(center,t([填写说明],size:18pt,b:true));v(13mm)
    [1．此报告应在指导教师指导下，由学生在毕业设计（论文）工作前期完成；]
    parbreak();[2．文中引用参考文献处应标出文献序号，文后参考文献的书写，应按照《信息与文献　参考文献著录规则》（GB/T 7714-2015）的规定进行书写；]
    parbreak();[3．文中排版采用小四号宋体，26 磅行距；]
    parbreak();[4．可根据需要自行加页。]
  })
  let hd(x)=block(sticky:true,above:6pt,below:7pt,strong(x))
  let frame(x)=block(width:100%,stroke:.5pt,inset:5pt,breakable:true,x)
  set heading(numbering:"1.1")
  show heading:h=>context{
    let p=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.75em)]}
    hd(p+h.body)
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
  frame({
    set par(first-line-indent:0pt)
    [毕业设计（论文）题目：#meta.title];v(10pt)
    [题目性质：（#g("topic_kind")） A 结合科研课题；B 结合工程项目；C 结合社会实际；D 其它。]
  })
  for (i,(k,lab)) in (("rationale",[一、选题背景及依据]),("review",[二、文献综述（或调研报告）]),
      ("research-plan",[三、主要研究（设计）内容、研究（设计）方案、关键问题及难点]),("schedule",[四、毕业设计（论文）的进度计划安排])).enumerate(){
    frame({hd(lab);if has(k){s(k)}else if k=="research-plan"{s("body")}else{v(22mm)}})
    if k=="research-plan" and has(k){s("body")}
  }
  if has("bibliography") and (slots.at("bibliography",default:none) not in (none,[],[ ])){
    hd([参考文献]);render-bib(s("bibliography"),size:12pt,leading:14pt,entry-spacing:14pt)
  }
  if has("appendix"){heading([附页],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
  if not meta.is_blind{
    pb()
    for (k,t,role) in (("advisor-opinion",[五、指导教师意见],[指导教师签名：]),("programme-opinion",[六、专业意见],[负责人签名：]),("faculty-opinion",[七、学院意见],[负责人签名：])){
      frame({hd(t);if has(k){s(k)}else{v(23mm)};align(right,[#role　　　　　　　　　]);v(8pt);align(right,[年　　月　　日])})
    }
  }
}
