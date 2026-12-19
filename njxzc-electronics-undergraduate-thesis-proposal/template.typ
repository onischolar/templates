#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in ([],none)
  let who=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let only(k)=if meta.is_blind{""}else{g(k)}
  let sf=(..latin-serif,..zh-serif)
  let hf=(..latin-serif,..zh-sans)
  set document(title:meta.title,author:who)
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),header:none,footer:none)
  set text(size:12pt,font:sf,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:12pt,spacing:12pt,justify:true)
  let lead(c)=block(sticky:true,above:11pt,below:7pt,text(c,font:hf,size:14pt,weight:"bold"))
  let minor(c)=block(sticky:true,above:10pt,below:4pt,strong(c))
  {
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    v(7pt);align(center,text([南京晓庄学院毕业设计（论文）开题报告],font:hf,size:16pt,weight:"bold"))
    v(17pt);align(center,[所属学院：电子工程学院　　　　专业：#g("major")])
    v(18pt)
    table(columns:(26mm,1fr,24mm,1fr),stroke:.5pt,inset:8pt,align:center+horizon,
      [学生姓名],who.join("、"),[学　号],only("student_id"),
      [指导教师],only("supervisor"),[职　称],only("supervisor_title"))
    v(-7pt)
    block(width:100%,stroke:.5pt,inset:6pt,{[选题名称：];v(12pt);align(center,meta.title);v(8pt)})
  }
  set heading(numbering:"1.1")
  show heading:h=>context{
    let p=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:.75em)]}
    minor(p+h.body)
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let piece(k,t)={
    minor(t)
    if has(k){s(k)}
  }
  block(width:100%,stroke:.5pt,inset:6pt,breakable:true,{
  lead([第一部分：文献综述])
  piece("background",[(一) 课题背景与意义]);piece("related-work",[(二) 相关研究现状]);piece("implications",[(三) 对本研究课题的启发])
  if has("bibliography") and slots.at("bib_entries",default:()).len()>0{
    minor([参考文献：]);render-bib(s("bibliography"),size:12pt,leading:12pt,entry-spacing:12pt)
  }
  lead([第二部分：课题研究内容、问题分析与方案设计])
  piece("research-contents",[(一) 本课题主要研究内容]);piece("research-problem",[(二) 本课题解决的问题])
  piece("methods",[(三) 拟采用的研究手段与可行性分析])
  s("body")
  lead([第三部分：课题进度安排])
  if has("schedule"){s("schedule")}
  if not meta.is_blind{
    block(width:100%,stroke:.5pt,inset:8pt,breakable:true,{
      minor([指导教师意见：]);if has("advisor-review"){s("advisor-review")}else{v(24mm)}
      align(right,[指导教师签名：　　　　　　　　]);v(10pt);align(right,[年　　　月　　　日])
    })
  }
  })
  if has("appendix"){heading([附页],numbering:none);counter(heading).update(0);{set heading(numbering:"A.1");s("appendix")}}
}
