#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=str(meta.at(k,default:""))
  let pr(k)=if named {g(k)} else {""}
  let s(k)=slots.at(k,default:none)
  let song=zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:31.5mm,top:24mm,bottom:25mm))
  set text(font:song,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading: set text(font:hei,size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  {
    set par(first-line-indent:0pt,justify:false)
    v(20mm)
    align(center,text(font:hei,size:16pt)[中国海洋大学高等学历继续教育 #linebreak() 本科毕业论文（设计）])
    v(27mm)
    align(center,text(font:hei,size:42pt)[开题报告])
    v(.8fr)
    let ff=(([题　　　目],meta.title),([学生姓名],names.join("、")),([学　　　号],pr("student_no")),
      ([指导教师],pr("supervisor")),([学习形式],pr("mode")),([学院（教学点）],pr("college")),([专业年级],pr("major_year")))
    align(right,block(width:99mm,text(size:14pt,grid(columns:(36mm,1fr),column-gutter:1.5mm,row-gutter:6mm,align:(left,center),
      ..ff.map(f=>(f.first(),block(width:100%,stroke:(bottom:.4pt),inset:(bottom:2pt),f.last()))).flatten()))))
    v(7pt)
    align(right,block(width:59mm,text(font:zh-kai+latin-serif,size:15pt,if g("date")!="" {g("date")} else {[年　　月　　日]})))
    v(.45fr)
  }
  pagebreak(weak:true)
  let head(t)=block(sticky:true,breakable:false,above:7pt,below:4pt,text(font:hei,t))
  let frame(d,min:0mm)=block(width:100%,breakable:true,stroke:.5pt,inset:5pt,above:0pt,below:7pt,{
    if d==none {v(min)} else if min>0mm {
      context {let h=measure(d,width:147mm - 10pt).height;d;if h < min {v(min - h)}}
    } else {d}
  })
  let structured=("rationale","literature","research","methods","schedule").any(k=>s(k)!=none)
  head([一、选题依据])
  frame(if structured {s("rationale")} else {s("body")},min:if structured {115mm} else {0mm})
  head([二、文献综述])
  frame({if s("literature")!=none {s("literature")}
    if slots.at("bibliography",default:none) not in (none,[]) {
      parbreak();render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:5pt)
    }
  },min:if structured {92mm} else {0mm})
  if structured {
    pagebreak(weak:true)
    head([三、研究内容])
    frame({strong[1．学术构想与思路；主要研究内容及拟解决的关键问题（或技术）]
      if s("research")!=none {parbreak();s("research")}
    },min:96mm)
    frame({strong[2．拟采取的研究方法、技术路线、实施方案及可行性分析]
      if s("methods")!=none {parbreak();s("methods")}
    },min:99mm)
    pagebreak(weak:true)
    head([四、论文（设计）进度安排])
    if s("schedule")!=none {s("schedule")}
    else {
      set par(first-line-indent:0pt)
      table(columns:(1fr,1fr,1fr),stroke:.5pt,inset:6pt,align:center+horizon,
        table.header([起止时间],[主要内容],[预期目标]),..range(4).map(_=>([],[],[])).flatten())
    }
    if s("body")!=none {s("body")}
  }
  if s("appendix")!=none {s("appendix")}
  if named {
    head([五、审核意见])
    let opinion(t,k,sig)= {
      let content=frame({
      set par(first-line-indent:0pt,justify:false)
      strong(t);parbreak()
      if s(k)!=none {s(k)} else {v(29mm)}
      align(right,block(breakable:false,[#sig　 #parbreak() 年　 月　 日]))
      })
      if s(k)==none {block(width:100%,breakable:false,above:0pt,below:0pt,content)} else {content}
    }
    opinion([指导教师意见],"supervisor-review",[指导教师（签字）:])
    opinion([审核小组意见],"panel-review",[审核小组成员签字：])
  }
}
