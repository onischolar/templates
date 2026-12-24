#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let blind=meta.at("is_blind",default:false)
  let title=meta.at("title",default:"")
  let doctor=meta.at("degree",default:"master")=="doctor"
  let s(k)=slots.at(k,default:[])
  let val(k)=if blind {""} else {meta.at(k,default:"")}
  let people=if blind {()} else {meta.at("authors",default:())}
  let identities=people.map(a=>a.at("name",default:"")).filter(n=>n!="")
  let name=if identities.len() > 0 {identities.join("、")} else {""}
  set document(title:title,author:())
  set page(paper:"a4",margin:(left:76.55pt,right:76.55pt,top:102.05pt,bottom:102.05pt))
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,overhang:false)
  set heading(numbering:none)
  set par(leading:16.5pt,spacing:16.5pt,justify:true)
  show heading:set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let black=latin-serif.slice(0,2)+zh-sans
  let line(x)=block(width:100%,above:0pt,below:0pt,x)
  let centered(t,sz,font:zh-serif,bold:false)=line(align(center,text(font:font,size:sz,weight:if bold {"bold"} else {"regular"},top-edge:sz,bottom-edge:0pt,t)))
  let cover-rows=(
    ("姓    名",name,false),
    ("学    号",val("student_number"),false),
    ("专    业",val("major"),false),
    ("研究方向",val("direction"),true),
    ("导    师",val("advisor"),false),
    ("培养单位",val("training_unit"),true),
  )
  let fang=zh-fangsong
  let field(d)=text(font:fang,size:18pt,top-edge:18pt,bottom-edge:0pt,d)
  context {
    let sample(d,w)=block(width:w - 3pt,above:0pt,below:0pt,par(leading:5pt,spacing:5pt,justify:false)[#field(d)])
    let need-wide=cover-rows.any(r=>measure(sample(r.at(1),159.7pt)).height>36pt)
    let w=if need-wide{230pt}else{159.7pt}
    let data(d)=sample(d,w)
    let rows=cover-rows.map(((lbl,d,wide))=>{
      let h=if d=="" {18pt} else {calc.max(18pt,measure(data(d)).height)}
      (lbl,d,wide,h)
    })
    let extra=rows.map(r=>r.last() - 18pt).sum()
    let shrink=calc.min(extra,140pt)
    v(31.35pt)
    centered("中国地质大学（北京）",18pt,bold:true)
    v(33pt)
    centered("研究生学位论文开题报告",26pt,bold:true)
    v(154.1pt - shrink)
    for (i,(lbl,d,wide,h)) in rows.enumerate() {
      let x=if wide {115.8pt} else {125.75pt}
      let dw=if wide {72pt} else {52.1pt}
      block(width:100%,above:0pt,below:0pt,height:calc.max(41pt,h + 23pt),breakable:false,sticky:i==5,
        pad(left:x,grid(columns:(dw,w),rows:(h,),column-gutter:0pt,align:left+top,
          field(lbl),
          block(width:w,height:h + 2.5pt,above:0pt,below:0pt,stroke:(bottom:.6pt),
            if d!="" {pad(left:1.5pt,data(d))})
        )))
    }
    v(calc.max(15pt,58.5pt - calc.max(0pt,extra - shrink)))
    centered(if val("report_date")=="" {"年     月     日"} else {val("report_date")},16pt,font:fang)
  }
  pagebreak(weak:true)
  let rows=(
    ("1","研究背景、目的与意义",none),
    ("1.1","研究背景","background"),
    ("1.2","研究目的","purpose"),
    ("1.3","研究意义","significance"),
    ("2","文献综述","literature-review"),
    ("3","研究内容","body"),
    ("4","技术路线与研究方案",none),
    ("4.1","研究方法","methods"),
    ("4.2","技术路线（研究过程与研究方法）","workflow"),
    ("4.3","研究计划安排（资料收集方法、工作步骤、时间安排）","research-schedule"),
    ("5","预期创新性研究成果","innovation"),
  )
  context {
    let empty=not rows.any(r=>r.last()!=none and measure(block(width:430pt,s(r.last()))).height > .1pt) and (slots.at("bibliography", default: none) in (none, [], [ ]))
    if empty {
      v(13.5pt)
      centered("研究生学位论文开题报告编写提纲",18pt,font:black)
      v(22.5pt)
      centered("（供参考）",16pt)
      v(44pt)
    }
    centered(if title=="" {"题  目"} else {title},18pt,font:black)
    v(if empty {25.2pt} else {8pt})
    for (num,h,k) in rows {
      let sub=num.contains(".")
      let tab=if num.starts-with("1.") {27.9pt} else {20.4pt}
      let text-head(text0)=text(weight:"bold",text0)
      block(above:0pt,below:16.5pt,sticky:true,
        if sub {pad(left:14.1pt,grid(columns:(tab,1fr),text-head(num),text-head(h)))}
        else {text-head(num+" "+h)})
      if k!=none {
        let prose=s(k)
        if measure(block(width:430pt,prose)).height > .1pt {prose; v(6.25pt,weak:true)}
      }
    }
    let references-header=block(above:0pt,below:16.5pt,sticky:true,text(weight:"bold")[参考文献])
    if (slots.at("bibliography", default: none) not in (none, [], [ ])) {references-header; render-bib(s("bibliography"))}
    else {
      block(above:0pt,below:0pt,breakable:false,{
        references-header
        line([近 5 年来相关研究领域的中外文献。#(if doctor {"博士研究生不少于 50 篇。"} else {"硕士研究生不少于 30 篇。"})])
        v(if empty {14pt} else {5pt})
        centered(if doctor {"（要求：博士生不少于 8000 字）"} else {"（要求：硕士生不少于 5000 字）"},14pt)
      })
    }
  }
}
