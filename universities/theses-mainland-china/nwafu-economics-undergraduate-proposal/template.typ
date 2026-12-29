#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let cn=latin-serif+zh-serif
  let black=zh-sans
  let blind=meta.is_blind
  let names=if blind {()}else{meta.authors.map(a=>a.name)}
  let private(k)=if blind{""}else{meta.at(k,default:"")}
  let slot(k)={let q=slots.at(k,default:[]);if q==none{[]}else{q}}
  set document(title:meta.title,author:names)
  set text(font:cn,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true),justify:true)
  set page(paper:"a4",margin:(x:25mm,top:30mm,bottom:20mm),header:none,footer:none)
  // The example prefaces the cover with instructions; those do not form part of the student's cover.
  page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none,{
    set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
    let center-line(c,s,f:cn,w:"regular")=align(center,text(font:f,size:s,weight:w,c))
    let cover-value(c)=block(width:221pt,above:0pt,below:0pt,stroke:(bottom:.6pt),align(center,[#c]))
    let cover-label(c)=align(right,c)
    v(19pt)
    align(right,grid(columns:(auto,90pt),align:bottom,column-gutter:6pt,
      text(size:14pt,weight:"bold")[学 号：],text(size:16pt)[#private("student_id")]))
    v(59pt)
    align(center,image("wordmark.png",alt:"西北农林科技大学校徽及中英文校名",width:278.8pt))
    v(47pt)
    center-line([本科生毕业论文开题报告],25pt,f:black,w:"bold")
    v(57pt)
    let topic=pad(left:12pt,right:12pt,center-line(underline(meta.title),22pt,f:black))
    topic
    let form={
      set text(font:cn,size:16pt,weight:"bold")
      pad(left:61pt,grid(columns:(82pt,221pt),column-gutter:13pt,row-gutter:15.2pt,align:bottom,
        cover-label([学　院：]),cover-value([经济管理学院]),
        cover-label([专业班级：]),cover-value(private("major_class")),
        cover-label([学生姓名：]),cover-value(names.join("、")),
        cover-label([指导教师：]),cover-value(private("advisor")),
        cover-label([完成日期：]),cover-value(private("date"))))
    }
    context {
      let added = calc.max(0pt,measure(topic,width:415pt).height - 22pt) + calc.max(0pt,measure(form,width:415pt).height - 143pt)
      v(calc.max(12pt,36pt - added * .45))
      form
      if not blind {
        set text(font:cn,size:16pt,weight:"bold")
        v(calc.max(12pt,48pt - added * .6))
        [通过开题日期：　　年　　月　　日]
        v(15.2pt)
        [开题组长签名：]
        v(15.2pt)
        [开题答辩小组成员签名：]
      }
    }
  })
  // The official cover is single-sided; start an existing proposal body on a recto.
  if ("background","purpose","literature-review","research-route","framework","schedule","body").any(k=>slot(k) not in ([],[ ])) or slots.at("bibliography",default:none) not in (none,[],[ ]) {
    pagebreak(to:"odd",weak:true)
  }
  let head(c,l)={
    let s=if l==1{14pt}else{12pt}
    block(width:100%,sticky:true,above:if l==1{10pt}else{0pt},below:if l==1{10pt}else{0pt},
      pad(left:if l==1{0pt}else{2*s},
        text(font:if l<=2{black}else{cn},size:s,weight:"bold",c)))
  }
  set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[#n.first()、]}else{numbering("1.1",..n)}})
  show heading: hd=>context {
    let p=if hd.numbering==none {[]} else {[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(.3em)]}
    head(p+hd.body,hd.level)
  }
  // No independent illustrated plate requirements in the college's supplement.
  show figure.where(kind:image): f=>context {
    if f.placement==none {block(above:10pt,below:10pt,f)}
    else{set place(clearance:calc.max(10pt,place.clearance.to-absolute()));f}
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(above:10pt,below:10pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:cn,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt)
  let section(i,t,k,empty:false)={
    let body=slot(k)
    if empty or body!=[] {
      counter(heading).update((i,))
      head([#i、#t],1)
      body
    }
  }
  if ("background","purpose","literature-review","research-route","framework","schedule").any(k=>slot(k)!=[]) {
    section(1,[选题背景],"background")
    section(2,[选题目的和意义],"purpose")
    section(3,[国内外研究现状（文献综述）],"literature-review")
    section(4,[研究思路和技术路线],"research-route")
    section(5,[研究方法和数据来源],"body",empty:true)
    section(6,[论文初步框架],"framework")
    section(7,[进度安排],"schedule")
    if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
      head([8、参考文献],1)
      render-bib(slots.bibliography,size:10.5pt,leading:6.5pt,entry-spacing:6.5pt,hanging-indent:2em)
    }
  } else {
    if slot("body") not in ([],[ ]){slot("body")}
    if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
      head([参考文献],1)
      render-bib(slots.bibliography,size:10.5pt,leading:6.5pt,entry-spacing:6.5pt,hanging-indent:2em)
    }
  }
}
