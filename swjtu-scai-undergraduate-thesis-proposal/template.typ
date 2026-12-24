#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let get(k)=meta.at(k,default:"")
  let pv(k)=if blind{""}else{get(k)}
  let slot(k)={let q=slots.at(k,default:[]);if q==none{[]}else{q}}
  let song=latin-serif+zh-serif
  let black=zh-sans
  let paper=(width:210mm,height:280mm,margin:(x:20mm,y:20mm),header:none,footer:none)
  set page(..paper)
  set document(title:meta.title,author:names)
  set text(font:song,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(leading:7.5pt,spacing:7.5pt,justify:true,first-line-indent:(amount:2em,all:true))
  page(..paper,{
    set par(leading:4pt,spacing:4pt,first-line-indent:0pt,justify:false)
    let cen(c,s,f:zh-sans,w:"regular")=align(center,text(font:f,size:s,weight:w,c))
    let cover-topic=pad(left:30pt,right:30pt,cen(meta.title,22pt,w:"bold"))
    let details(gutter:36pt)={
      let line(c)=block(width:142pt,above:0pt,below:0pt,stroke:(bottom:.5pt),inset:(bottom:1pt),align(center,[#c]))
      set text(font:black,size:14pt)
      pad(left:110pt,grid(columns:(75pt,142pt),align:bottom,row-gutter:gutter,
        [学　　号:],line(pv("student_id")),
        [姓　　名:],line(names.join("、")),
        [班　　级:],line(pv("student_class")),
        [专　　业:],line(get("major")),
        [指导老师:],line(pv("advisor")),
        [职　　称:],line(pv("advisor_rank"))))
    }
    v(45pt)
    cen([计 算 机 与 人 工 智 能 学 院],18pt)
    v(45pt)
    cen([毕 业 设 计 开 题 报 告],29pt,w:"bold")
    v(71pt)
    cover-topic
    context {
      let excess=calc.max(0pt,measure(cover-topic,width:482pt).height - 22pt) + calc.max(0pt,measure(details(),width:482pt).height - 264pt)
      v(calc.max(12pt,101pt - excess))
      details(gutter:calc.max(12pt,36pt - calc.max(0pt,excess - 55pt)/5))
    }
    v(1fr)
    cen(if pv("date")==""{[年　月　日]}else{pv("date")},16pt,f:song)
  })
  let structured=("literature-review","design-requirements","technical-route","expected-results","schedule","advisor-opinion","group-opinion").any(k=>slot(k)!=[])
  let head(c,l:1)=block(width:100%,sticky:true,above:if l==1{10.5pt}else{4pt},below:if l==1{7.5pt}else{2pt},
    text(font:if l==1{black}else{song},size:if l==1{14pt}else{10.5pt},weight:"bold",c))
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{[#n.first().]}else{numbering("1.1",..n)}
  })
  show heading: hd=>context {
    let n=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(.5em)]}
    head(n+hd.body,l:hd.level)
  }
  let section(n,t,k,force:false)={
    if force or slot(k)!=[]{
      counter(heading).update((n,))
      head([#n. #t])
      slot(k)
    }
  }
  let bib()={
    if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
      block(width:100%,above:9pt,below:3pt,sticky:true,text(font:song,size:10.5pt,weight:"bold")[参考文献])
      render-bib(slots.bibliography,size:9pt,leading:7.5pt,entry-spacing:7.5pt)
    }
  }
  show figure.where(kind:image): f=>context {
    if f.placement==none {block(above:9pt,below:9pt,f)}
    else{set place(clearance:calc.max(9pt,place.clearance.to-absolute()));f}
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(above:9pt,below:9pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt)
  let content-frame(body)=block(width:100%,stroke:.5pt,inset:(left:3pt,right:3pt,top:10pt,bottom:8pt),breakable:true,body)
  content-frame({
    align(center,text(font:black,size:10.5pt,weight:"bold")[开 题 报 告 主 要 内 容])
    if structured {
    section(1,[本课题的背景、意义],"body",force:true)
    section(2,[本课题国内外研究现状（国内外文献综述，给出参考文献）],"literature-review",force:(slots.at("bibliography", default: none) not in (none, [], [ ])))
    bib()
    section(3,[本课题设计任务与要求],"design-requirements")
    section(4,[拟采取的技术路线与试验方案],"technical-route")
    section(5,[预期成果（包括预期能够完成的设计或者理论研究成果，拟提交的软件、硬件、仿真程序等）],"expected-results")
    section(6,[设计进度安排],"schedule")
    } else {
      slot("body")
      bib()
    }
  })
  if structured {
    if not blind {
      pagebreak(weak:true)
      content-frame({
      v(64pt)
      align(center,text(font:black,size:12pt,weight:"bold")[指导教师意见])
      let opinion(k,minh)=context{
        let q=slot(k)
        block(width:100%,above:0pt,below:0pt,breakable:true,{
          set par(first-line-indent:(amount:2em,all:true))
          q
          let h=measure(q,width:482pt).height
          if h < minh{v(minh - h)}
        })
      }
      v(10pt)
      opinion("advisor-opinion",164pt)
      pad(right:57pt,align(right,text(size:12pt)[指导教师签字：#box(width:102pt,stroke:(bottom:.5pt),[])]))
      v(17pt)
      pad(right:57pt,align(right)[年　　月　　日])
      v(13pt)
      block(width:100%,height:0pt,above:0pt,below:0pt,stroke:(top:.5pt))
      v(16pt)
      align(center,text(font:black,size:12pt,weight:"bold")[毕业设计指导小组意见])
      v(10pt)
      opinion("group-opinion",152pt)
      pad(right:136pt,align(right,text(size:12pt)[（签字）]))
      v(25pt)
      pad(right:57pt,align(right)[年　　月　　日])
      })
    }
  }
}
